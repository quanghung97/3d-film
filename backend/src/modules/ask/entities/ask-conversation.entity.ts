import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { AskMode, AskPersonaId, AskLanguage } from '../enums';

/**
 * A durable Ask conversation. The mode, persona, language, and current
 * location are immutable first-turn context; preference values are copied from
 * the authenticated user when the conversation is created.
 */
export class AskConversation extends BaseEntity {
  userId!: string;
  engineSessionId?: string;
  mode!: AskMode;
  personaId!: AskPersonaId;
  language!: AskLanguage;
  currentLatitude!: number;
  currentLongitude!: number;
  title!: string;
  lastMessageAt!: Date;
  lastReadAt?: Date;
  nextOrdinal: number = 1;
  initialClientMessageId!: string;
}

export const askConversationSchema = new EntitySchema<
  AskConversation,
  BaseEntity
>({
  class: AskConversation,
  extends: baseEntitySchema,
  tableName: 'ask_conversations',
  indexes: [
    {
      name: 'ask_conversations_user_id_last_message_at_id_index',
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
      name: 'ask_conversations_user_id_initial_client_message_id_unique',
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
    },
    currentLongitude: {
      type: 'float',
      fieldName: 'current_longitude',
    },
    title: { type: 'text', fieldName: 'title' },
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
  },
});
