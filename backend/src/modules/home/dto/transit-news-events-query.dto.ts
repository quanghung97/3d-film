import { ApiPropertyOptional } from '@nestjs/swagger';
import { Transform, Type } from 'class-transformer';
import {
  IsISO8601,
  IsInt,
  IsOptional,
  IsString,
  Max,
  Min,
} from 'class-validator';

import { toArray } from './transforms';

const MAX_LIMIT = 200;

/**
 * GET /transit-news/events — event-scoped filters forwarded to the partner's
 * `GET /partner/panchanga/events`. `from`/`to`/`timezone` are optional; when
 * omitted the service builds the default 14-day window in the user's timezone.
 */
export class TransitNewsEventsQueryDto {
  @ApiPropertyOptional({ example: '2026-08-15T00:00:00Z' })
  @IsOptional()
  @IsISO8601()
  from?: string;

  @ApiPropertyOptional({ example: '2026-08-29T00:00:00Z' })
  @IsOptional()
  @IsISO8601()
  to?: string;

  @ApiPropertyOptional({ example: 'Asia/Ho_Chi_Minh' })
  @IsOptional()
  @IsString()
  timezone?: string;

  @ApiPropertyOptional({
    type: String,
    example: 'sun,moon',
    description: 'Keep only events for these transiting planets',
  })
  @IsOptional()
  @Transform(toArray)
  @IsString({ each: true })
  planets?: string[];

  @ApiPropertyOptional({
    type: String,
    example: 'moon,saturn',
    description: 'Drop events for these transiting planets',
  })
  @IsOptional()
  @Transform(toArray)
  @IsString({ each: true })
  excludePlanets?: string[];

  @ApiPropertyOptional({
    type: String,
    example: 'sunrise,sunset',
    description: 'Keep only these event types',
  })
  @IsOptional()
  @Transform(toArray)
  @IsString({ each: true })
  eventTypes?: string[];

  @ApiPropertyOptional({
    type: Number,
    example: 100,
    description: 'Max rows from the partner (capped at 200)',
  })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(MAX_LIMIT)
  limit?: number = 100;

  @ApiPropertyOptional({ type: Number, example: 1 })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  page?: number = 1;
}
