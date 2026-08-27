import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import type { PaymentProvider } from '../enums';
import type { SubscriptionStatus } from '../enums';

/**
 * SUBSCRIPTION — single source of truth for premium entitlement.
 *
 * UNIQUE (provider, provider_subscription_id) partial WHERE provider_subscription_id NOT NULL.
 * INDEX (user_id, status) for active-subscription lookup.
 */
export class Subscription extends BaseEntity {
  userId!: string;
  planId!: string;
  provider!: PaymentProvider;
  providerSubscriptionId!: string;
  status!: SubscriptionStatus;
  currentPeriodStart!: Date;
  // HIGH-26: null means "never expires" (e.g. a Lifetime one-time purchase) —
  // there is no valid Date that represents that semantics.
  currentPeriodEnd!: Date | null;
  trialStart?: Date;
  trialEnd?: Date;
  productRef?: string;
  autoRenewing: boolean = true;
  rawReceipt?: string;
  previousReceipt?: string;
  refundReason?: string;
  refundedAt?: Date;
  offerIdentifier?: string;
}

export const subscriptionSchema = new EntitySchema<Subscription, BaseEntity>({
  class: Subscription,
  extends: baseEntitySchema,
  tableName: 'subscriptions',
  indexes: [
    { properties: ['userId', 'status'] },
    {
      properties: ['status', 'currentPeriodEnd'],
      name: 'subscriptions_status_current_period_end_index',
    },
    {
      properties: ['status', 'updatedAt'],
      name: 'subscriptions_status_updated_at_index',
    },
  ],
  uniques: [
    {
      properties: ['provider', 'providerSubscriptionId'],
      name: 'subscription_provider_id_unique',
    },
  ],
  properties: {
    userId: { type: 'string', fieldName: 'user_id' },
    planId: { type: 'string', fieldName: 'plan_id' },
    provider: { type: 'string' },
    providerSubscriptionId: {
      type: 'string',
      fieldName: 'provider_subscription_id',
    },
    status: { type: 'string' },
    currentPeriodStart: {
      type: 'Date',
      fieldName: 'current_period_start',
    },
    currentPeriodEnd: {
      type: 'Date',
      fieldName: 'current_period_end',
      nullable: true,
    },
    trialStart: { type: 'Date', fieldName: 'trial_start', nullable: true },
    trialEnd: { type: 'Date', fieldName: 'trial_end', nullable: true },
    productRef: { type: 'string', fieldName: 'product_ref', nullable: true },
    autoRenewing: {
      type: 'boolean',
      fieldName: 'auto_renewing',
      default: true,
    },
    rawReceipt: { type: 'text', fieldName: 'raw_receipt', nullable: true },
    previousReceipt: {
      type: 'text',
      fieldName: 'previous_receipt',
      nullable: true,
    },
    refundReason: {
      type: 'string',
      fieldName: 'refund_reason',
      nullable: true,
    },
    refundedAt: { type: 'Date', fieldName: 'refunded_at', nullable: true },
    offerIdentifier: {
      type: 'string',
      fieldName: 'offer_identifier',
      nullable: true,
    },
  },
});
