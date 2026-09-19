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
  /**
   * Infrastructure targetability (permanent-deletion decision 7, revision 2).
   * Makes the row targetable by column instead of a JSON predicate — the
   * account-purge job deletes by this column only, no join, no time bound.
   */
  subjectUserId?: string;
  /**
   * Set by the M3 historical backfill when a payload contains a UUID-shaped
   * value that no declared extractor claimed. A `true` row blocks residue
   * certification until triaged (Task 3b).
   */
  subjectUnresolved: boolean = false;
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
  indexes: [
    { properties: ['retriedAt'] },
    // Partial — most rows are never user-attributable.
    {
      name: 'worker_failed_jobs_subject_user_id_index',
      properties: ['subjectUserId'],
      where: '"subject_user_id" is not null',
    },
  ],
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
    subjectUserId: {
      type: 'uuid',
      fieldName: 'subject_user_id',
      nullable: true,
    },
    subjectUnresolved: {
      type: 'boolean',
      fieldName: 'subject_unresolved',
      default: false,
    },
  },
});
