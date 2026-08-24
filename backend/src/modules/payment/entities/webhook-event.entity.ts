import { EntitySchema } from '@mikro-orm/core';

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
}

export const webhookEventSchema = new EntitySchema<WebhookEvent>({
  class: WebhookEvent,
  tableName: 'webhook_events',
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
  },
});
