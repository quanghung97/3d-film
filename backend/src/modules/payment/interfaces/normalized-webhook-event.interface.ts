import type { PaymentProvider } from '../enums';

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
  | 'trial_started';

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
}
