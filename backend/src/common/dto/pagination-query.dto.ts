import { Type } from 'class-transformer';
import { IsInt, IsOptional, Max, Min } from 'class-validator';

import { DEFAULT_PAGE_SIZE, MAX_PAGE_SIZE } from '@common/constants';

/**
 * Offset pagination query (`?page=2&limit=20`). Bound to `@Query()` so the global
 * ValidationPipe validates and coerces it. `@Type(() => Number)` is required because
 * the global pipe does not enable implicit conversion — without it `page`/`limit`
 * arrive as strings and the numeric constraints never see a real number.
 */
export class PaginationQueryDto {
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @IsOptional()
  page: number = 1;

  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(MAX_PAGE_SIZE)
  @IsOptional()
  limit: number = DEFAULT_PAGE_SIZE;

  /** Rows to skip for the current page; derived, never sent by the client. */
  get offset(): number {
    return (this.page - 1) * this.limit;
  }
}
