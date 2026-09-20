import type { PaymentProvider } from '../enums';
import type { VerifiedStoreSubscription } from './normalized-subscription.interface';

/**
 * Normalized webhook event from a provider adapter.
 *
 * All provider-specific event types are mapped to this common enum.
 */
export type NormalizedEventType =
  | 'renewed'
  | 'canceled'
  | 'refunded'
  | 'grace_period'
  | 'expired'
  | 'price_changed'
  | 'purchased'
  | 'trial_started'
  | 'reconciliation'
  // No-op sentinel (BEH-2/BEH-6): a provider test/ping or an unrecognized
  // notification. The subscription state machine treats it as a NO-OP — it must
  // never extend or grant premium and must not throw PAY-009.
  | 'unknown';

export interface NormalizedWebhookEvent {
  provider: PaymentProvider;
  eventId: string;
  eventType: NormalizedEventType;
  providerSubscriptionId: string;
  /** ISO date string or Date */
  occurredAt: Date;
  /** Refund detail (only present for refunded events) */
  refund?: { reason: string; at: Date };
  /** Price change detail */
  newPrice?: string;
  /** Owning user id, when recoverable from the provider event */
  userId?: string;
  /** Product (price) ref the subscription is for, when recoverable */
  productRef?: string;
  /**
   * Subscription period, when the provider supplies it (Stripe subscription
   * events). Used to seed currentPeriodStart/End on first creation instead of
   * always falling back to 30 days.
   */
  currentPeriodStart?: Date;
  currentPeriodEnd?: Date;
  /**
   * When the subscription actually ended, when the provider supplies it
   * (Stripe `customer.subscription.deleted` carries `ended_at`). Lets the
   * `canceled` handler distinguish an IMMEDIATE cancellation (entitlement ends
   * now) from a graceful `cancel_at_period_end` (premium kept until period end).
   */
  endedAt?: Date;
  /**
   * Canonical Store snapshot built directly from the provider's own webhook
   * payload (e.g. Apple's signed transaction + renewal info), when the adapter
   * has enough data to build one without calling back to the provider's API.
   * Preferred by `PaymentWebhookController` over `refetchStoreSubscription`.
   */
  verifiedSnapshot?: VerifiedStoreSubscription;
}
