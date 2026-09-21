import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsOptional, Matches } from 'class-validator';
import { PaginationQueryDto } from '@common/dto';

/**
 * GET /journal/entries — offset pagination plus an optional single-day filter
 * used by the calendar view (G-13). Extends the shared pagination DTO rather
 * than widening it, so `day` stays journal-local.
 */
export class ListJournalEntriesQueryDto extends PaginationQueryDto {
  @ApiPropertyOptional({
    description:
      'Restrict to one calendar day (YYYY-MM-DD, resolved in the user timezone)',
    example: '2026-10-19',
  })
  @IsOptional()
  @Matches(/^\d{4}-\d{2}-\d{2}$/, { message: 'day must be YYYY-MM-DD' })
  day?: string;
}
