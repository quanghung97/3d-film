export enum SubscriptionStatus {
  ACTIVE = 'active',
  TRIALING = 'trialing',
  PAST_DUE = 'past_due',
  CANCELED = 'canceled',
  EXPIRED = 'expired',
  GRACE_PERIOD = 'grace_period',
  BILLING_RETRY = 'billing_retry',
  REVOKED = 'revoked',
  SUPERSEDED = 'superseded',
}
