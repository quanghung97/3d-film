import { Type } from 'class-transformer';
import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsInt, IsOptional, Max, Min } from 'class-validator';

/** Replay cursor for GET /ask/messages/:assistantMessageId/events. */
export class AskStreamEventsQueryDto {
  @ApiPropertyOptional({
    minimum: 0,
    description: 'last applied event sequence',
  })
  @Type(() => Number)
  @IsInt()
  @Min(0)
  @Max(Number.MAX_SAFE_INTEGER)
  @IsOptional()
  after?: number;
}

export class AskStreamQueryDto extends AskStreamEventsQueryDto {}
