import { AskMessageStatus } from '../enums';

/** 202 response for both first-turn and follow-up acceptance. */
export class SendAskMessageResultDto {
  conversationId!: string;
  userMessageId!: string;
  assistantMessageId!: string;
  generationStatus!: AskMessageStatus;
  latestEventSequence!: number;
}

export class SendAskMessageResponseDto extends SendAskMessageResultDto {}
