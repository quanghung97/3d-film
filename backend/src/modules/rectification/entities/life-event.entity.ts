import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { LifeEventSource } from '../enums';

/**
 * LIFE_EVENT — a life event surfaced for the user's memory window
 * (docs/specs/planning/vedic-partner-architecture/2026-08-21-database.md).
 * Written by rectification (`source=rectification`, `aiMemoryEligible=true`)
 * on each follow-up turn alongside its `RectificationEvent` row
 * (`REQ-RECT-01(Workflow)`); read later by `ask`'s memory window (not built
 * in this task).
 *
 * SCOPE BOUNDARY: `calendarDayId` stays nullable/unconstrained — `calendar_days`
 * doesn't exist until the `journal` task (out of scope here); no code in this
 * module populates it.
 */
export class LifeEvent extends BaseEntity {
  userId!: string;
  calendarDayId?: string;
  source!: LifeEventSource;
  description!: string;
  eventDate!: string; // YYYY-MM-DD
  aiMemoryEligible: boolean = false;
}

export const lifeEventSchema = new EntitySchema<LifeEvent, BaseEntity>({
  class: LifeEvent,
  extends: baseEntitySchema,
  tableName: 'life_events',
  indexes: [
    { properties: ['userId'], name: 'life_events_user_id_index' },
    {
      properties: ['userId', 'eventDate'],
      name: 'life_events_user_id_event_date_index',
    },
  ],
  properties: {
    userId: { type: 'uuid', fieldName: 'user_id' },
    calendarDayId: {
      type: 'uuid',
      fieldName: 'calendar_day_id',
      nullable: true,
    },
    source: { type: 'string' },
    description: { type: 'text' },
    eventDate: { type: 'date', fieldName: 'event_date' },
    aiMemoryEligible: {
      type: 'boolean',
      fieldName: 'ai_memory_eligible',
      default: false,
    },
  },
});
