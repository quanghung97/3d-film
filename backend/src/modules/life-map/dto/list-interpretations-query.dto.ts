import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsEnum, IsOptional } from 'class-validator';
import { PaginationQueryDto } from '@common/dto';
import { InterpretationDomain } from '../enums';

/**
 * Query for `GET /interpretations/history` — pagination plus an optional
 * domain filter. Extends `PaginationQueryDto` additively; existing callers
 * that send no `domain` are unaffected (unchanged cross-domain history view).
 *
 * #20/perf: when a caller DOES filter by `domain`, the query becomes
 * `WHERE user_id = ? AND domain = ? ORDER BY scope_date DESC` — an exact
 * match for the leading columns of the existing
 * `interpretations_user_id_domain_scope_date_index` `(userId, domain,
 * scopeDate)`, unlike the unfiltered cross-domain case.
 */
export class ListInterpretationsQueryDto extends PaginationQueryDto {
  @ApiPropertyOptional({
    enum: InterpretationDomain,
    description: 'filter history to a single domain',
  })
  @IsEnum(InterpretationDomain)
  @IsOptional()
  domain?: InterpretationDomain;
}
