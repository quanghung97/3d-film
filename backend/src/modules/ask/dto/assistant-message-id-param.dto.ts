import { ApiProperty } from '@nestjs/swagger';
import { IsUUID } from 'class-validator';

/** UUID route parameter for an assistant-message-owned endpoint. */
export class AssistantMessageIdParamDto {
  @ApiProperty({ format: 'uuid' })
  @IsUUID()
  assistantMessageId!: string;
}

export class AskAssistantMessageIdParamDto extends AssistantMessageIdParamDto {}
