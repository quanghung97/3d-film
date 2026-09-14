import { EntitySchema } from '@mikro-orm/core';
import { SubscriptionLineage } from './subscription-lineage.entity';

/**
 * WEBHOOK_EVENT — idempotency dedup log.
 *
 * Minimal entity (no base/soft-delete). UNIQUE (provider, event_id).
 */
export class WebhookEvent {
  id!: string;
  provider!: string;
  eventId!: string;
  eventType?: string;
  receivedAt: Date = new Date();
  lineageId?: SubscriptionLineage | string;
  storeEventAt?: Date;
  storeSnapshotAt?: Date;
  storeSnapshotHash?: string;
  outcome?:
    | 'applied'
    | 'ignored_stale'
    | 'ignored_no_lineage'
    | 'ignored_noop';
  processedAt?: Date;
}

export const webhookEventSchema = new EntitySchema<WebhookEvent>({
  class: WebhookEvent,
  tableName: 'webhook_events',
  checks: [
    {
      name: 'webhook_events_outcome_check',
      expression: `
        "outcome" is null
        or "outcome" in ('applied', 'ignored_stale', 'ignored_no_lineage', 'ignored_noop')
      `,
    },
  ],
  indexes: [
    {
      properties: ['lineageId', 'storeEventAt'],
      name: 'webhook_events_lineage_store_event_at_index',
    },
  ],
  uniques: [
    {
      properties: ['provider', 'eventId'],
      name: 'webhook_event_provider_event_id_unique',
    },
  ],
  properties: {
    id: { type: 'uuid', primary: true, defaultRaw: 'gen_random_uuid()' },
    provider: { type: 'string' },
    eventId: { type: 'string', fieldName: 'event_id' },
    eventType: { type: 'string', fieldName: 'event_type', nullable: true },
    receivedAt: {
      type: 'Date',
      fieldName: 'received_at',
      defaultRaw: 'now()',
      index: true,
    },
    lineageId: {
      kind: 'm:1',
      entity: () => SubscriptionLineage,
      mapToPk: true,
      joinColumn: 'lineage_id',
      nullable: true,
      deleteRule: 'no action',
      foreignKeyName: 'webhook_events_lineage_id_foreign',
    },
    storeEventAt: {
      type: 'Date',
      fieldName: 'store_event_at',
      nullable: true,
    },
    storeSnapshotAt: {
      type: 'Date',
      fieldName: 'store_snapshot_at',
      nullable: true,
    },
    storeSnapshotHash: {
      type: 'string',
      fieldName: 'store_snapshot_hash',
      columnType: 'varchar(64)',
      nullable: true,
    },
    outcome: { type: 'text', nullable: true },
    processedAt: {
      type: 'Date',
      fieldName: 'processed_at',
      nullable: true,
    },
  },
});
