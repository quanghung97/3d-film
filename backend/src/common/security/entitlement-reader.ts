/** DI token for the EntitlementReader port */
export const ENTITLEMENT_READER = 'ENTITLEMENT_READER';

/**
 * Entitlement tier for quota-limit lookups. It is derived only from the
 * canonical aggregate Store state.
 */
export type EntitlementTier = 'free' | 'pro';

/**
 * Port: answers "is this user premium?" / "what tier is this user on?"
 *
 * Implementation lives in `@modules/payment/services/entitlement.service.ts`.
 * Provided under this token so TierGuard/QuotaService in @common can inject it
 * without depending on the payment module directly (avoids circular dependency).
 */
export interface EntitlementReader {
  isPremium(userId: string): Promise<boolean>;
  getTier(userId: string): Promise<EntitlementTier>;
  invalidate(userId: string): Promise<void>;
}
