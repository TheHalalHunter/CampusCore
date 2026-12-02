import { Controller, Get, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiQuery } from '@nestjs/swagger';
import { SearchService } from './search.service';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';

@ApiTags('Search')
@UseGuards(JwtAuthGuard)
@Controller('search')
export class SearchController {
  constructor(private readonly service: SearchService) {}

  @Get()
  @ApiOperation({ summary: 'Global search across courses, resources and Q&A' })
  @ApiQuery({ name: 'q', required: true, description: 'Search query' })
  @ApiQuery({
    name: 'type',
    required: false,
    enum: ['all', 'courses', 'resources', 'questions'],
    description: 'Result type filter',
  })
  @ApiQuery({
    name: 'limit',
    required: false,
    type: Number,
    description: 'Max results per group (default 5)',
  })
  search(
    @Query('q') q: string,
    @Query('type') type: string = 'all',
    @Query('limit') limit = 5,
    @CurrentUser() user: any,
  ) {
    return this.service.search(q, type, +limit, user?.id);
  }
}
