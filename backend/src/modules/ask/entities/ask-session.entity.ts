import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';

/**
 * ASK_SESSION — one per user per local calendar day (docs/specs/planning/
 * vedic-partner-architecture/2026-08-21-database.md). `sessionDate` is the
 * user's local day (YYYY-MM-DD, stored as a `date` column like rectification's
 * `freeSwapUntil`). A unique (user_id, session_date) means at most one session
 * per user per day; `POST /ask/turns` appends a turn to today's session or
 * creates it. No DB-level FK — uuid columns + index only (FK convention).
 */
export class AskSession extends BaseEntity {
  userId!: string;
  sessionDate!: string; // YYYY-MM-DD — the user's local day
}

export const askSessionSchema = new EntitySchema<AskSession, BaseEntity>({
  class: AskSession,
  extends: baseEntitySchema,
  tableName: 'ask_sessions',
  uniques: [
    {
      properties: ['userId', 'sessionDate'],
      name: 'ask_sessions_user_id_session_date_unique',
    },
  ],
  properties: {
    userId: { type: 'uuid', fieldName: 'user_id' },
    sessionDate: { type: 'date', fieldName: 'session_date' },
  },
});
