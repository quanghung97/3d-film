/**
 * Priority lane — the physical SQS queue a job is routed to. Three lanes are
 * shared by every job type: `high`, `normal`, `low`. The producer picks the
 * lane (QoS only); the job `type` rides in the message envelope and is routed
 * by the handler registry. This is the Laravel/lumina-style lane model
 * (`services/job_queue.py` `PRIORITIES`), where draining high before low gives
 * strict priority without a server-side priority concept.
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
