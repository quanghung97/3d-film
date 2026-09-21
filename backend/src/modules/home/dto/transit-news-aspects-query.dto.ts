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
 * GET /transit-news/aspects — aspect-scoped filters forwarded to the partner's
 * `GET /partner/panchanga/aspects`. `from`/`to`/`timezone` are optional; when
 * omitted the service builds the default 14-day window in the user's timezone.
 * An aspect has two planets, so the casting/receiving sides are filtered
 * independently.
 */
export class TransitNewsAspectsQueryDto {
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
    example: 'jupiter,mars',
    description: 'Keep only aspects cast BY these planets',
  })
  @IsOptional()
  @Transform(toArray)
  @IsString({ each: true })
  aspectingPlanets?: string[];

  @ApiPropertyOptional({
    type: String,
    example: 'saturn',
    description: 'Keep only aspects received BY these planets',
  })
  @IsOptional()
  @Transform(toArray)
  @IsString({ each: true })
  aspectedPlanets?: string[];

  @ApiPropertyOptional({
    type: String,
    example: '7th House,5th House',
    description:
      "Keep only these aspect types. Partner Drishti spelling ('7th House'), NOT Western angular names",
  })
  @IsOptional()
  @Transform(toArray)
  @IsString({ each: true })
  aspectTypes?: string[];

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
