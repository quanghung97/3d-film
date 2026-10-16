import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsOptional, IsUUID } from 'class-validator';

/** POST /conversations/:conversationId/read optional body. */
export class MarkConversationReadDto {
  @ApiPropertyOptional({
    format: 'uuid',
    description:
      'Completed assistant message the user has seen. Omit to mark the whole conversation read (legacy).',
  })
  @IsOptional()
  @IsUUID()
  assistantMessageId?: string;
}
