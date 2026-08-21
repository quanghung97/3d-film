import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';

/**
 * RECTIFICATION_EVENT — one Q&A history row for a rectification session
 * (docs/specs/planning/vedic-partner-architecture/2026-08-21-database.md).
 * Written on each follow-up turn (`REQ-RECT-01(Workflow)`).
 */
export class RectificationEvent extends BaseEntity {
  sessionId!: string;
  eventText!: string;
  eventDate!: string; // YYYY-MM-DD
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
  },
});
