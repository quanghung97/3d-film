export const NOTIFICATION_CONSTANTS = {
  /**
   * Advisory lock key for the reminder scheduler sweep.
   *
   * Only ONE API replica should fire reminders per minute; without this, scaling
   * `backend` to N replicas makes every replica run `ReminderScheduler.tick()`
   * independently and each matching user gets N duplicate notifications.
   * The tick acquires `pg_try_advisory_xact_lock(…)` and skips when another pod
   * holds it. Distinct from the payment lock keys.
   */
  REMINDER_LOCK_KEY_1: 4727,
  REMINDER_LOCK_KEY_2: 9003,
} as const;
