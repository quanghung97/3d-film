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

export function isStoreProductId(value: unknown): value is StoreProductId {
  return (
    typeof value === 'string' &&
    STORE_PRODUCT_IDS.includes(value as StoreProductId)
  );
}
