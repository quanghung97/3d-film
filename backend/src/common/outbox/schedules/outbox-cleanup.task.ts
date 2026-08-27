import { Injectable } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { Cron } from '@nestjs/schedule';
import { EntityManager, QueryResult } from '@mikro-orm/postgresql';

import { OutboxStatus } from '../enums';

/**
 * Retention window before a terminal outbox_messages/worker_failed_jobs row is
 * safe to delete. Both tables are append-only logs with no cleanup cron
 * otherwise — left unbounded they grow forever.
 */
const RETENTION_DAYS = 30;

/**
 * Daily sweep that deletes terminal, already-processed rows from
 * `outbox_messages` (OutboxRelayTask) and `worker_failed_jobs` (SQS DLQ /
 * admin failed-jobs) past the retention window.
 *
 * outbox_messages: only SENT/FAILED rows are ever deleted — PENDING/SENDING
 * rows are still live work for OutboxRelayTask and must never be touched here.
 *
 * worker_failed_jobs: only rows with `retried_at` set are deleted — a NULL
 * `retried_at` means the row is still awaiting admin retry and must be kept.
 */
@Injectable()
export class OutboxCleanupTask {
  constructor(
    @InjectPinoLogger(OutboxCleanupTask.name)
    private readonly logger: PinoLogger,
    private readonly em: EntityManager,
  ) {}

  @Cron('5 4 * * *') // every day at 04:05 UTC
  async handleCleanup(): Promise<void> {
    // Fork a contextual EM for this tick. The two deletes target unrelated
    // tables with no shared invariant, so run them independently in parallel.
    const em = this.em.fork();
    const cutoff = new Date(Date.now() - RETENTION_DAYS * 24 * 60 * 60 * 1000);

    await Promise.all([
      this.cleanupOutboxMessages(em, cutoff),
      this.cleanupWorkerFailedJobs(em, cutoff),
    ]);
  }

  private async cleanupOutboxMessages(
    em: EntityManager,
    cutoff: Date,
  ): Promise<void> {
    const result = await em.getConnection().execute<QueryResult>(
      `DELETE FROM "outbox_messages"
        WHERE "status" IN (?, ?) AND "created_at" < ?`,
      [OutboxStatus.SENT, OutboxStatus.FAILED, cutoff],
      'run',
    );

    const deleted = result.affectedRows ?? 0;
    if (deleted > 0) {
      this.logger.info(`Cleaned up ${deleted} terminal outbox message(s)`);
    }
  }

  private async cleanupWorkerFailedJobs(
    em: EntityManager,
    cutoff: Date,
  ): Promise<void> {
    const result = await em.getConnection().execute<QueryResult>(
      `DELETE FROM "worker_failed_jobs"
        WHERE "retried_at" IS NOT NULL AND "retried_at" < ?`,
      [cutoff],
      'run',
    );

    const deleted = result.affectedRows ?? 0;
    if (deleted > 0) {
      this.logger.info(`Cleaned up ${deleted} retried failed job(s)`);
    }
  }
}
