import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { EncryptedType } from '@common/database/encrypted.type';
import {
  ConversationMode,
  ConversationPersonaId,
  ConversationLanguage,
} from '../enums';
import type { ConversationTransit } from '../interfaces';

/**
 * A durable conversation. The mode, persona, language, and current
 * location are immutable first-turn context; preference values are copied from
 * the authenticated user when the conversation is created.
 */
export class Conversation extends BaseEntity {
  userId!: string;
  engineSessionId?: string;
  mode!: ConversationMode;
  personaId!: ConversationPersonaId;
  language!: ConversationLanguage;
  currentLatitude!: number | null;
  currentLongitude!: number | null;
  title!: string;
  lastMessageAt!: Date;
  lastReadAt?: Date;
  nextOrdinal: number = 1;
  initialClientMessageId!: string;
  /** Home transit the conversation was asked from; editorial, not encrypted. */
  transitContext?: ConversationTransit;
}

export const conversationSchema = new EntitySchema<Conversation, BaseEntity>({
  class: Conversation,
  extends: baseEntitySchema,
  tableName: 'conversations',
  indexes: [
    {
      name: 'conversations_user_id_last_message_at_id_index',
      properties: ['userId', 'lastMessageAt', 'id'],
      columns: [
        { name: 'userId' },
        { name: 'lastMessageAt', sort: 'DESC' },
        { name: 'id', sort: 'DESC' },
      ],
    },
  ],
  uniques: [
    {
      name: 'conversations_user_id_initial_client_message_id_unique',
      properties: ['userId', 'initialClientMessageId'],
    },
  ],
  properties: {
    userId: { type: 'uuid', fieldName: 'user_id' },
    engineSessionId: {
      type: 'text',
      fieldName: 'engine_session_id',
      nullable: true,
    },
    mode: { type: 'string', fieldName: 'mode' },
    personaId: { type: 'string', fieldName: 'persona_id' },
    language: { type: 'string', fieldName: 'language' },
    currentLatitude: {
      type: 'float',
      fieldName: 'current_latitude',
      nullable: true,
    },
    currentLongitude: {
      type: 'float',
      fieldName: 'current_longitude',
      nullable: true,
    },
    title: {
      type: EncryptedType,
      columnType: 'text',
      fieldName: 'title',
    },
    lastMessageAt: {
      type: 'Date',
      fieldName: 'last_message_at',
    },
    lastReadAt: {
      type: 'Date',
      fieldName: 'last_read_at',
      nullable: true,
    },
    nextOrdinal: {
      type: 'integer',
      fieldName: 'next_ordinal',
      default: 1,
    },
    initialClientMessageId: {
      type: 'uuid',
      fieldName: 'initial_client_message_id',
    },
    transitContext: {
      type: 'jsonb',
      fieldName: 'transit_context',
      nullable: true,
    },
  },
});
