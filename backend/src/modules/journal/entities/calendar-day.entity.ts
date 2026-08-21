import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';

/**
 * CALENDAR_DAY — one row per user per day (docs/specs/planning/
 * vedic-partner-architecture/2026-08-21-database.md). Aggregates lightweight
 * markers (`has_journal`/`has_event`/`has_alert`) used by the journal/calendar
 * axis so the client can render day markers without scanning every entry/event.
 * Unique on (user_id, day) — one row per user per day.
 */
export class CalendarDay extends BaseEntity {
  userId!: string;
  /** Date-only (UTC midnight), e.g. 2026-08-21. */
  day!: Date;
  hasJournal: boolean = false;
  hasEvent: boolean = false;
  /** Unused in Wave 1 (F09 Alerts is Phase 2) — kept for ERD parity. */
  hasAlert: boolean = false;
}

export const calendarDaySchema = new EntitySchema<CalendarDay, BaseEntity>({
  class: CalendarDay,
  extends: baseEntitySchema,
  tableName: 'calendar_days',
  uniques: [
    {
      name: 'calendar_days_user_id_day_unique',
      properties: ['userId', 'day'],
    },
  ],
  properties: {
    userId: { type: 'uuid', fieldName: 'user_id' },
    day: { type: 'date', fieldName: 'day' },
    hasJournal: { type: 'boolean', fieldName: 'has_journal', default: false },
    hasEvent: { type: 'boolean', fieldName: 'has_event', default: false },
    hasAlert: { type: 'boolean', fieldName: 'has_alert', default: false },
  },
});
