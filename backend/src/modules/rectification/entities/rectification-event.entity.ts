import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { RectificationEventAuthor } from '../enums';

/**
 * RECTIFICATION_EVENT — one Q&A history row for a rectification session
 * (docs/specs/planning/vedic-partner-architecture/2026-08-21-database.md).
 * Written on each follow-up turn (`REQ-RECT-01(Workflow)`), and on the
 * Priest's completed reply within the same turn (`author=assistant`) — rows
 * written before this column existed default to `user`.
 */
export class RectificationEvent extends BaseEntity {
  sessionId!: string;
  eventText!: string;
  eventDate!: string; // YYYY-MM-DD
  author: RectificationEventAuthor = RectificationEventAuthor.USER;
}

export const rectificationEventSchema = new EntitySchema<
  RectificationEvent,
  BaseEntity
>({
  class: RectificationEvent,
  extends: baseEntitySchema,
  tableName: 'rectification_events',
  indexes: [
    {
      properties: ['sessionId'],
      name: 'rectification_events_session_id_index',
    },
  ],
  properties: {
    sessionId: { type: 'uuid', fieldName: 'session_id' },
    eventText: { type: 'text', fieldName: 'event_text' },
    eventDate: { type: 'date', fieldName: 'event_date' },
    author: {
      type: 'string',
      fieldName: 'author',
      default: RectificationEventAuthor.USER,
    },
  },
});
