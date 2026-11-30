import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, ILike } from 'typeorm';
import { Course } from '../courses/entities/course.entity';
import { Resource, ResourceStatus } from '../resources/entities/resource.entity';
import { Question } from '../community/entities/question.entity';

export interface SearchResults {
  courses: Course[];
  resources: Resource[];
  questions: Question[];
  total: number;
}

@Injectable()
export class SearchService {
  constructor(
    @InjectRepository(Course)
    private readonly coursesRepo: Repository<Course>,
    @InjectRepository(Resource)
    private readonly resourcesRepo: Repository<Resource>,
    @InjectRepository(Question)
    private readonly questionsRepo: Repository<Question>,
  ) {}

  async search(
    query: string,
    type: string = 'all',
    limit: number = 5,
    userId?: string,
  ): Promise<SearchResults> {
    const q = query?.trim() ?? '';
    if (!q) return { courses: [], resources: [], questions: [], total: 0 };

    const pattern = ILike(`%${q}%`);
    const cap = Math.min(limit, 5);

    let courses: Course[] = [];
    let resources: Resource[] = [];
    let questions: Question[] = [];

    // Courses — match title, courseCode, description (active only)
    if (type === 'all' || type === 'courses') {
      courses = await this.coursesRepo.find({
        where: [
          { title: pattern, isActive: true },
          { courseCode: pattern, isActive: true },
          { description: pattern, isActive: true },
        ],
        take: cap,
        order: { title: 'ASC' },
      });
    }

    // Resources — match title, description (approved only)
    if (type === 'all' || type === 'resources') {
      resources = await this.resourcesRepo.find({
        where: [
          { title: pattern, status: ResourceStatus.APPROVED },
          { description: pattern, status: ResourceStatus.APPROVED },
        ],
        take: cap,
        order: { downloadCount: 'DESC' },
      });
    }

    // Questions — match title, body (not flagged)
    if (type === 'all' || type === 'questions') {
      questions = await this.questionsRepo.find({
        where: [
          { title: pattern, isFlagged: false },
          { body: pattern, isFlagged: false },
        ],
        take: cap,
        order: { createdAt: 'DESC' },
      });
    }

    return {
      courses,
      resources,
      questions,
      total: courses.length + resources.length + questions.length,
    };
  }
}
