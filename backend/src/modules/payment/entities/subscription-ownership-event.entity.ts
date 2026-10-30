import { EntitySchema } from '@mikro-orm/core';
import { SubscriptionLineage } from './subscription-lineage.entity';

export type SubscriptionOwnershipEventType =
  | 'initial_claim'
  | 'ownership_transfer'
  | 'manual_release';

/** Immutable canonical audit of a Store lineage ownership change. */
export class SubscriptionOwnershipEvent {
  id!: string;
  lineageId!: SubscriptionLineage | string;
  fromUserId?: string;
  /** Null for a `manual_release` — the lineage is detached, not re-owned. */
  toUserId?: string;
  eventType!: SubscriptionOwnershipEventType;
  storeSnapshotId!: string;
  storeSnapshotHash!: string;
  occurredAt: Date = new Date();
}

export const subscriptionOwnershipEventSchema =
  new EntitySchema<SubscriptionOwnershipEvent>({
    class: SubscriptionOwnershipEvent,
    tableName: 'subscription_ownership_events',
    checks: [
      {
        name: 'subscription_ownership_events_type_users_check',
        expression: `"event_type" = 'initial_claim' and "from_user_id" is null or "event_type" = 'ownership_transfer' and "from_user_id" is not null and "from_user_id" <> "to_user_id" or "event_type" = 'manual_release' and "from_user_id" is not null and "to_user_id" is null`,
      },
    ],
    indexes: [
      {
        properties: ['lineageId', 'occurredAt'],
        name: 'subscription_ownership_events_lineage_occurred_at_index',
      },
      {
        properties: ['toUserId'],
        name: 'subscription_ownership_events_to_user_id_index',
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
        foreignKeyName: 'subscription_ownership_events_lineage_id_foreign',
      },
      fromUserId: {
        type: 'uuid',
        fieldName: 'from_user_id',
        nullable: true,
      },
      toUserId: {
        type: 'uuid',
        fieldName: 'to_user_id',
        nullable: true,
      },
      eventType: { type: 'text', fieldName: 'event_type' },
      storeSnapshotId: { type: 'text', fieldName: 'store_snapshot_id' },
      storeSnapshotHash: {
        type: 'string',
        fieldName: 'store_snapshot_hash',
        columnType: 'varchar(64)',
      },
      occurredAt: {
        type: 'Date',
        fieldName: 'occurred_at',
        defaultRaw: 'now()',
      },
    },
  });
