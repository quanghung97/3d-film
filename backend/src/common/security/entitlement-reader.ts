/** DI token for the EntitlementReader port */
export const ENTITLEMENT_READER = 'ENTITLEMENT_READER';

/**
 * Entitlement tier for quota-limit lookups (`QuotaService.limitFor`). `free`
 * is no active subscription; `pro` is any active/trialing/in-grace paid
 * subscription whose plan is not the lifetime catalog slug; `lifetime` is a
 * paid subscription on the `Plan` row whose `slug === 'lifetime'`.
 */
export type EntitlementTier = 'free' | 'pro' | 'lifetime';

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
