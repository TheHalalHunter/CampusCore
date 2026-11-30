import { IsString, IsOptional } from 'class-validator';
import { ApiPropertyOptional } from '@nestjs/swagger';

export class ReportFailedLoginDto {
  @ApiPropertyOptional({ description: 'Email that failed to log in' })
  @IsOptional()
  @IsString()
  email?: string;

  @ApiPropertyOptional({ description: 'Firebase error code, e.g. wrong-password' })
  @IsOptional()
  @IsString()
  reason?: string;
}
