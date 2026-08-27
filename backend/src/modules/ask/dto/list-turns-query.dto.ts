import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsEnum, IsOptional } from 'class-validator';
import { PaginationQueryDto } from '@common/dto';
import { AskTurnStatus } from '../enums';

/**
 * Query for `GET /ask/turns` — pagination plus an optional status filter
 * (SRS: `GET /ask/turns?status=pending`). Extends `PaginationQueryDto`
 * additively; existing callers that send no `status` are unaffected.
 */
export class ListTurnsQueryDto extends PaginationQueryDto {
  @ApiPropertyOptional({
    enum: AskTurnStatus,
    description: 'filter turns by status',
  })
  @IsEnum(AskTurnStatus)
  @IsOptional()
  status?: AskTurnStatus;
}
