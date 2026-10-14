import { EntitySchema } from '@mikro-orm/core';
import { NotificationType } from '@common/enums';

/**
 * REMINDER_SEND — idempotency log for the per-user engagement notification sweep.
 *
 * The Scheduler `EngagementPushTask` may run concurrently on more than one replica
 * (rolling deploy, scale-out, clock skew) and retries after a crash. The
 * advisory lock it takes (`pg_advisory_xact_lock`) serialises two *live* replicas,
 * but cannot cover a replica that crashed mid-send and released the lock, then
 * another replica (or a later retry of the same replica) sweeping the same
 * (user, type, local-day). This table closes that gap: a row is inserted for
 * every dispatch attempt *before* the push goes out, with a UNIQUE constraint on
 * (user_id, notification_type, scheduled_local_date). A conflicting insert means
 * the reminder already went out for that user/type/local-day, so dispatch is
 * skipped instead of duplicated.
 *
 * `scheduled_local_date` is the user's local calendar date (YYYY-MM-DD) for the
 * instant the sweep fired, so each user receives at most one reminder of a given
 * type per local day — matching the "golden hour" fixed-HH:mm scheduling model.
 */
export class ReminderSend {
  id!: string;
  userId!: string;
  notificationType!: NotificationType;
  scheduledLocalDate!: string; // YYYY-MM-DD in the user's timezone
  createdAt: Date = new Date();
}

export const reminderSendSchema = new EntitySchema<ReminderSend>({
  class: ReminderSend,
  tableName: 'reminder_sends',
  uniques: [
    {
      name: 'reminder_sends_user_type_date_unique',
      properties: ['userId', 'notificationType', 'scheduledLocalDate'],
    },
  ],
  properties: {
    id: { type: 'uuid', primary: true, defaultRaw: 'gen_random_uuid()' },
    userId: { type: 'uuid', fieldName: 'user_id' },
    notificationType: {
      type: 'string',
      fieldName: 'notification_type',
      columnType: 'text',
    },
    scheduledLocalDate: {
      type: 'string',
      fieldName: 'scheduled_local_date',
      columnType: 'date',
    },
    createdAt: {
      type: 'Date',
      fieldName: 'created_at',
      onCreate: () => new Date(),
      defaultRaw: 'now()',
    },
  },
});
