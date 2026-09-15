import type { AskConversation } from '../entities/ask-conversation.entity';
import { AskMessageStatus } from '../enums';

/** Compact row returned by the conversation list. */
export class AskConversationSummaryDto {
  id!: string;
  title!: string;
  latestMessagePreview!: string;
  latestGenerationStatus!: AskMessageStatus;
  hasUnreadReply!: boolean;
  lastMessageAt!: Date;
  createdAt!: Date;

  static fromEntity(
    conversation: AskConversation,
    values: {
      latestMessagePreview: string;
      latestGenerationStatus: AskMessageStatus;
      hasUnreadReply: boolean;
    },
  ): AskConversationSummaryDto {
    const dto = new AskConversationSummaryDto();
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

export class ConversationSummaryDto extends AskConversationSummaryDto {}
