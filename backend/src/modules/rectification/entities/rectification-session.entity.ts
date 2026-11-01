import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { RectificationStatus } from '../enums';
import type { TimeWindow, ProposedTime } from '../interfaces';

/**
 * RECTIFICATION_SESSION — one birth-time rectification Q&A conversation
 * (docs/specs/planning/vedic-partner-architecture/2026-08-21-database.md,
 * docs/biz-flow/07-state-machines.md §3). `engineSessionId` caches the SDK's
 * own gRPC session id (from the `session_started` event) so a follow-up turn
 * can resume the same engine conversation — distinct from `id`, which is the
 * only session identifier the client ever sees.
 */
export class RectificationSession extends BaseEntity {
  userId!: string;
  status: RectificationStatus = RectificationStatus.COLLECTING;
  isFirst!: boolean;
  /** Re-rectification quota units reserved; cleared on system failure refund. */
  reRectQuotaUsed: number = 0;
  /** Exact reservation bucket, retained across month/entitlement changes. */
  quotaKey?: string;
  /** The user-provided range the engine's search must stay within (Case A:
   *  `knownTime ± 2h`; Case B: `estimatedWindow` verbatim). Set once at
   *  session creation. */
  timeRangeLimit!: TimeWindow;
  /** The engine's own narrowed (`<= 4h`) window, always `⊂ timeRangeLimit`;
   *  populated from the terminal `kind: 'result'` event's `narrowedWindow`. */
  searchWindow?: TimeWindow;
  questionCount: number = 0;
  proposedTimes: ProposedTime[] = [];
  selectedTimeId?: string;
  firstAppliedAt?: Date;
  freeSwapUntil?: string; // YYYY-MM-DD — end of the 2-day free-swap window, in the user's device timezone
  engineSessionId?: string;
}

export const rectificationSessionSchema = new EntitySchema<
  RectificationSession,
  BaseEntity
>({
  class: RectificationSession,
  extends: baseEntitySchema,
  tableName: 'rectification_sessions',
  indexes: [
    { properties: ['userId'], name: 'rectification_sessions_user_id_index' },
  ],
  properties: {
    userId: { type: 'uuid', fieldName: 'user_id' },
    status: { type: 'string', default: RectificationStatus.COLLECTING },
    isFirst: { type: 'boolean', fieldName: 'is_first' },
    reRectQuotaUsed: {
      type: 'integer',
      fieldName: 're_rect_quota_used',
      default: 0,
    },
    quotaKey: { type: 'text', fieldName: 'quota_key', nullable: true },
    timeRangeLimit: { type: 'jsonb', fieldName: 'time_range_limit' },
    searchWindow: {
      type: 'jsonb',
      fieldName: 'search_window',
      nullable: true,
    },
    questionCount: {
      type: 'integer',
      fieldName: 'question_count',
      default: 0,
    },
    proposedTimes: {
      type: 'jsonb',
      fieldName: 'proposed_times',
      default: '[]',
    },
    selectedTimeId: {
      type: 'uuid',
      fieldName: 'selected_time_id',
      nullable: true,
    },
    firstAppliedAt: {
      type: 'Date',
      fieldName: 'first_applied_at',
      nullable: true,
    },
    freeSwapUntil: {
      type: 'date',
      fieldName: 'free_swap_until',
      nullable: true,
    },
    engineSessionId: {
      type: 'text',
      fieldName: 'engine_session_id',
      nullable: true,
    },
  },
});
