import { EntitySchema } from '@mikro-orm/core';
import { SubscriptionLineage } from './subscription-lineage.entity';

export type SubscriptionTransactionEventType =
  | 'purchase'
  | 'renewal'
  | 'refund_or_revocation'
  | 'material_state_change';

export type StoreNormalizedState = {
  currentProductId: string;
  billingPeriod: 'monthly' | 'yearly';
  status:
    | 'active'
    | 'grace_period'
    | 'billing_retry'
    | 'expired'
    | 'revoked'
    | 'superseded';
  currentPeriodStart: string;
  currentPeriodEnd: string;
  autoRenewing: boolean;
  isEntitling: boolean;
  pendingProductId: string | null;
  pendingEffectiveAt: string | null;
  revokedAt: string | null;
  revocationReason: string | null;
};

/** Append-only audit record for a verified Store snapshot applied to a lineage. */
export class SubscriptionTransactionEvent {
  id!: string;
  lineageId!: SubscriptionLineage | string;
  storeSnapshotHash!: string;
  storeSnapshotAt?: Date;
  storeSnapshotId!: string;
  eventType!: SubscriptionTransactionEventType;
  latestTransactionId!: string;
  normalizedState!: StoreNormalizedState;
  /**
   * Apple's `inAppOwnershipType` ('PURCHASED' | 'FAMILY_SHARED') at the time
   * this snapshot was applied. Null for Google (no equivalent). Audit-only
   * (C5) — its own column, not part of `normalizedState`'s shape-checked jsonb.
   */
  inAppOwnershipType?: string;
  appliedAt: Date = new Date();
}

export const subscriptionTransactionEventSchema =
  new EntitySchema<SubscriptionTransactionEvent>({
    class: SubscriptionTransactionEvent,
    tableName: 'subscription_transaction_events',
    checks: [
      {
        name: 'subscription_transaction_events_type_check',
        expression: `"event_type" in ('purchase', 'renewal', 'refund_or_revocation', 'material_state_change')`,
      },
      {
        name: 'subscription_transaction_events_normalized_state_shape_check',
        expression: `
          jsonb_typeof("normalized_state") = 'object'
          and "normalized_state" ?& array[
            'currentProductId', 'billingPeriod', 'status',
            'currentPeriodStart', 'currentPeriodEnd', 'autoRenewing', 'isEntitling',
            'pendingProductId', 'pendingEffectiveAt',
            'revokedAt', 'revocationReason'
          ]
          and (
            "normalized_state" - array[
              'currentProductId', 'billingPeriod', 'status',
              'currentPeriodStart', 'currentPeriodEnd', 'autoRenewing', 'isEntitling',
              'pendingProductId', 'pendingEffectiveAt',
              'revokedAt', 'revocationReason'
            ]
          ) = '{}'::jsonb
          and jsonb_typeof("normalized_state"->'currentProductId') = 'string'
          and jsonb_typeof("normalized_state"->'billingPeriod') = 'string'
          and jsonb_typeof("normalized_state"->'status') = 'string'
          and jsonb_typeof("normalized_state"->'currentPeriodStart') = 'string'
          and jsonb_typeof("normalized_state"->'currentPeriodEnd') = 'string'
          and jsonb_typeof("normalized_state"->'autoRenewing') = 'boolean'
          and jsonb_typeof("normalized_state"->'isEntitling') = 'boolean'
          and jsonb_typeof("normalized_state"->'pendingProductId') in ('string', 'null')
          and jsonb_typeof("normalized_state"->'pendingEffectiveAt') in ('string', 'null')
          and jsonb_typeof("normalized_state"->'revokedAt') in ('string', 'null')
          and jsonb_typeof("normalized_state"->'revocationReason') in ('string', 'null')
        `,
      },
    ],
    indexes: [
      {
        properties: ['lineageId', 'storeSnapshotAt'],
        name: 'subscription_transaction_events_lineage_store_snapshot_at_index',
      },
    ],
    uniques: [
      {
        properties: ['lineageId', 'storeSnapshotHash'],
        name: 'subscription_transaction_events_lineage_snapshot_hash_unique',
      },
    ],
    properties: {
      id: { type: 'uuid', primary: true, defaultRaw: 'gen_random_uuid()' },
      lineageId: {
        kind: 'm:1',
        entity: () => SubscriptionLineage,
        mapToPk: true,
        joinColumn: 'lineage_id',
        deleteRule: 'restrict',
        foreignKeyName: 'subscription_transaction_events_lineage_id_foreign',
      },
      storeSnapshotHash: {
        type: 'string',
        fieldName: 'store_snapshot_hash',
        columnType: 'varchar(64)',
      },
      storeSnapshotAt: {
        type: 'Date',
        fieldName: 'store_snapshot_at',
        nullable: true,
      },
      storeSnapshotId: { type: 'text', fieldName: 'store_snapshot_id' },
      eventType: { type: 'text', fieldName: 'event_type' },
      latestTransactionId: {
        type: 'text',
        fieldName: 'latest_transaction_id',
      },
      normalizedState: { type: 'jsonb', fieldName: 'normalized_state' },
      inAppOwnershipType: {
        type: 'text',
        fieldName: 'in_app_ownership_type',
        nullable: true,
      },
      appliedAt: {
        type: 'Date',
        fieldName: 'applied_at',
        defaultRaw: 'now()',
      },
    },
  });
