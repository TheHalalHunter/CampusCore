import { Injectable, NotFoundException } from '@nestjs/common';
import { Injectable, NotFoundException, Logger } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, DataSource } from 'typeorm';
import { Course } from './entities/course.entity';

@Injectable()
export class CoursesService {
  private readonly logger = new Logger(CoursesService.name);

  constructor(
    @InjectRepository(Course)
    private readonly repo: Repository<Course>,
    private readonly dataSource: DataSource,
  ) {}

  /** All active courses for a department — accessible to every student regardless of level */
  async findByDepartment(departmentId: string): Promise<Course[]> {
    // Try TypeORM first
    const results = await this.repo.find({
      where: { departmentId, isActive: true },
      order: { academicLevel: 'ASC', semester: 'ASC' },
    });
    this.logger.log(`findByDepartment(${departmentId}) → ${results.length} courses via TypeORM`);

    if (results.length === 0) {
      // Fallback: raw SQL to debug
      const raw = await this.dataSource.query(
        `SELECT * FROM courses WHERE department_id = $1 AND is_active = true ORDER BY academic_level ASC, semester ASC`,
        [departmentId],
      );
      this.logger.log(`findByDepartment raw SQL → ${raw.length} courses`);
      return raw;
    }
    return results;
  }

  /** Filter by level — e.g. a 500L student browsing 200L courses to download past questions */
  findByLevel(departmentId: string, level: string): Promise<Course[]> {
    return this.repo.find({
      where: { departmentId, academicLevel: level, isActive: true },
      order: { semester: 'ASC' },
    });
  }

  async findOne(id: string): Promise<Course> {
    const course = await this.repo.findOne({ where: { id } });
    if (!course) throw new NotFoundException('Course not found');
    return course;
  }

  create(data: Partial<Course>): Promise<Course> {
    return this.repo.save(this.repo.create(data));
  }

  async update(id: string, data: Partial<Course>): Promise<Course> {
    const course = await this.findOne(id);
    Object.assign(course, data);
    return this.repo.save(course);
  }

  async remove(id: string): Promise<void> {
    const course = await this.findOne(id);
    await this.repo.remove(course);
  }
}
