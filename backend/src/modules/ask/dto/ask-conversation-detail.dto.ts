import type { AskConversation } from '../entities/ask-conversation.entity';
import { CursorMeta, PaginatedResponseDto } from '@common/dto';
import { AskConversationSettingsDto } from './ask-conversation-settings.dto';
import { AskMessageDto } from './ask-message.dto';

/** Conversation metadata and one cursor-paginated page of messages. */
export class AskConversationDetailDto {
  id!: string;
  title!: string;
  settings!: AskConversationSettingsDto;
  messages!: PaginatedResponseDto<AskMessageDto>;
  lastMessageAt!: Date;
  lastReadAt?: Date;
  createdAt!: Date;

  static fromEntity(
    conversation: AskConversation,
    messages: AskMessageDto[],
    meta: CursorMeta,
  ): AskConversationDetailDto {
    const dto = new AskConversationDetailDto();
    dto.id = conversation.id;
    dto.title = conversation.title;
    dto.settings = {
      mode: conversation.mode,
      personaId: conversation.personaId,
      language: conversation.language,
      currentLatitude: conversation.currentLatitude,
      currentLongitude: conversation.currentLongitude,
    };
    dto.messages = new PaginatedResponseDto(messages, meta);
    dto.lastMessageAt = conversation.lastMessageAt;
    dto.lastReadAt = conversation.lastReadAt;
    dto.createdAt = conversation.createdAt;
    return dto;
  }
}

export class AskConversationDto extends AskConversationDetailDto {}
export class AskConversationResponseDto extends AskConversationDetailDto {}
