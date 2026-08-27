import type { PaymentProvider } from '../enums';

/**
 * Normalized subscription result from a provider adapter.
 */
export interface NormalizedSubscription {
  provider: PaymentProvider;
  providerSubscriptionId: string;
  productRef: string;
  status: 'active' | 'trialing' | 'past_due' | 'canceled' | 'expired';
  currentPeriodStart: Date;
  // HIGH-26: null = never expires — a Lifetime one-time purchase (Apple
  // Non-Consumable / Google in-app product / Stripe one-time payment).
  currentPeriodEnd: Date | null;
  autoRenewing: boolean;
  isTrial: boolean;
  rawReceipt?: string;
  refund?: NormalizedRefund;
}

export interface NormalizedRefund {
  reason: 'refund' | 'chargeback' | 'revoke';
  at: Date;
}
