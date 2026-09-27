import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { EncryptedType } from '@common/database/encrypted.type';
import { StreamEventKind } from '../enums';

/** A replayable client-visible event for one assistant message. */
export class StreamEvent extends BaseEntity {
  assistantMessageId!: string;
  sequence!: number;
  kind!: StreamEventKind;
  /** Encrypted text for a text_delta. Null for metadata-only event kinds. */
  content?: string;
  payload!: Record<string, unknown>;
}

export const streamEventSchema = new EntitySchema<StreamEvent, BaseEntity>({
  class: StreamEvent,
  extends: baseEntitySchema,
  tableName: 'stream_events',
  indexes: [
    {
      name: 'stream_events_assistant_message_id_sequence_index',
      properties: ['assistantMessageId', 'sequence'],
    },
  ],
  uniques: [
    {
      name: 'stream_events_assistant_message_id_sequence_unique',
      properties: ['assistantMessageId', 'sequence'],
    },
  ],
  properties: {
    assistantMessageId: {
      type: 'uuid',
      fieldName: 'assistant_message_id',
    },
    sequence: { type: 'integer', fieldName: 'sequence' },
    kind: { type: 'string', fieldName: 'kind' },
    content: {
      type: EncryptedType,
      columnType: 'text',
      nullable: true,
      fieldName: 'content',
    },
    payload: { type: 'jsonb', fieldName: 'payload' },
  },
});
