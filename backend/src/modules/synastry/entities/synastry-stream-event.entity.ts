import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { EncryptedType } from '@common/database/encrypted.type';
import { SynastryStreamEventKind } from '../enums';

/**
 * One replayable frame of a SYNASTRY_TURN's narrative, written by the
 * `synastry-reply` job as core-vedic streams it and replayed over SSE by
 * `GET /synastry/:id/events`.
 *
 * Mirrors `stream_events` (Conversation) so the reader can tail by `sequence`
 * and a client can resume with `?after=`/`Last-Event-ID` after a disconnect.
 * No DB-level FK — `turn_id` is a uuid column with an index only, matching the
 * rest of the module.
 *
 * `content` carries a `text_delta`'s chunk and is **encrypted at rest**
 * (PRIN-006) exactly like `SynastryTurn.resultText`: these rows together
 * reconstruct the full paid narrative, so storing them as plaintext would
 * defeat the encryption on the turn itself. Non-text frames (`done`, `error`)
 * leave it null and carry their identifier-only fields in `payload`, which is
 * plain JSONB because it never holds reading content.
 */
export class SynastryStreamEvent extends BaseEntity {
  turnId!: string;
  sequence!: number;
  kind!: SynastryStreamEventKind;
  /** A `text_delta`'s chunk, encrypted at rest. Null for every other kind. */
  content?: string;
  /** Identifier-only metadata for non-text frames. Never reading content. */
  payload?: Record<string, unknown>;
}

export const synastryStreamEventSchema = new EntitySchema<
  SynastryStreamEvent,
  BaseEntity
>({
  class: SynastryStreamEvent,
  extends: baseEntitySchema,
  tableName: 'synastry_stream_events',
  indexes: [
    {
      name: 'synastry_stream_events_turn_id_sequence_index',
      properties: ['turnId', 'sequence'],
    },
  ],
  uniques: [
    {
      name: 'synastry_stream_events_turn_id_sequence_unique',
      properties: ['turnId', 'sequence'],
    },
  ],
  properties: {
    turnId: { type: 'uuid', fieldName: 'turn_id' },
    sequence: { type: 'integer', fieldName: 'sequence' },
    kind: { type: 'string', fieldName: 'kind' },
    content: {
      type: EncryptedType,
      columnType: 'text',
      nullable: true,
      fieldName: 'content',
    },
    payload: { type: 'jsonb', nullable: true, fieldName: 'payload' },
  },
});
