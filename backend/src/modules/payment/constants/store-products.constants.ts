export const STORE_PRODUCT_IDS = [
  'com.geniport.lifelight.monthly',
  'com.geniport.lifelight.annual',
] as const;

export type StoreProductId = (typeof STORE_PRODUCT_IDS)[number];

export type StoreBillingPeriod = 'monthly' | 'yearly';

export const STORE_PRODUCT_BILLING_PERIOD: Record<
  StoreProductId,
  StoreBillingPeriod
> = {
  'com.geniport.lifelight.monthly': 'monthly',
  'com.geniport.lifelight.annual': 'yearly',
};

/** One Google Play subscription with two separately purchasable base plans. */
export const GOOGLE_SUBSCRIPTION_PRODUCT_ID =
  'com.geniport.lifelight.pro.subscription';

/** Resolve a verified Play base plan to the existing canonical plan identity. */
export const GOOGLE_BASE_PLAN_PRODUCT_IDS: Record<string, StoreProductId> = {
  'lifelight-pro-monthly': STORE_PRODUCT_IDS[0],
  'lifelight-pro-annual': STORE_PRODUCT_IDS[1],
};

export function isStoreProductId(value: unknown): value is StoreProductId {
  return (
    typeof value === 'string' &&
    STORE_PRODUCT_IDS.includes(value as StoreProductId)
  );
}
