import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import {
  Keypair,
  Networks,
  TransactionBuilder,
  Operation,
  Memo,
  Horizon,
} from '@stellar/stellar-sdk';

/** Safety cap when walking transaction pages (200 records per page). */
const MAX_VERIFY_PAGES = 25;

const MEMO_HASH_PATTERN = /^[0-9a-f]{28}$/;

@Injectable()
export class ContributionContractService {
  private readonly logger = new Logger(ContributionContractService.name);
  private readonly server: Horizon.Server;
  private keypair: Keypair;
  private readonly networkPassphrase: string;

  constructor(private readonly config: ConfigService) {
    const horizonUrl =
      this.config.get<string>('STELLAR_HORIZON_URL') || 'https://horizon-testnet.stellar.org';
    this.server = new Horizon.Server(horizonUrl);
    this.networkPassphrase = Networks.TESTNET;
    const secretKey = this.config.get<string>('STELLAR_SECRET_KEY');
    if (secretKey) {
      this.keypair = Keypair.fromSecret(secretKey);
    }
  }

  /**
   * Record a resource contribution on Stellar Testnet.
   * The anchored value is the resource's content hash — no PII is included;
   * `contributorAddress` and `courseId` are accepted for API symmetry only.
   */
  async record(
    contributorAddress: string,
    resourceHash: string,
    courseId: string,
  ): Promise<string> {
    void contributorAddress;
    void courseId;
    if (!this.keypair) {
      this.logger.warn('STELLAR_SECRET_KEY not set — skipping on-chain record');
      return null;
    }
    try {
      const account = await this.server.loadAccount(this.keypair.publicKey());
      const truncatedHash = resourceHash.substring(0, 28);
      const dataValue = resourceHash.substring(0, 64);
      const tx = new TransactionBuilder(account, {
        fee: '100',
        networkPassphrase: this.networkPassphrase,
      })
        .addOperation(
          Operation.manageData({
            name: 'cc_resource',
            value: dataValue,
          }),
        )
        .addMemo(Memo.text(truncatedHash))
        .setTimeout(30)
        .build();
      tx.sign(this.keypair);
      const result = await this.server.submitTransaction(tx);
      return result.hash;
    } catch (error) {
      this.logger.error(
        'Failed to record contribution on Stellar',
        error?.message ?? String(error),
      );
      return null;
    }
  }

  /**
   * Exact verification by the stored transaction hash — a single Horizon
   * lookup, independent of how many transactions the account has since.
   */
  async verifyByTransactionHash(txHash: string): Promise<boolean> {
    if (!txHash) return false;
    try {
      const tx = await this.server.transactions().transaction(txHash).call();
      return !!tx && (tx as any).successful !== false;
    } catch (error) {
      this.logger.error(
        `Failed to verify transaction ${txHash} on Stellar`,
        error?.message ?? String(error),
      );
      return false;
    }
  }

  /**
   * Verify a resource hash was anchored, by matching the truncated hash
   * against the backend account's transaction memos. Pages through history
   * so anchors older than the first 200 transactions are still found.
   */
  async verify(resourceHash: string): Promise<boolean> {
    if (!this.keypair) return false;
    const truncatedHash = resourceHash?.substring(0, 28);
    if (!truncatedHash) return false;
    try {
      let page = await this.server.transactions().forAccount(this.keypair.publicKey()).call();
      let pages = 0;
      while (page && pages < MAX_VERIFY_PAGES) {
        if (page.records.some((tx) => tx.memo === truncatedHash)) {
          return true;
        }
        const next = await page.next();
        if (!next || !next.records?.length) break;
        page = next;
        pages += 1;
      }
      return false;
    } catch (error) {
      this.logger.error(
        'Failed to verify contribution on Stellar',
        error?.message ?? String(error),
      );
      return false;
    }
  }

  /**
   * List the resource-hash memos anchored by the backend account,
   * newest first, across up to MAX_VERIFY_PAGES of history.
   */
  async getContributions(): Promise<string[]> {
    if (!this.keypair) return [];
    const hashes: string[] = [];
    try {
      let page = await this.server.transactions().forAccount(this.keypair.publicKey()).call();
      let pages = 0;
      while (page && pages < MAX_VERIFY_PAGES) {
        for (const tx of page.records) {
          if (typeof tx.memo === 'string' && MEMO_HASH_PATTERN.test(tx.memo)) {
            hashes.push(tx.memo);
          }
        }
        const next = await page.next();
        if (!next || !next.records?.length) break;
        page = next;
        pages += 1;
      }
      return hashes;
    } catch (error) {
      this.logger.error('Failed to list contributions on Stellar', error?.message ?? String(error));
      return [];
    }
  }
}
