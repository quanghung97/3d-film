export const PAYMENT_CONSTANTS = {
  // Grace period is env-driven (PAYMENT_GRACE_PERIOD_DAYS → APP_CONFIG.payment.gracePeriodDays).
  VERIFY_RATE_LIMIT_PER_MIN: 10,
  ENTITLEMENT_CACHE_TTL_SECONDS: 60,
  WEBHOOK_RETENTION_DAYS: 60,
} as const;

/** Catalog convention: the `Plan.slug` that marks the lifetime tier. Used by
 * `EntitlementService` (tier resolution) and `PaymentController` (HIGH-26:
 * resolving the `isLifetime` signal passed to the verify/checkout adapters). */
export const LIFETIME_PLAN_SLUG = 'lifetime';
