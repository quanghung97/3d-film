import type { Conversation } from '../entities/conversation.entity';
import { MessageStatus } from '../enums';

/** Compact row returned by the conversation list. */
export class ConversationSummaryDto {
  id!: string;
  title!: string;
  latestMessagePreview!: string;
  latestGenerationStatus!: MessageStatus;
  hasUnreadReply!: boolean;
  lastMessageAt!: Date;
  createdAt!: Date;

  static fromEntity(
    conversation: Conversation,
    values: {
      latestMessagePreview: string;
      latestGenerationStatus: MessageStatus;
      hasUnreadReply: boolean;
    },
  ): ConversationSummaryDto {
    const dto = new ConversationSummaryDto();
    dto.id = conversation.id;
    dto.title = conversation.title;
    dto.latestMessagePreview = values.latestMessagePreview;
    dto.latestGenerationStatus = values.latestGenerationStatus;
    dto.hasUnreadReply = values.hasUnreadReply;
    dto.lastMessageAt = conversation.lastMessageAt;
    dto.createdAt = conversation.createdAt;
    return dto;
  }
}
