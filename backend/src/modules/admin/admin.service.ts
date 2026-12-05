import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Not, Repository } from 'typeorm';
import { User } from '../users/entities/user.entity';
import { UserRole } from '../users/enums/user-role.enum';
import { Resource, ResourceStatus } from '../resources/entities/resource.entity';
import { Question } from '../community/entities/question.entity';
import { Answer } from '../community/entities/answer.entity';
import { StudyGroup } from '../study-groups/entities/study-group.entity';
import { Department } from '../departments/entities/department.entity';

@Injectable()
export class AdminService {
  constructor(
    @InjectRepository(User)
    private readonly usersRepo: Repository<User>,
    @InjectRepository(Resource)
    private readonly resourcesRepo: Repository<Resource>,
    @InjectRepository(Question)
    private readonly questionsRepo: Repository<Question>,
    @InjectRepository(Answer)
    private readonly answersRepo: Repository<Answer>,
    @InjectRepository(StudyGroup)
    private readonly studyGroupsRepo: Repository<StudyGroup>,
    @InjectRepository(Department)
    private readonly departmentsRepo: Repository<Department>,
  ) {}

  async getPlatformStats(): Promise<object> {
    const totalUsers = await this.usersRepo.count({
      where: { role: Not(UserRole.ADMIN) },
    });
    const activeUsers = await this.usersRepo.count({
      where: { isActive: true, role: Not(UserRole.ADMIN) },
    });
    const byRole = await this.usersRepo
      .createQueryBuilder('u')
      .select('u.role', 'role')
      .addSelect('COUNT(*)', 'count')
      .where('u.role != :adminRole', { adminRole: UserRole.ADMIN })
      .groupBy('u.role')
      .getRawMany();

    return { totalUsers, activeUsers, byRole };
  }

  async getAllUsers(page = 1, limit = 20): Promise<{ users: User[]; total: number }> {
    const [users, total] = await this.usersRepo.findAndCount({
      where: { role: Not(UserRole.ADMIN) },
      skip: (page - 1) * limit,
      take: limit,
      order: { createdAt: 'DESC' },
    });
    return { users, total };
  }

  async suspendUser(id: string): Promise<void> {
    await this.usersRepo.update(id, { isActive: false });
  }

  async activateUser(id: string): Promise<void> {
    await this.usersRepo.update(id, { isActive: true });
  }

  async changeUserRole(id: string, role: UserRole): Promise<void> {
    await this.usersRepo.update(id, { role });
  }

  async getAnalytics(): Promise<object> {
    const now = new Date();
    const todayStart = new Date(now.getFullYear(), now.getMonth(), now.getDate());
    const weekStart = new Date(todayStart);
    weekStart.setDate(weekStart.getDate() - 6);
    const sevenDaysAgo = new Date(todayStart);
    sevenDaysAgo.setDate(sevenDaysAgo.getDate() - 6);

    const [
      totalUsers,
      newUsersToday,
      newUsersThisWeek,
      activeUsersToday,
      totalResources,
      pendingResources,
      approvedResources,
      totalQuestions,
      totalAnswers,
      totalStudyGroups,
      topDepartmentsRaw,
      usersByLevelRaw,
      resourcesPerDayRaw,
      signupsPerDayRaw,
      usersByRoleRaw,
    ] = await Promise.all([
      this.usersRepo.count({ where: { role: Not(UserRole.ADMIN) } }),

      this.usersRepo
        .createQueryBuilder('u')
        .where('u.created_at >= :todayStart', { todayStart })
        .andWhere('u.role != :adminRole', { adminRole: UserRole.ADMIN })
        .getCount(),

      this.usersRepo
        .createQueryBuilder('u')
        .where('u.created_at >= :weekStart', { weekStart })
        .andWhere('u.role != :adminRole', { adminRole: UserRole.ADMIN })
        .getCount(),

      this.usersRepo
        .createQueryBuilder('u')
        .where('u.last_seen_at >= :todayStart', { todayStart })
        .andWhere('u.role != :adminRole', { adminRole: UserRole.ADMIN })
        .getCount(),

      this.resourcesRepo.count(),

      this.resourcesRepo.count({ where: { status: ResourceStatus.PENDING } }),

      this.resourcesRepo.count({ where: { status: ResourceStatus.APPROVED } }),

      this.questionsRepo.count(),

      this.answersRepo.count(),

      this.studyGroupsRepo.count(),

      this.usersRepo
        .createQueryBuilder('u')
        .innerJoin(Department, 'd', 'd.id = u.department_id')
        .select('d.name', 'name')
        .addSelect('COUNT(u.id)', 'userCount')
        .where('u.department_id IS NOT NULL')
        .andWhere('u.role != :adminRole', { adminRole: UserRole.ADMIN })
        .groupBy('d.id')
        .addGroupBy('d.name')
        .orderBy('COUNT(u.id)', 'DESC')
        .limit(10)
        .getRawMany(),

      this.usersRepo
        .createQueryBuilder('u')
        .select('u.academic_level', 'level')
        .addSelect('COUNT(*)', 'count')
        .where('u.academic_level IS NOT NULL')
        .andWhere('u.role != :adminRole', { adminRole: UserRole.ADMIN })
        .groupBy('u.academic_level')
        .orderBy('u.academic_level', 'ASC')
        .getRawMany(),

      this.resourcesRepo
        .createQueryBuilder('r')
        .select("TO_CHAR(DATE(r.created_at), 'YYYY-MM-DD')", 'date')
        .addSelect('COUNT(*)', 'count')
        .where('r.created_at >= :sevenDaysAgo', { sevenDaysAgo })
        .groupBy('DATE(r.created_at)')
        .orderBy('DATE(r.created_at)', 'ASC')
        .getRawMany(),

      this.usersRepo
        .createQueryBuilder('u')
        .select("TO_CHAR(DATE(u.created_at), 'YYYY-MM-DD')", 'date')
        .addSelect('COUNT(*)', 'count')
        .where('u.created_at >= :sevenDaysAgo', { sevenDaysAgo })
        .andWhere('u.role != :adminRole', { adminRole: UserRole.ADMIN })
        .groupBy('DATE(u.created_at)')
        .orderBy('DATE(u.created_at)', 'ASC')
        .getRawMany(),

      this.usersRepo
        .createQueryBuilder('u')
        .select('u.role', 'role')
        .addSelect('COUNT(*)', 'count')
        .where('u.role != :adminRole', { adminRole: UserRole.ADMIN })
        .groupBy('u.role')
        .getRawMany(),
    ]);

    const topDepartments = topDepartmentsRaw.map((r) => ({
      name: r.name as string,
      userCount: parseInt(r.userCount as string, 10),
    }));

    const usersByLevel = usersByLevelRaw.map((r) => ({
      level: r.level as string,
      count: parseInt(r.count as string, 10),
    }));

    const resourcesPerDay = resourcesPerDayRaw.map((r) => ({
      date: r.date as string,
      count: parseInt(r.count as string, 10),
    }));

    const signupsPerDay = signupsPerDayRaw.map((r) => ({
      date: r.date as string,
      count: parseInt(r.count as string, 10),
    }));

    const usersByRole = usersByRoleRaw.map((r) => ({
      role: r.role as string,
      count: parseInt(r.count as string, 10),
    }));

    return {
      totalUsers,
      newUsersToday,
      newUsersThisWeek,
      activeUsersToday,
      totalResources,
      pendingResources,
      approvedResources,
      totalQuestions,
      totalAnswers,
      totalStudyGroups,
      topDepartments,
      usersByLevel,
      resourcesPerDay,
      signupsPerDay,
      usersByRole,
    };
  }
}
