import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { AskStreamEventKind } from '../enums';

/** A replayable client-visible event for one assistant message. */
export class AskStreamEvent extends BaseEntity {
  assistantMessageId!: string;
  sequence!: number;
  kind!: AskStreamEventKind;
  payload!: Record<string, unknown>;
}

export const askStreamEventSchema = new EntitySchema<
  AskStreamEvent,
  BaseEntity
>({
  class: AskStreamEvent,
  extends: baseEntitySchema,
  tableName: 'ask_stream_events',
  indexes: [
    {
      name: 'ask_stream_events_assistant_message_id_sequence_index',
      properties: ['assistantMessageId', 'sequence'],
    },
  ],
  uniques: [
    {
      name: 'ask_stream_events_assistant_message_id_sequence_unique',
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
