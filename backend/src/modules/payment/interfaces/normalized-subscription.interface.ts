import type { PaymentProvider } from '../enums';
import type { StorePaymentProvider } from '../enums';
import type { StoreBillingPeriod, StoreProductId } from '../constants';

export type VerifiedPurchaseEnvironment = 'production' | 'sandbox';

export type StoreSubscriptionStatus =
  | 'active'
  | 'grace_period'
  | 'billing_retry'
  | 'expired'
  | 'revoked'
  | 'superseded';

/**
 * Server-verified Store state used by the canonical lineage projection.
 * It deliberately has no receipt/JWS field: proof material never crosses the
 * adapter boundary into persistence, logs, or responses.
 */
export interface VerifiedStoreSubscription {
  provider: StorePaymentProvider;
  providerSubscriptionId: string;
  providerLineageKey: string;
  productRef: StoreProductId;
  currentProductId: StoreProductId;
  billingPeriod: StoreBillingPeriod;
  status: StoreSubscriptionStatus;
  isEntitling: boolean;
  currentPeriodStart: Date;
  currentPeriodEnd: Date;
  autoRenewing: boolean;
  pendingProductId: StoreProductId | null;
  pendingEffectiveAt: Date | null;
  latestTransactionId: string;
  /**
   * Apple: later verified transaction/renewal signed-state marker. Google V2:
   * null, because it exposes no Store-issued monotonic state-update marker.
   */
  storeSnapshotAt: Date | null;
  storeSnapshotId: string;
  storeSnapshotHash: string;
  revokedAt: Date | null;
  revocationReason: string | null;
  isTrial: boolean;
  /** Authenticated provider environment of this Store proof; absent if unknown. */
  verifiedPurchaseEnvironment?: VerifiedPurchaseEnvironment;
  /**
   * Apple's `inAppOwnershipType` on the decoded transaction ('PURCHASED' |
   * 'FAMILY_SHARED'). Google: null — Google Play has no equivalent concept.
   * Audit-only (C5): never returned from any API response.
   */
  inAppOwnershipType: string | null;
  googleTokenAliases?: Array<{
    purchaseToken: string;
    isCurrent: boolean;
  }>;
}

/**
 * Normalized subscription result from a provider adapter.
 */
export interface NormalizedSubscription {
  provider: PaymentProvider;
  providerSubscriptionId: string;
  productRef: string;
  status: 'active' | 'trialing' | 'past_due' | 'canceled' | 'expired';
  currentPeriodStart: Date;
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
