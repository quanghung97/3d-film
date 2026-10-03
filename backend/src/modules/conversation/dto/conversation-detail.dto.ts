import type { Conversation } from '../entities/conversation.entity';
import type { ConversationTransit } from '../interfaces';
import { CursorMeta, PaginatedResponseDto } from '@common/dto';
import { ConversationSettingsDto } from './conversation-settings.dto';
import { MessageDto } from './message.dto';

/** Conversation metadata and one cursor-paginated page of messages. */
export class ConversationDetailDto {
  id!: string;
  title!: string;
  settings!: ConversationSettingsDto;
  /** Null when the conversation was not asked from a transit. */
  transit!: ConversationTransit | null;
  messages!: PaginatedResponseDto<MessageDto>;
  lastMessageAt!: Date;
  lastReadAt?: Date;
  createdAt!: Date;

  static fromEntity(
    conversation: Conversation,
    messages: MessageDto[],
    meta: CursorMeta,
  ): ConversationDetailDto {
    const dto = new ConversationDetailDto();
    dto.id = conversation.id;
    dto.title = conversation.title;
    dto.settings = {
      mode: conversation.mode,
      personaId: conversation.personaId,
      language: conversation.language,
      currentLatitude: conversation.currentLatitude,
      currentLongitude: conversation.currentLongitude,
    };
    dto.transit = conversation.transitContext ?? null;
    dto.messages = new PaginatedResponseDto(messages, meta);
    dto.lastMessageAt = conversation.lastMessageAt;
    dto.lastReadAt = conversation.lastReadAt;
    dto.createdAt = conversation.createdAt;
    return dto;
  }
}

export class ConversationDto extends ConversationDetailDto {}
export class ConversationResponseDto extends ConversationDetailDto {}
