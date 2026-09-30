import type { PaymentProvider } from '../enums';
import type {
  NormalizedSubscription,
  NormalizedWebhookEvent,
  VerifiedStoreSubscription,
} from '../interfaces';

/**
 * Input to verifyPurchase (Apple/Google IAP style).
 */
export interface VerifyPurchaseInput {
  receiptData: string;
  productRef: string;
  orderId?: string;
}

export interface VerifyStorePurchaseInput {
  receiptData: string;
  productRef?: string;
  orderId?: string;
}

/**
 * Input to createCheckout (Stripe style).
 */
export interface CreateCheckoutInput {
  productRef: string;
  userId?: string;
  successUrl?: string;
  cancelUrl?: string;
  metadata?: Record<string, string>;
}

/**
 * Result from createCheckout.
 */
export interface CheckoutSession {
  url?: string;
  clientSecret?: string;
  sessionId?: string;
}

/**
 * Raw webhook payload.
 */
export interface RawWebhook {
  body: string | Buffer;
  signature?: string;
  headers: Record<string, string | string[] | undefined>;
}

/**
 * Provider-agnostic payment gateway adapter.
 *
 * Three capabilities, optional per provider:
 * - Apple/Google IAP: verifyPurchase + parseWebhook (NO createCheckout)
 * - Stripe: createCheckout + parseWebhook (NO verifyPurchase)
 */
export interface PaymentGatewayAdapter {
  readonly provider: PaymentProvider;

  /**
   * IAP-style: verify a client-provided receipt/token and return normalized data.
   * Stripe adapter does NOT implement this — returns void.
   */
  verifyPurchase?(input: VerifyPurchaseInput): Promise<NormalizedSubscription>;

  /**
   * Canonical Apple/Google verification for authenticated Store claims. The
   * result is a complete direct-Store snapshot and never contains client proof
   * material.
   */
  verifyStorePurchase?(
    input: VerifyStorePurchaseInput,
  ): Promise<VerifiedStoreSubscription>;

  /**
   * Fetch the current Store state after an authenticated provider signal. A
   * `null` result is a valid non-terminal Store state that must not be applied.
   */
  refetchStoreSubscription?(
    providerReference: string,
  ): Promise<VerifiedStoreSubscription | null>;

  /**
   * Stripe-style: create a checkout session. Apple/Google do NOT implement this.
   */
  createCheckout?(input: CreateCheckoutInput): Promise<CheckoutSession>;

  /**
   * Parse and verify a webhook payload. ALL three providers implement this.
   */
  parseWebhook(raw: RawWebhook): Promise<NormalizedWebhookEvent>;
}

/** DI token for multi-provider adapter injection */
export const PAYMENT_GATEWAY_ADAPTER = 'PAYMENT_GATEWAY_ADAPTER';
