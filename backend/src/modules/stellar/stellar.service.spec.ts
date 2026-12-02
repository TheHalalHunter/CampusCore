import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { StellarService } from './stellar.service';
import { ReputationContractService } from './contracts/reputation.contract';
import { BadgeContractService } from './contracts/badge.contract';
import { ContributionContractService } from './contracts/contribution.contract';
import { Resource } from '../resources/entities/resource.entity';
import { ConfigService } from '@nestjs/config';
import * as resourceHashUtil from '../resources/utils/resource-hash';

jest.mock('@stellar/stellar-sdk', () => ({
  Keypair: {
    fromSecret: jest.fn(() => ({ publicKey: () => 'GBACKEND' })),
  },
  Networks: { TESTNET: 'Test SDF Network ; September 2015', PUBLIC: '' },
}));

jest.mock('../resources/utils/resource-hash', () => ({
  computeResourceHash: jest.fn(),
}));

describe('StellarService.verifyResourceById', () => {
  let service: StellarService;
  let resourcesRepository: { findOne: jest.Mock };
  let contributionContract: { verify: jest.Mock; verifyByTransactionHash: jest.Mock };

  const mockResource = (partial: Partial<Resource>): Resource =>
    ({ id: 'res-1', fileUrl: 'https://storage/f.pdf', courseId: 'c-1', ...partial }) as Resource;

  beforeEach(async () => {
    contributionContract = {
      verify: jest.fn(),
      verifyByTransactionHash: jest.fn(),
    };
    resourcesRepository = { findOne: jest.fn() };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        StellarService,
        {
          provide: ConfigService,
          useValue: { get: jest.fn((_key: string, _def?: any) => undefined) },
        },
        {
          provide: ReputationContractService,
          useValue: { awardPoints: jest.fn(), getBalance: jest.fn() },
        },
        { provide: BadgeContractService, useValue: { mint: jest.fn(), getBadges: jest.fn() } },
        { provide: ContributionContractService, useValue: contributionContract },
        {
          provide: getRepositoryToken(Resource),
          useValue: resourcesRepository,
        },
      ],
    }).compile();

    service = module.get(StellarService);
    (service as any).contributionContract = contributionContract;
  });

  afterEach(() => jest.clearAllMocks());

  it('returns null metadata for an unknown resource', async () => {
    resourcesRepository.findOne.mockResolvedValue(null);

    const result = await service.verifyResourceById('nope');

    expect(result).toEqual({
      resourceHash: null,
      txHash: null,
      onChain: false,
      contentHashMatches: null,
      stellarVerifiedAt: null,
      explorerUrl: null,
    });
  });

  it('verifies by direct transaction lookup when the tx hash is stored', async () => {
    const stored = 'a'.repeat(64);
    resourcesRepository.findOne.mockResolvedValue(
      mockResource({ resourceHash: stored, stellarTxHash: 'TX123' }),
    );
    contributionContract.verifyByTransactionHash.mockResolvedValue(true);
    (resourceHashUtil.computeResourceHash as jest.Mock).mockResolvedValue(stored);

    const result = await service.verifyResourceById('res-1');

    expect(contributionContract.verifyByTransactionHash).toHaveBeenCalledWith('TX123');
    expect(contributionContract.verify).not.toHaveBeenCalled();
    expect(result.onChain).toBe(true);
    expect(result.explorerUrl).toBe('https://stellar.expert/explorer/testnet/tx/TX123');
    expect(result.contentHashMatches).toBe(true);
  });

  it('falls back to the memo scan when only the hash is stored', async () => {
    const stored = 'b'.repeat(64);
    resourcesRepository.findOne.mockResolvedValue(
      mockResource({ resourceHash: stored, stellarTxHash: null }),
    );
    contributionContract.verify.mockResolvedValue(true);
    (resourceHashUtil.computeResourceHash as jest.Mock).mockResolvedValue(stored);

    const result = await service.verifyResourceById('res-1');

    expect(contributionContract.verify).toHaveBeenCalledWith(stored);
    expect(result.onChain).toBe(true);
    expect(result.txHash).toBeNull();
  });

  it('reports a mismatch when the material behind the URL changed', async () => {
    const stored = 'c'.repeat(64);
    resourcesRepository.findOne.mockResolvedValue(
      mockResource({ resourceHash: stored, stellarTxHash: 'TX9' }),
    );
    contributionContract.verifyByTransactionHash.mockResolvedValue(true);
    (resourceHashUtil.computeResourceHash as jest.Mock).mockResolvedValue('d'.repeat(64));

    const result = await service.verifyResourceById('res-1');

    expect(result.onChain).toBe(true);
    expect(result.contentHashMatches).toBe(false);
  });

  it('reports null content match when the material cannot be fetched', async () => {
    const stored = 'e'.repeat(64);
    resourcesRepository.findOne.mockResolvedValue(
      mockResource({ resourceHash: stored, stellarTxHash: 'TX10' }),
    );
    contributionContract.verifyByTransactionHash.mockResolvedValue(true);
    (resourceHashUtil.computeResourceHash as jest.Mock).mockResolvedValue(null);

    const result = await service.verifyResourceById('res-1');

    expect(result.contentHashMatches).toBeNull();
  });
});
