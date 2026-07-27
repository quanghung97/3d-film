/**
 * Lifecycle of a transactional-outbox row.
 *
 * PENDING → written in the same transaction as the business row (the "event owed").
 * SENT    → the relay has published it to its SQS queue via JobDispatcher.
 * FAILED  → the relay gave up after RELAY_MAX_ATTEMPTS publish attempts (poison
 *           row, e.g. a `type` with no configured queue). Parked so it can't
 *           retry forever or block head-of-line publishing; inspect/replay manually.
 */
export enum OutboxStatus {
  PENDING = 'PENDING',
  SENT = 'SENT',
  FAILED = 'FAILED',
}
