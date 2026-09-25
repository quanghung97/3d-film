import { ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { IsInt, IsOptional, Min } from 'class-validator';

/**
 * `GET /synastry/:id/events?after=` — resume cursor. Bound as a whole DTO so
 * the global ValidationPipe validates it; `@Type(() => Number)` is required
 * because implicit conversion is off (see `PaginationQueryDto`).
 */
export class SynastryStreamQueryDto {
  @ApiPropertyOptional({
    example: 0,
    description: 'last sequence already seen',
  })
  @Type(() => Number)
  @IsInt()
  @Min(0)
  @IsOptional()
  after: number = 0;
}
