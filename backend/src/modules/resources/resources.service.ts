import { Injectable, NotFoundException, ForbiddenException, BadRequestException, Logger } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Resource, ResourceStatus } from './entities/resource.entity';
import { UserRole } from '../users/enums/user-role.enum';
import { User } from '../users/entities/user.entity';
import { GamificationService } from '../gamification/gamification.service';
import { NotificationsService } from '../notifications/notifications.service';
import { NotificationType } from '../notifications/entities/notification.entity';
import { SubmitResourceDto } from './dto/submit-resource.dto';
import { StellarService } from '../stellar/stellar.service';
import { computeResourceHash } from './utils/resource-hash';

@Injectable()
export class ResourcesService {
  private readonly logger = new Logger(ResourcesService.name);

  constructor(
    @InjectRepository(Resource)
    private readonly repo: Repository<Resource>,
    private readonly gamification: GamificationService,
    private readonly notifications: NotificationsService,
    private readonly stellarService: StellarService,
  ) {}

  /** Public: approved resources — filtered by courseId and/or departmentId */
  findByCourse(
    courseId: string | undefined,
    page = 1,
    limit = 20,
    departmentId?: string,
  ): Promise<[Resource[], number]> {
    const where: any = { status: ResourceStatus.APPROVED };
    if (courseId) where.courseId = courseId;
    return this.repo.findAndCount({
      where,
      order: { createdAt: 'DESC' },
      skip: (page - 1) * limit,
      take: Math.min(limit, 50),
    });
  }

  async findOne(id: string): Promise<Resource> {
    const resource = await this.repo.findOne({ where: { id } });
    if (!resource) throw new NotFoundException('Resource not found');
    return resource;
  }

  /** Public access — only returns approved resources */
  async findOnePublic(id: string): Promise<Resource> {
    const resource = await this.repo.findOne({
      where: { id, status: ResourceStatus.APPROVED },
    });
    if (!resource) throw new NotFoundException('Resource not found');
    return resource;
  }

  /** Submit a resource — auto-approved and marked official for admins/lecturers */
  async submit(uploader: User, dto: SubmitResourceDto): Promise<Resource> {
    const isPrivileged = uploader.role === UserRole.ADMIN || uploader.role === UserRole.LECTURER;
    const resource = this.repo.create({
      title: dto.title,
      fileUrl: dto.fileUrl,
      type: dto.type,
      courseId: dto.courseId,
      description: dto.description,
      fileType: dto.fileType,
      fileSize: dto.fileSize,
      academicYear: dto.academicYear,
      uploaderId: uploader.id,
      status: isPrivileged ? ResourceStatus.APPROVED : ResourceStatus.PENDING,
      isOfficial: isPrivileged,
    });
    return this.repo.save(resource);
  }

  /** Moderator/Admin approves or rejects */
  async review(
    id: string,
    reviewer: User,
    status: ResourceStatus.APPROVED | ResourceStatus.REJECTED,
    reviewNote?: string,
  ): Promise<Resource> {
    if (reviewer.role !== UserRole.MODERATOR && reviewer.role !== UserRole.ADMIN) {
      throw new ForbiddenException('Only moderators and admins can review resources');
    }
    const resource = await this.findOne(id);
    resource.status = status;
    resource.reviewedBy = reviewer.id;
    resource.reviewNote = reviewNote;
    let latest = await this.repo.save(resource);

    // Award reputation points and notify uploader
    if (status === ResourceStatus.APPROVED) {
      const uploader = await this.repo.manager.findOne(User, {
        where: { id: resource.uploaderId },
      });

      // Anchor a fingerprint of the actual material on Stellar Testnet —
      // only admins can trigger on-chain verification.
      // failure at any point must NEVER block the approval itself.
      if (reviewer.role === UserRole.ADMIN) {
        try {
          const resourceHash = await computeResourceHash(
            resource.fileUrl,
            resource.id,
            resource.courseId,
          );
          if (!resourceHash) {
            this.logger.warn(
              `Could not hash the material for resource ${resource.id} — skipping on-chain anchor`,
            );
          } else {
            // Persist the hash BEFORE submitting on-chain, so a later DB
            // failure can never leave an on-chain anchor with no DB record.
            resource.resourceHash = resourceHash;
            try {
              latest = await this.repo.save(resource);
            } catch (dbError) {
              this.logger.error(
                `Failed to persist resource hash for ${resource.id} — skipping on-chain anchor`,
                dbError?.stack,
              );
              throw dbError; // handled by the outer catch — approval continues
            }

            let txHash: string | null = null;
            try {
              txHash = await this.stellarService.recordContribution(
                uploader?.stellarAddress ?? this.stellarService.getBackendAddress(),
                resourceHash,
                resource.courseId,
              );
            } catch (stellarError) {
              this.logger.warn(
                `Stellar record failed for resource ${resource.id}: ${stellarError?.message ?? stellarError}`,
              );
            }

            if (txHash) {
              resource.stellarTxHash = txHash;
              resource.stellarVerifiedAt = new Date();
            try {
              latest = await this.repo.save(resource);
            } catch (dbError) {
              // The anchor exists on-chain but the row lost it — surface
              // loudly so an operator can reconcile resource.id ↔ txHash.
              this.logger.error(
                `On-chain tx ${txHash} for resource ${resource.id} could not be persisted — anchor orphaned, reconcile manually`,
                dbError?.stack,
              );
            }
          }
        }
      } catch (stellarError) {
        this.logger.warn(
          `Stellar anchoring skipped for resource ${resource.id}: ${stellarError?.message ?? stellarError}`,
        );
      }
      } // end if (reviewer.role === UserRole.ADMIN)

      await this.gamification.awardPoints(
        resource.uploaderId,
        'UPLOAD_APPROVED',
        uploader?.stellarAddress,
      );
      await this.gamification.checkAndAwardBadges(resource.uploaderId);
      await this.notifications.create({
        userId: resource.uploaderId,
        title: 'Upload Approved! 🎉',
        body: `Your resource "${resource.title}" has been approved and is now live.`,
        type: NotificationType.UPLOAD_APPROVED,
        relatedId: resource.id,
        fcmToken: uploader?.fcmToken,
      });
    } else {
      const uploader = await this.repo.manager.findOne(User, {
        where: { id: resource.uploaderId },
      });
      await this.notifications.create({
        userId: resource.uploaderId,
        title: 'Upload Not Approved',
        body: reviewNote
          ? `Your resource "${resource.title}" was not approved. Reason: ${reviewNote}`
          : `Your resource "${resource.title}" was not approved.`,
        type: NotificationType.UPLOAD_REJECTED,
        relatedId: resource.id,
        fcmToken: uploader?.fcmToken,
      });
    }

    return latest;
  }

  /** Pending resources queue for moderators */
  findPending(): Promise<Resource[]> {
    return this.repo.find({
      where: { status: ResourceStatus.PENDING },
      order: { createdAt: 'ASC' },
    });
  }

  /** All resources for admin view */
  findAll(): Promise<Resource[]> {
    return this.repo.find({
      order: { createdAt: 'DESC' },
    });
  }

  async incrementDownload(id: string): Promise<void> {
    await this.repo.increment({ id }, 'downloadCount', 1);
  }

  async updateMetadata(
    id: string,
    data: {
      title?: string;
      courseId?: string;
      type?: string;
      description?: string;
      academicYear?: string;
    },
  ): Promise<Resource> {
    const resource = await this.findOne(id);
    if (data.title) resource.title = data.title;
    if (data.courseId) resource.courseId = data.courseId;
    if (data.type) resource.type = data.type as any;
    if (data.description !== undefined) resource.description = data.description;
    if (data.academicYear !== undefined) resource.academicYear = data.academicYear;
    return this.repo.save(resource);
  }

  /** Admin-only: anchor an approved resource on Stellar (idempotent) */
  async stellarVerify(id: string, adminUser: User): Promise<Resource> {
    if (adminUser.role !== UserRole.ADMIN) {
      throw new ForbiddenException('Only admins can trigger Stellar verification');
    }
    const resource = await this.findOne(id);
    if (resource.status !== ResourceStatus.APPROVED) {
      throw new BadRequestException('Only approved resources can be verified on Stellar');
    }
    // Idempotent — already anchored
    if (resource.stellarTxHash) {
      return resource;
    }

    const resourceHash = await computeResourceHash(resource.fileUrl, resource.id, resource.courseId);
    if (!resourceHash) {
      this.logger.warn(
        `Could not hash material for resource ${resource.id} — skipping on-chain anchor`,
      );
      return resource;
    }

    // Persist hash before the on-chain call
    resource.resourceHash = resourceHash;
    let latest = await this.repo.save(resource);

    let txHash: string | null = null;
    try {
      txHash = await this.stellarService.recordContribution(
        this.stellarService.getBackendAddress(),
        resourceHash,
        resource.courseId,
      );
    } catch (stellarError) {
      this.logger.warn(
        `Stellar verification failed for resource ${resource.id}: ${stellarError?.message ?? stellarError}`,
      );
      return latest;
    }

    if (txHash) {
      resource.stellarTxHash = txHash;
      resource.stellarVerifiedAt = new Date();
      latest = await this.repo.save(resource);
    }

    return latest;
  }
}
