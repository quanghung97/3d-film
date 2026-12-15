/**
 * Notification category, shared by the `notification.type` column and the
 * `notifications.<value>.{title,body}` i18n keys derived from it.
 *
 * Every value is stored as its lowercase string form.
 *
 * Adding a value requires matching copy in EVERY locale file under
 * `src/i18n/<lang>/notifications.json` — see `backend-i18n-conventions`.
 */
export enum NotificationType {
  ASK_ANSWERED = 'ask-answered',
  ASK_FAILED = 'ask-failed',
  AHA_MOMENT_READY = 'aha-moment-ready',
  FILM_READY = 'film-ready',
  SYNASTRY_ANSWERED = 'synastry-answered',
  SYNASTRY_FAILED = 'synastry-failed',
  /** N-PAY-05 — weekly Pro upsell, Free tier only. */
  PRO_UPSELL = 'pro-upsell',
  /** N-TIP-01 — weekly "bạn có biết" Vedic tip. */
  VEDIC_TIP = 'vedic-tip',
  /** Retired Transit News digest; retained for stored notification history. */
  CAREER_UPDATE = 'career-update',
  DASHA_UPCOMING = 'dasha-upcoming',
  UPCOMING_EVENT = 'upcoming-event',
  DAILY_CALENDAR = 'daily-calendar',
}
