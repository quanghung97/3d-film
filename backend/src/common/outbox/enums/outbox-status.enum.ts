/**
 * Lifecycle of a transactional-outbox row.
 *
 * PENDING → written in the same transaction as the business row (the "event owed").
 * SENDING → claimed by a relay tick (single-flight lock held only for the claim)
 *           and about to be dispatched to SQS OUTSIDE any transaction/lock. A
 *           row should only be transiently in this state; it always resolves to
 *           SENT/PENDING/FAILED by the end of the same tick.
 * SENT    → the relay has published it to its SQS queue via JobDispatcher.
 * FAILED  → the relay gave up after RELAY_MAX_ATTEMPTS publish attempts (poison
 *           row, e.g. a `type` with no configured queue). Parked so it can't
 *           retry forever or block head-of-line publishing; inspect/replay manually.
 */
export enum OutboxStatus {
  PENDING = 'PENDING',
  SENDING = 'SENDING',
  SENT = 'SENT',
  FAILED = 'FAILED',
}
