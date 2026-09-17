import { ApiProperty } from '@nestjs/swagger';
import { IsUUID } from 'class-validator';

/** UUID route parameters for an endpoint scoped to one user message in a conversation. */
export class ConversationMessageParamsDto {
  @ApiProperty({ format: 'uuid' })
  @IsUUID()
  conversationId!: string;

  @ApiProperty({ format: 'uuid' })
  @IsUUID()
  userMessageId!: string;
}
