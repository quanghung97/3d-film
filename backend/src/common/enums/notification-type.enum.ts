/**
 * Notification category, shared by the `notification.type` column and the
 * `notifications.<value>.{title,body}` i18n keys derived from it.
 *
 * The first two values also seed NOTIFICATION_SETTING rows per user at social
 * register (auth), remapped by onboarding reminder_time (users). Every value is
 * stored as its lowercase string form.
 *
 * Adding a value requires matching copy in EVERY locale file under
 * `src/i18n/<lang>/notifications.json` — see `backend-i18n-conventions`.
 */
export enum NotificationType {
  INSPIRATIONAL = 'inspirational',
  PRACTICE_REMINDER = 'practice_reminder',
  ASK_ANSWERED = 'ask-answered',
  ASK_FAILED = 'ask-failed',
  AHA_MOMENT_READY = 'aha-moment-ready',
  SYNASTRY_ANSWERED = 'synastry-answered',
  SYNASTRY_FAILED = 'synastry-failed',
  /** N-PAY-05 — weekly Pro upsell, Free tier only. */
  PRO_UPSELL = 'pro-upsell',
  /** N-TIP-01 — weekly "bạn có biết" Vedic tip. */
  VEDIC_TIP = 'vedic-tip',
  /** N-CAREER-01 — weekly career/finance transit digest. */
  CAREER_UPDATE = 'career-update',
  DASHA_UPCOMING = 'dasha-upcoming',
  UPCOMING_EVENT = 'upcoming-event',
}
