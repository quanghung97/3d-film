import { MessageStatus } from '../enums';

/** 202 response for both first-turn and follow-up acceptance. */
export class SendMessageResultDto {
  conversationId!: string;
  userMessageId!: string;
  assistantMessageId!: string;
  generationStatus!: MessageStatus;
  latestEventSequence!: number;
}

export class SendMessageResponseDto extends SendMessageResultDto {}
