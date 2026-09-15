import type { AskMessage } from '../entities/ask-message.entity';
import { AskMessageRole, AskMessageStatus } from '../enums';

/** Public message shape; completion is derived and never inferred from text. */
export class AskMessageDto {
  id!: string;
  role!: AskMessageRole;
  content!: string;
  status!: AskMessageStatus;
  isComplete!: boolean;
  failureCode?: string;
  replyToMessageId?: string;
  clientMessageId?: string;
  createdAt!: Date;
  latestEventSequence!: number;

  static fromEntity(message: AskMessage): AskMessageDto {
    const dto = new AskMessageDto();
    dto.id = message.id;
    dto.role = message.role;
    dto.content = message.content;
    dto.status = message.status;
    dto.isComplete =
      message.role === AskMessageRole.USER ||
      message.status === AskMessageStatus.COMPLETED;
    dto.failureCode = message.failureCode;
    dto.replyToMessageId = message.replyToMessageId;
    dto.clientMessageId = message.clientMessageId;
    dto.createdAt = message.createdAt;
    dto.latestEventSequence = message.latestEventSequence;
    return dto;
  }
}

export class AskMessageResponseDto extends AskMessageDto {}
