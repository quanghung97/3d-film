/**
 * NOTIFICATION_SETTING type. Two rows are seeded per user at social register
 * (auth) and remapped by onboarding reminder_time (users). Stored as the
 * lowercase string value in the `notification_setting.type` column.
 */
export enum NotificationType {
  INSPIRATIONAL = 'inspirational',
  PRACTICE_REMINDER = 'practice_reminder',
  ASK_ANSWERED = 'ask-answered',
  ASK_FAILED = 'ask-failed',
  AHA_MOMENT_READY = 'aha-moment-ready',
  SYNASTRY_ANSWERED = 'synastry-answered',
  SYNASTRY_FAILED = 'synastry-failed',
}
