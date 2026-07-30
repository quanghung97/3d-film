/**
 * Consolidated constants for all scheduled (@Cron) tasks.
 *
 * Lock keys share KEY_1 = 4727 as a namespace and differentiate on KEY_2.
 * Each cron must have a distinct KEY_2 so two tasks can never conflict.
 */
export const SCHEDULE_CONSTANTS = {
  /** Cron expressions */
  REMINDER_CRON: '* * * * *',
  EXPIRY_CRON: '0 */6 * * *',
  CLEANUP_CRON: '17 3 * * *',
  DLQ_POLL_CRON: '*/30 * * * * *',

  /** Advisory lock key for reminder sweep (was in notification.constants.ts) */
  REMINDER_LOCK_KEY_1: 4727,
  REMINDER_LOCK_KEY_2: 9003,

  /** Advisory lock key for subscription expiry sweep (was in payment.constants.ts) */
  EXPIRY_LOCK_KEY_1: 4727,
  EXPIRY_LOCK_KEY_2: 9001,

  /** Advisory lock key for webhook cleanup (was defined in payment.constants.ts but never wired) */
  CLEANUP_LOCK_KEY_1: 4727,
  CLEANUP_LOCK_KEY_2: 9002,
} as const;
