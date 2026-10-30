import type { Message } from '../entities/message.entity';
import { MessageRole, MessageStatus } from '../enums';

/**
 * Public message shape; completion is derived and never inferred from text.
 * Role and status are persisted closed sets; consumers reject unknown values
 * rather than changing authorship or lifecycle semantics.
 */
export class MessageDto {
  id!: string;
  role!: MessageRole;
  content!: string;
  /** The passage a user message quotes; null otherwise. */
  quote!: string | null;
  status!: MessageStatus;
  isComplete!: boolean;
  failureCode?: string;
  replyToMessageId?: string;
  clientMessageId?: string;
  createdAt!: Date;
  latestEventSequence!: number;

  static fromEntity(message: Message): MessageDto {
    const dto = new MessageDto();
    dto.id = message.id;
    dto.role = message.role;
    dto.content = message.content;
    dto.quote = message.quote ?? null;
    dto.status = message.status;
    dto.isComplete =
      message.role === MessageRole.USER ||
      message.status === MessageStatus.COMPLETED;
    dto.failureCode = message.failureCode;
    dto.replyToMessageId = message.replyToMessageId;
    dto.clientMessageId = message.clientMessageId;
    dto.createdAt = message.createdAt;
    dto.latestEventSequence = message.latestEventSequence;
    return dto;
  }
}

export class MessageResponseDto extends MessageDto {}
