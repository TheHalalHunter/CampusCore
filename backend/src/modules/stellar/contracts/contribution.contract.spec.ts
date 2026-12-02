import { ContributionContractService } from './contribution.contract';
import { ConfigService } from '@nestjs/config';

const mockPage = (memos: string[], hasNext = false) => {
  const page: any = {
    records: memos.map((memo) => ({ memo })),
    next: jest
      .fn()
      .mockResolvedValue(hasNext ? mockPage(['f'.repeat(28) + 'not-hex'], false) : null),
  };
  return page;
};

const buildTxBuilderMock = () => ({
  addOperation: jest.fn().mockReturnThis(),
  addMemo: jest.fn().mockReturnThis(),
  setTimeout: jest.fn().mockReturnThis(),
  build: jest.fn().mockReturnValue({ sign: jest.fn() }),
});

jest.mock('@stellar/stellar-sdk', () => ({
  Keypair: {
    fromSecret: jest.fn(() => ({
      publicKey: () => 'GBACKEND',
      sign: jest.fn(),
    })),
  },
  Networks: { TESTNET: 'Test SDF Network ; September 2015' },
  TransactionBuilder: jest.fn().mockImplementation(() => buildTxBuilderMock()),
  Operation: { manageData: jest.fn(() => ({ type: 'manageData' })) },
  Memo: { text: jest.fn((v) => v) },
  Horizon: { Server: jest.fn() },
}));

describe('ContributionContractService', () => {
  let service: ContributionContractService;
  let serverMock: any;

  beforeEach(() => {
    const { Horizon, TransactionBuilder } = jest.requireMock('@stellar/stellar-sdk');
    serverMock = {
      loadAccount: jest.fn().mockResolvedValue({ id: 'GBACKEND', sequence: '1' }),
      submitTransaction: jest.fn().mockResolvedValue({ hash: 'TX123' }),
      transactions: jest.fn(),
    };
    Horizon.Server.mockImplementation(() => serverMock);
    (TransactionBuilder as jest.Mock).mockClear();

    const config = new ConfigService({
      STELLAR_SECRET_KEY: 'S' + 'C'.repeat(55),
      STELLAR_HORIZON_URL: 'https://horizon-testnet.stellar.org',
    });
    service = new ContributionContractService(config);
  });

  afterEach(() => jest.clearAllMocks());

  describe('record', () => {
    it('submits a signed transaction and returns its hash', async () => {
      const hash = await service.record('GCONTRIB', 'a'.repeat(64), 'course-1');
      expect(hash).toBe('TX123');
      expect(serverMock.submitTransaction).toHaveBeenCalled();
    });

    it('returns null when submission fails', async () => {
      serverMock.submitTransaction.mockRejectedValue(new Error('testnet down'));
      const hash = await service.record('GCONTRIB', 'a'.repeat(64), 'course-1');
      expect(hash).toBeNull();
    });

    it('returns null when no secret key is configured', async () => {
      const config = new ConfigService({});
      const keyless = new ContributionContractService(config);
      const hash = await keyless.record('GCONTRIB', 'a'.repeat(64), 'course-1');
      expect(hash).toBeNull();
      expect(serverMock.submitTransaction).not.toHaveBeenCalled();
    });
  });

  describe('verify (memo scan)', () => {
    const resourceHash = 'abcdef'.repeat(10) + '12'; // 62 chars; memo = first 28
    const memo = resourceHash.substring(0, 28);

    it('finds the anchor on the first page', async () => {
      serverMock.transactions.mockReturnValue({
        forAccount: jest.fn().mockReturnThis(),
        call: jest.fn().mockResolvedValue(mockPage([memo])),
      });
      await expect(service.verify(resourceHash)).resolves.toBe(true);
    });

    it('follows pagination to find anchors older than the first page', async () => {
      const firstPage = {
        records: [{ memo: 'zzz' }],
        next: jest.fn().mockResolvedValue(mockPage([memo])),
      };
      serverMock.transactions.mockReturnValue({
        forAccount: jest.fn().mockReturnThis(),
        call: jest.fn().mockResolvedValue(firstPage),
      });
      await expect(service.verify(resourceHash)).resolves.toBe(true);
      expect(firstPage.next).toHaveBeenCalled();
    });

    it('returns false when the anchor is not in any page', async () => {
      const firstPage = {
        records: [{ memo: 'unrelated' }],
        next: jest.fn().mockResolvedValue(null),
      };
      serverMock.transactions.mockReturnValue({
        forAccount: jest.fn().mockReturnThis(),
        call: jest.fn().mockResolvedValue(firstPage),
      });
      await expect(service.verify(resourceHash)).resolves.toBe(false);
    });
  });

  describe('verifyByTransactionHash', () => {
    it('looks the transaction up directly and returns true when successful', async () => {
      const builder = {
        transaction: jest.fn().mockReturnThis(),
        call: jest.fn().mockResolvedValue({ id: 'TX123', successful: true }),
        getTransaction: jest.fn(),
        forAccount: jest.fn().mockReturnThis(),
      };
      serverMock.transactions.mockReturnValue(builder);
      await expect(service.verifyByTransactionHash('TX123')).resolves.toBe(true);
      expect(builder.transaction).toHaveBeenCalledWith('TX123');
      expect(builder.call).toHaveBeenCalled();
    });

    it('returns false when the transaction is not found', async () => {
      const builder = {
        transaction: jest.fn().mockReturnThis(),
        call: jest.fn().mockRejectedValue(new Error('not found')),
        forAccount: jest.fn().mockReturnThis(),
      };
      serverMock.transactions.mockReturnValue(builder);
      await expect(service.verifyByTransactionHash('TX404')).resolves.toBe(false);
    });
  });

  describe('getContributions', () => {
    it('returns the hash memos from the account history', async () => {
      const memo = 'abc123'.padEnd(28, '0');
      serverMock.transactions.mockReturnValue({
        forAccount: jest.fn().mockReturnThis(),
        call: jest.fn().mockResolvedValue({
          records: [{ memo }, { memo: 'not-a-hash-memo' }],
          next: jest.fn().mockResolvedValue(null),
        }),
      });
      const hashes = await service.getContributions();
      expect(hashes).toEqual([memo]);
    });
  });
});
