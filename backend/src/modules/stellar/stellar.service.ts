import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Keypair } from '@stellar/stellar-sdk';
import { ReputationContractService } from './contracts/reputation.contract';
import { BadgeContractService } from './contracts/badge.contract';
import { ContributionContractService } from './contracts/contribution.contract';
import { Resource } from '../resources/entities/resource.entity';
import { computeResourceHash } from '../resources/utils/resource-hash';

export interface ResourceVerification {
  resourceHash: string | null;
  txHash: string | null;
  onChain: boolean;
  /** true when the material fetched at verification time still hashes to the
   *  anchored value; null when there is no anchor or the fetch failed */
  contentHashMatches: boolean | null;
  stellarVerifiedAt: Date | null;
  explorerUrl: string | null;
}

@Injectable()
export class StellarService {
  private readonly logger = new Logger(StellarService.name);
  private networkPassphrase: string;
  private rpcUrl: string;
  private backendKeypair: Keypair;

  constructor(
    private configService: ConfigService,
    private reputationContract: ReputationContractService,
    private badgeContract: BadgeContractService,
    private contributionContract: ContributionContractService,
    @InjectRepository(Resource)
    private readonly resourcesRepository: Repository<Resource>,
  ) {
    this.initializeNetwork();
  }

  private initializeNetwork() {
    const network = this.configService.get('STELLAR_NETWORK', 'testnet');
    const isTestnet = network === 'testnet';

    this.networkPassphrase = isTestnet
      ? 'Test SDF Network ; September 2015'
      : 'Public Global Stellar Network ; September 2015';
    this.rpcUrl = isTestnet
      ? 'https://soroban-testnet.stellar.org'
      : 'https://soroban-mainnet.stellar.org';

    const backendSecret = this.configService.get('STELLAR_SECRET_KEY');
    if (!backendSecret) {
      this.logger.warn('STELLAR_SECRET_KEY not set — Stellar operations will fail');
    } else {
      this.backendKeypair = Keypair.fromSecret(backendSecret);
      this.logger.log(
        `Stellar initialized on ${network} — Backend address: ${this.backendKeypair.publicKey()}`,
      );
    }
  }

  /**
   * Award reputation points to a student on-chain
   * Called by GamificationService when a reputation event fires
   */
  async awardReputationPoints(
    studentAddress: string,
    points: number,
    reason: string,
  ): Promise<string> {
    try {
      this.logger.debug(`Awarding ${points} points to ${studentAddress} for: ${reason}`);
      const txHash = await this.reputationContract.awardPoints(
        studentAddress,
        points,
        reason,
        this.backendKeypair,
        this.networkPassphrase,
        this.rpcUrl,
      );
      this.logger.log(`Awarded ${points} reputation points — Tx: ${txHash}`);
      return txHash;
    } catch (error) {
      this.logger.error(`Failed to award reputation: ${error.message}`, error.stack);
      throw error;
    }
  }

  /**
   * Mint a badge NFT to a student's wallet
   * Called by GamificationService when a badge is earned
   */
  async mintBadge(studentAddress: string, badgeType: string, metadataUri: string): Promise<string> {
    try {
      this.logger.debug(`Minting badge ${badgeType} to ${studentAddress}`);
      const txHash = await this.badgeContract.mint(
        studentAddress,
        badgeType,
        metadataUri,
        this.backendKeypair,
        this.networkPassphrase,
        this.rpcUrl,
      );
      this.logger.log(`Minted badge ${badgeType} — Tx: ${txHash}`);
      return txHash;
    } catch (error) {
      this.logger.error(`Failed to mint badge: ${error.message}`, error.stack);
      throw error;
    }
  }

  /**
   * Record a resource contribution on-chain
   * Called when a resource is approved
   */
  async recordContribution(
    studentAddress: string,
    resourceHash: string,
    courseId: string,
  ): Promise<string> {
    try {
      this.logger.debug(`Recording contribution ${resourceHash} from ${studentAddress}`);
      const txHash = await this.contributionContract.record(studentAddress, resourceHash, courseId);
      this.logger.log(`Recorded contribution — Tx: ${txHash}`);
      return txHash;
    } catch (error) {
      this.logger.error(`Failed to record contribution: ${error.message}`, error.stack);
      throw error;
    }
  }

  /**
   * Get on-chain reputation balance for a student
   */
  async getReputationBalance(studentAddress: string): Promise<number> {
    try {
      const balance = await this.reputationContract.getBalance(studentAddress, this.rpcUrl);
      return balance;
    } catch (error) {
      this.logger.error(`Failed to get reputation balance: ${error.message}`);
      return 0;
    }
  }

  /**
   * Get all badges held by a student on-chain
   */
  async getBadges(studentAddress: string): Promise<any[]> {
    try {
      const badges = await this.badgeContract.getBadges(studentAddress, this.rpcUrl);
      return badges;
    } catch (error) {
      this.logger.error(`Failed to get badges: ${error.message}`);
      return [];
    }
  }

  /**
   * Verify a resource contribution exists on-chain
   */
  async verifyContribution(resourceHash: string): Promise<boolean> {
    try {
      const exists = await this.contributionContract.verify(resourceHash);
      return exists;
    } catch (error) {
      this.logger.error(`Failed to verify contribution: ${error.message}`);
      return false;
    }
  }

  /**
   * Verify a resource by its database ID
   * Returns hash, tx, on-chain status, and explorer link
   */
  async verifyResourceById(resourceId: string): Promise<ResourceVerification> {
    const resource = await this.resourcesRepository.findOne({ where: { id: resourceId } });
    if (!resource) {
      return {
        resourceHash: null,
        txHash: null,
        onChain: false,
        contentHashMatches: null,
        stellarVerifiedAt: null,
        explorerUrl: null,
      };
    }

    let onChain = false;
    if (resource.stellarTxHash) {
      // Exact single-transaction lookup — immune to account history length
      onChain = await this.contributionContract.verifyByTransactionHash(resource.stellarTxHash);
    } else if (resource.resourceHash) {
      // Fallback for rows anchored before the tx hash was persisted
      onChain = await this.contributionContract.verify(resource.resourceHash);
    }

    // Recompute the material fingerprint so a replaced file is detected
    let contentHashMatches: boolean | null = null;
    if (resource.resourceHash) {
      const recomputed = await computeResourceHash(
        resource.fileUrl,
        resource.id,
        resource.courseId,
      );
      contentHashMatches = recomputed === null ? null : recomputed === resource.resourceHash;
    }

    return {
      resourceHash: resource.resourceHash ?? null,
      txHash: resource.stellarTxHash ?? null,
      onChain,
      contentHashMatches,
      stellarVerifiedAt: resource.stellarVerifiedAt ?? null,
      explorerUrl: resource.stellarTxHash
        ? `https://stellar.expert/explorer/testnet/tx/${resource.stellarTxHash}`
        : null,
    };
  }

  /**
   * Get backend wallet address
   */
  getBackendAddress(): string {
    return this.backendKeypair?.publicKey() || null;
  }
}
