import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { StreamEventKind } from '../enums';

/** A replayable client-visible event for one assistant message. */
export class StreamEvent extends BaseEntity {
  assistantMessageId!: string;
  sequence!: number;
  kind!: StreamEventKind;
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
    payload: { type: 'jsonb', fieldName: 'payload' },
  },
});
