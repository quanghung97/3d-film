import { EntitySchema } from '@mikro-orm/core';

export class WorkerFailedJob {
  id!: string;
  type!: string;
  queueUrl!: string;
  /** SQS MessageId — dedup key so multiple worker pods don't record duplicates. */
  messageId!: string;
  payload!: Record<string, unknown>;
  error!: string;
  failedAt!: Date;
  retriedAt?: Date;
}

export const workerFailedJobSchema = new EntitySchema<WorkerFailedJob>({
  class: WorkerFailedJob,
  tableName: 'worker_failed_jobs',
  // Cluster-wide dedup: the same terminal-failed message received on two pods must
  // record exactly one row. SQS MessageId is unique per queue, so (queueUrl,
  // messageId) is the natural key.
  uniques: [
    {
      properties: ['queueUrl', 'messageId'],
      name: 'worker_failed_jobs_queue_msg_unique',
    },
  ],
  // OutboxCleanupTask deletes `where retried_at is not null and retried_at < cutoff`
  // — index it so the daily sweep stays an index scan as the table grows.
  indexes: [{ properties: ['retriedAt'] }],
  properties: {
    id: {
      type: 'uuid',
      primary: true,
      defaultRaw: 'gen_random_uuid()',
    },
    type: { type: 'string' },
    queueUrl: { type: 'text' },
    messageId: { type: 'string' },
    payload: { type: 'jsonb' },
    error: { type: 'text' },
    failedAt: { type: 'Date', defaultRaw: 'now()' },
    retriedAt: { type: 'Date', nullable: true },
  },
});
