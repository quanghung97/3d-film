import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';

/**
 * PLAN — subscription plan catalog.
 *
 * `product_refs` maps provider → product IDs: { apple: ['monthly_001'], google: [...], stripe: [...] }.
 */
export class Plan extends BaseEntity {
  name!: string;
  slug!: string;
  priceMonthly: number = 0;
  priceYearly: number = 0;
  features: Record<string, unknown> = {};
  sortOrder: number = 0;
  productRefs?: Record<string, string[]>;
}

export const planSchema = new EntitySchema<Plan, BaseEntity>({
  class: Plan,
  extends: baseEntitySchema,
  tableName: 'plans',
  uniques: [{ properties: ['slug'] }],
  properties: {
    name: { type: 'string' },
    slug: { type: 'string' },
    priceMonthly: { type: 'number', fieldName: 'price_monthly', default: 0 },
    priceYearly: { type: 'number', fieldName: 'price_yearly', default: 0 },
    features: { type: 'jsonb', default: '{}' },
    sortOrder: { type: 'number', fieldName: 'sort_order', default: 0 },
    productRefs: { type: 'jsonb', fieldName: 'product_refs', nullable: true },
  },
});
