import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { ResourcesService } from './resources.service';
import { Resource, ResourceStatus } from './entities/resource.entity';
import { GamificationService } from '../gamification/gamification.service';
import { NotificationsService } from '../notifications/notifications.service';
import { StellarService } from '../stellar/stellar.service';
import { User } from '../users/entities/user.entity';
import { UserRole } from '../users/enums/user-role.enum';
import * as resourceHashUtil from './utils/resource-hash';

jest.mock('./utils/resource-hash', () => ({
  computeResourceHash: jest.fn(),
}));

// Mock @stellar/stellar-sdk so Jest doesn't try to parse its ESM modules
jest.mock('@stellar/stellar-sdk', () => ({
  Keypair: { fromSecret: jest.fn(() => ({ publicKey: () => 'MOCK_KEY' })) },
  Networks: { TESTNET: 'Test SDF Network ; September 2015' },
}));

const mockResource = (): Resource =>
  ({
    id: 'res-123',
    title: 'FIS 201 past question',
    fileUrl: 'https://storage.example.com/fis201.pdf',
    courseId: 'course-1',
    uploaderId: 'user-123',
    status: ResourceStatus.PENDING,
  }) as Resource;

const mockRepo = () => ({
  findOne: jest.fn(),
  save: jest.fn(),
  manager: { findOne: jest.fn() },
});

describe('ResourcesService.review — Stellar anchoring', () => {
  let service: ResourcesService;
  let repo: ReturnType<typeof mockRepo>;
  let gamification: { awardPoints: jest.Mock; checkAndAwardBadges: jest.Mock };
  let notifications: { create: jest.Mock };
  let stellar: { recordContribution: jest.Mock; getBackendAddress: jest.Mock };

  const reviewer = { id: 'admin-1', role: UserRole.ADMIN } as User;

  beforeEach(async () => {
    repo = mockRepo();
    gamification = {
      awardPoints: jest.fn().mockResolvedValue(undefined),
      checkAndAwardBadges: jest.fn().mockResolvedValue(undefined),
    };
    notifications = { create: jest.fn().mockResolvedValue(undefined) };
    stellar = {
      recordContribution: jest.fn(),
      getBackendAddress: jest.fn().mockReturnValue('GBACKEND'),
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        ResourcesService,
        { provide: getRepositoryToken(Resource), useValue: repo },
        { provide: GamificationService, useValue: gamification },
        { provide: NotificationsService, useValue: notifications },
        { provide: StellarService, useValue: stellar },
      ],
    }).compile();

    service = module.get(ResourcesService);
    repo.findOne.mockResolvedValue(mockResource());
    repo.manager.findOne.mockResolvedValue({
      id: 'user-123',
      stellarAddress: null,
      fcmToken: null,
    } as User);
    repo.save.mockImplementation(async (r) => r);
  });

  afterEach(() => jest.clearAllMocks());

  it('anchors the content hash on approval and persists tx metadata', async () => {
    const hash = 'a'.repeat(64);
    (resourceHashUtil.computeResourceHash as jest.Mock).mockResolvedValue(hash);
    stellar.recordContribution.mockResolvedValue('TXHASH123');

    await service.review('res-123', reviewer, ResourceStatus.APPROVED);

    expect(stellar.recordContribution).toHaveBeenCalledWith('GBACKEND', hash, 'course-1');
    const savedArg = repo.save.mock.calls[repo.save.mock.calls.length - 1][0];
    expect(savedArg.resourceHash).toBe(hash);
    expect(savedArg.stellarTxHash).toBe('TXHASH123');
    expect(savedArg.stellarVerifiedAt).toBeInstanceOf(Date);
  });

  it('saves the resource hash before submitting the on-chain record', async () => {
    const hash = 'b'.repeat(64);
    (resourceHashUtil.computeResourceHash as jest.Mock).mockResolvedValue(hash);
    stellar.recordContribution.mockImplementation(async () => {
      // by the time the on-chain call runs, the hash must already be persisted
      const persisted = repo.save.mock.calls.some(
        (args) => (args[0] as Resource).resourceHash === hash,
      );
      if (!persisted) throw new Error('hash was not persisted before on-chain submit');
      return 'TXHASH456';
    });

    await service.review('res-123', reviewer, ResourceStatus.APPROVED);

    expect(stellar.recordContribution).toHaveBeenCalled();
  });

  it('approval succeeds and no anchor is written when the material cannot be hashed', async () => {
    (resourceHashUtil.computeResourceHash as jest.Mock).mockResolvedValue(null);

    const result = await service.review('res-123', reviewer, ResourceStatus.APPROVED);

    expect(stellar.recordContribution).not.toHaveBeenCalled();
    expect(result.status).toBe(ResourceStatus.APPROVED);
    expect(gamification.awardPoints).toHaveBeenCalled();
    expect(notifications.create).toHaveBeenCalled();
  });

  it('approval still succeeds when the on-chain record throws', async () => {
    (resourceHashUtil.computeResourceHash as jest.Mock).mockResolvedValue('c'.repeat(64));
    stellar.recordContribution.mockRejectedValue(new Error('testnet down'));

    const result = await service.review('res-123', reviewer, ResourceStatus.APPROVED);

    expect(result.status).toBe(ResourceStatus.APPROVED);
    expect(gamification.awardPoints).toHaveBeenCalled();
    expect(notifications.create).toHaveBeenCalled();
    expect(result.stellarTxHash).toBeUndefined();
  });

  it('approval still succeeds when the DB save of stellar fields fails', async () => {
    (resourceHashUtil.computeResourceHash as jest.Mock).mockResolvedValue('d'.repeat(64));
    stellar.recordContribution.mockResolvedValue('TXHASH789');
    // save #1 = status, #2 = hash persist, #3 = tx metadata (this one fails)
    let call = 0;
    repo.save.mockImplementation(async (r) => {
      call += 1;
      if (call >= 3) throw new Error('db down');
      return r;
    });

    const result = await service.review('res-123', reviewer, ResourceStatus.APPROVED);

    expect(result.status).toBe(ResourceStatus.APPROVED);
    expect(gamification.awardPoints).toHaveBeenCalled();
  });
});
