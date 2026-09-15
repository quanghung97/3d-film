import { ApiProperty } from '@nestjs/swagger';
import { IsUUID } from 'class-validator';

/** UUID route parameter for a conversation-owned endpoint. */
export class ConversationIdParamDto {
  @ApiProperty({ format: 'uuid' })
  @IsUUID()
  id!: string;
}

export class AskConversationIdParamDto extends ConversationIdParamDto {}
