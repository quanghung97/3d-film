/**
 * Unified store environment for ALL payment providers (Apple, Google, Stripe),
 * driven by the single PAYMENT_ENVIRONMENT env var. Each adapter maps this one
 * value to its own provider environment. Lives in @common because
 * config.validation.ts (which may only depend on @common) validates it.
 */
export enum PaymentEnvironment {
  SANDBOX = 'sandbox',
  PRODUCTION = 'production',
}
