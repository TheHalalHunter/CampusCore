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

@Injectable()
export class ContributionContractService {
  private readonly logger = new Logger(ContributionContractService.name);
  private readonly server: Horizon.Server;
  private keypair: Keypair;
  private readonly networkPassphrase: string;

  constructor(private readonly config: ConfigService) {
    const horizonUrl =
      this.config.get<string>('STELLAR_HORIZON_URL') ||
      'https://horizon-testnet.stellar.org';
    this.server = new Horizon.Server(horizonUrl);
    this.networkPassphrase = Networks.TESTNET;
    const secretKey = this.config.get<string>('STELLAR_SECRET_KEY');
    if (secretKey) {
      this.keypair = Keypair.fromSecret(secretKey);
    }
  }

  async record(
    contributorAddress: string,
    resourceHash: string,
    courseId: string,
  ): Promise<string> {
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

  async verify(resourceHash: string): Promise<boolean> {
    if (!this.keypair) return false;
    try {
      const transactions = await this.server
        .transactions()
        .forAccount(this.keypair.publicKey())
        .call();
      const truncatedHash = resourceHash.substring(0, 28);
      return transactions.records.some((tx) => tx.memo === truncatedHash);
    } catch (error) {
      this.logger.error(
        'Failed to verify contribution on Stellar',
        error?.message ?? String(error),
      );
      return false;
    }
  }

  async getContributions(contributorAddress: string): Promise<string[]> {
    // Returns list of resource hashes contributed by this address
    // For now returns empty array — full implementation would query account transactions
    return [];
  }
}
