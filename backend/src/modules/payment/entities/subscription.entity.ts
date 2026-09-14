import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import type { PaymentProvider } from '../enums';
import type { SubscriptionStatus } from '../enums';
import { SubscriptionLineage } from './subscription-lineage.entity';

export type StoreBillingPeriod = 'monthly' | 'yearly';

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
  lineageId?: SubscriptionLineage | string;
  currentProductId?: string;
  billingPeriod?: StoreBillingPeriod;
  pendingProductId?: string;
  pendingEffectiveAt?: Date;
  latestTransactionId?: string;
  storeSnapshotAt?: Date;
  storeSnapshotId?: string;
  storeSnapshotHash?: string;
  lastStoreReconciledAt?: Date;
  isEntitling?: boolean;
  revokedAt?: Date;
  revocationReason?: string;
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
    {
      properties: ['status', 'storeSnapshotAt'],
      name: 'subscriptions_status_store_snapshot_at_index',
    },
    {
      properties: ['pendingEffectiveAt'],
      name: 'subscriptions_pending_effective_at_index',
    },
    {
      properties: ['lastStoreReconciledAt', 'id'],
      name: 'subscriptions_reconciliation_due_index',
    },
  ],
  uniques: [
    {
      properties: ['provider', 'providerSubscriptionId'],
      name: 'subscription_provider_id_unique',
    },
    {
      name: 'subscriptions_lineage_id_unique',
      // lineageId spans lineage_id + provider for the composite FK; this keeps
      // the one-projection-per-lineage constraint on lineage_id alone.
      expression:
        'alter table "subscriptions" add constraint "subscriptions_lineage_id_unique" unique ("lineage_id")',
    },
  ],
  checks: [
    {
      name: 'subscriptions_store_product_period_check',
      expression: `
        "lineage_id" is null
        or (
          "current_product_id" is not null
          and "billing_period" is not null
          and (
            ("current_product_id" = 'com.geniport.lifelight.monthly' and "billing_period" = 'monthly')
            or ("current_product_id" = 'com.geniport.lifelight.annual' and "billing_period" = 'yearly')
          )
        )
      `,
    },
    {
      name: 'subscriptions_pending_product_effective_at_check',
      expression: `
        "lineage_id" is null
        or ("pending_product_id" is null and "pending_effective_at" is null)
        or (
          "pending_product_id" is not null
          and "pending_effective_at" is not null
          and (
            "pending_product_id" = 'com.geniport.lifelight.monthly'
            or "pending_product_id" = 'com.geniport.lifelight.annual'
          )
        )
      `,
    },
    {
      name: 'subscriptions_canonical_period_end_check',
      expression: `"lineage_id" is null or "current_period_end" is not null`,
    },
    {
      name: 'subscriptions_store_snapshot_check',
      expression: `
        "lineage_id" is null
        or (
          "latest_transaction_id" is not null
          and "store_snapshot_id" is not null
          and "store_snapshot_hash" is not null
          and (
            ("provider" = 'apple' and "store_snapshot_at" is not null)
            or ("provider" = 'google' and "store_snapshot_at" is null)
          )
        )
      `,
    },
    {
      name: 'subscriptions_canonical_status_check',
      expression: `"lineage_id" is null or "status"::text = 'active'::text or "status"::text = 'grace_period'::text or "status"::text = 'billing_retry'::text or "status"::text = 'expired'::text or "status"::text = 'revoked'::text or "status"::text = 'superseded'::text`,
    },
    {
      name: 'subscriptions_canonical_entitling_check',
      expression: `"lineage_id" is null or "is_entitling" is not null`,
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
    lineageId: {
      kind: 'm:1',
      entity: () => SubscriptionLineage,
      mapToPk: true,
      joinColumns: ['lineage_id', 'provider'],
      referencedColumnNames: ['id', 'provider'],
      nullable: true,
      deleteRule: 'no action',
      foreignKeyName: 'subscriptions_lineage_id_provider_foreign',
    },
    currentProductId: {
      type: 'text',
      fieldName: 'current_product_id',
      nullable: true,
    },
    billingPeriod: {
      type: 'text',
      fieldName: 'billing_period',
      nullable: true,
    },
    pendingProductId: {
      type: 'text',
      fieldName: 'pending_product_id',
      nullable: true,
    },
    pendingEffectiveAt: {
      type: 'Date',
      fieldName: 'pending_effective_at',
      nullable: true,
    },
    latestTransactionId: {
      type: 'text',
      fieldName: 'latest_transaction_id',
      nullable: true,
    },
    storeSnapshotAt: {
      type: 'Date',
      fieldName: 'store_snapshot_at',
      nullable: true,
    },
    storeSnapshotId: {
      type: 'text',
      fieldName: 'store_snapshot_id',
      nullable: true,
    },
    storeSnapshotHash: {
      type: 'string',
      fieldName: 'store_snapshot_hash',
      columnType: 'varchar(64)',
      nullable: true,
    },
    lastStoreReconciledAt: {
      type: 'Date',
      fieldName: 'last_store_reconciled_at',
      nullable: true,
    },
    isEntitling: {
      type: 'boolean',
      fieldName: 'is_entitling',
      nullable: true,
    },
    revokedAt: {
      type: 'Date',
      fieldName: 'revoked_at',
      nullable: true,
    },
    revocationReason: {
      type: 'text',
      fieldName: 'revocation_reason',
      nullable: true,
    },
  },
});
