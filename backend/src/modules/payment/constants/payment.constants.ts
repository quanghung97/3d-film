export const PAYMENT_CONSTANTS = {
  // Grace period is env-driven (PAYMENT_GRACE_PERIOD_DAYS → APP_CONFIG.payment.gracePeriodDays).
  VERIFY_RATE_LIMIT_PER_MIN: 10,
  ENTITLEMENT_CACHE_TTL_SECONDS: 60,
  WEBHOOK_RETENTION_DAYS: 60,
  /** Advisory lock key for cron expiry sweep */
  EXPIRY_LOCK_KEY_1: 4727,
  EXPIRY_LOCK_KEY_2: 9001,
  /** Advisory lock key for webhook cleanup cron */
  CLEANUP_LOCK_KEY_1: 4727,
  CLEANUP_LOCK_KEY_2: 9002,
  /** Cron expressions */
  EXPIRY_CRON: '0 */6 * * *',
  CLEANUP_CRON: '17 3 * * *',
} as const;
