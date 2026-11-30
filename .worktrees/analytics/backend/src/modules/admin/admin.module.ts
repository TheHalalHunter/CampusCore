import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { User } from '../users/entities/user.entity';
import { Resource } from '../resources/entities/resource.entity';
import { Question } from '../community/entities/question.entity';
import { Answer } from '../community/entities/answer.entity';
import { StudyGroup } from '../study-groups/entities/study-group.entity';
import { Department } from '../departments/entities/department.entity';
import { AdminService } from './admin.service';
import { AdminController } from './admin.controller';

@Module({
  imports: [
    TypeOrmModule.forFeature([
      User,
      Resource,
      Question,
      Answer,
      StudyGroup,
      Department,
    ]),
  ],
  providers: [AdminService],
  controllers: [AdminController],
})
export class AdminModule {}
