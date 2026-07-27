/** DI token for the EntitlementReader port */
export const ENTITLEMENT_READER = 'ENTITLEMENT_READER';

/**
 * Port: answers "is this user premium?"
 *
 * Implementation lives in `@modules/payment/services/entitlement.service.ts`.
 * Provided under this token so TierGuard/QuotaService in @common can inject it
 * without depending on the payment module directly (avoids circular dependency).
 */
export interface EntitlementReader {
  isPremium(userId: string): Promise<boolean>;
  invalidate(userId: string): Promise<void>;
}
