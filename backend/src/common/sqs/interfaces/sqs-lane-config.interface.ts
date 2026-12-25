/**
 * Priority lane — the physical SQS queue a job is routed to. Producers use
 * `normal` for push, planning and other default jobs and `low` for
 * Conversation/Synastry generation. Workers can also consume an optional
 * legacy `high` queue. The job `type` rides in the message envelope and is
 * routed by the handler registry.
 *
 * The lane carries a **queue NAME**, not a full URL. The URL is resolved at
 * runtime via SQS `GetQueueUrl` (so you never paste the
 * `http://localhost:4566/000000000000/` prefix per env var — that's lumina's
 * approach: `SQS_JOBS_HIGH_QUEUE_NAME` + the shared `SQS_ENDPOINT`).
 *
 * Replaces the legacy `SqsQueueConfig` (one physical queue per type).
 */
export type SqsLane = 'high' | 'normal' | 'low';

export interface SqsLaneConfig {
  lane: SqsLane;
  /** SQS queue NAME (e.g. `jobs-high`). URL resolved via GetQueueUrl at runtime. */
  queueName: string;
}
