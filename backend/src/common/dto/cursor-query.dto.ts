import { Type } from 'class-transformer';
import { IsInt, IsOptional, IsString, Max, Min } from 'class-validator';

import { DEFAULT_PAGE_SIZE, MAX_PAGE_SIZE } from '@common/constants';

/**
 * Cursor (keyset) pagination query for infinite-scroll / large tables. The client
 * echoes an opaque cursor from the previous page: `after` (the prior `endCursor`)
 * to go forward, `before` (the prior `startCursor`) to go back. `@Type(() => Number)`
 * coerces `limit` — see the note in PaginationQueryDto.
 */
export class CursorQueryDto {
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(MAX_PAGE_SIZE)
  @IsOptional()
  limit: number = DEFAULT_PAGE_SIZE;

  @IsString()
  @IsOptional()
  after?: string;

  @IsString()
  @IsOptional()
  before?: string;
}
