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
  currentPeriodEnd: Date;
  autoRenewing: boolean;
  isTrial: boolean;
  rawReceipt?: string;
  refund?: NormalizedRefund;
}

export interface NormalizedRefund {
  reason: 'refund' | 'chargeback' | 'revoke';
  at: Date;
}
