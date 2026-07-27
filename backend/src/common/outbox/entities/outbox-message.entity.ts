import { EntitySchema } from '@mikro-orm/core';
import { OutboxStatus } from '../enums';

/**
 * Transactional-outbox row.
 *
 * Written in the SAME transaction as the business write (e.g. a Notification),
 * so "the row exists" and "an event is owed" commit atomically — a crash can't
 * separate them. A relay (OutboxRelay) later publishes each PENDING row to its
 * SQS queue via JobDispatcher and marks it SENT.
 *
 * Standalone (does not extend BaseEntity) — it needs no soft-delete/audit
 * columns, mirroring WorkerFailedJob.
 */
export class OutboxMessage {
  id!: string;
  /** @SqsJob wire `type` — passed straight to JobDispatcher.dispatch(type, payload). */
  type!: string;
  payload!: Record<string, unknown>;
  status!: OutboxStatus;
  /** Relay publish attempts; at RELAY_MAX_ATTEMPTS the row is parked as FAILED. */
  attempts!: number;
  /** Last publish error, truncated. Null until the relay first fails. */
  lastError?: string;
  createdAt!: Date;
  sentAt?: Date;
}

export const outboxMessageSchema = new EntitySchema<OutboxMessage>({
  class: OutboxMessage,
  tableName: 'outbox_messages',
  // The relay polls `where status = 'PENDING' order by created_at` — index both
  // so the sweep stays an index scan as the SENT history grows.
  indexes: [{ properties: ['status', 'createdAt'] }],
  properties: {
    id: { type: 'uuid', primary: true, defaultRaw: 'gen_random_uuid()' },
    type: { type: 'string' },
    payload: { type: 'jsonb' },
    status: { type: 'string', default: OutboxStatus.PENDING },
    attempts: { type: 'integer', default: 0 },
    lastError: { type: 'text', fieldName: 'last_error', nullable: true },
    createdAt: {
      type: 'Date',
      fieldName: 'created_at',
      defaultRaw: 'now()',
      onCreate: () => new Date(),
    },
    sentAt: { type: 'Date', fieldName: 'sent_at', nullable: true },
  },
});
