import { Injectable, Inject, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Cron } from '@nestjs/schedule';
import {
  SQSClient,
  ReceiveMessageCommand,
  DeleteMessageCommand,
} from '@aws-sdk/client-sqs';
import { SQS_CLIENT } from '@common/sqs/constants';
import { SqsFailedJobService } from './sqs-failed-job.service';
import { JobDispatcher } from './job-dispatcher.service';
import { SqsQueueUrlResolver } from './sqs-queue-url-resolver.service';

/**
 * Periodically polls the shared dead-letter queue (`jobs-dlq`) and automatically
 * retries any message found by re-dispatching it to the `normal` lane.
 *
 * A DLQ message reached the terminal attempt on its original lane without being
 * successfully processed. The regular {@link SqsWorkerService} already recorded the
 * failure in `worker_failed_jobs` at that point. This service:
 *
 * 1. Records the message in `worker_failed_jobs` with the DLQ URL as context
 *    (idempotent via ON CONFLICT DO NOTHING — if the original lane already
 *    recorded it, the DLQ row is skipped silently).
 * 2. Re-dispatches the job to the `normal` lane via {@link JobDispatcher}.
 * 3. Deletes the message from the DLQ.
 *
 * If the retry fails again, the job goes through the normal retry cycle (3
 * attempts) and lands back in the DLQ — picked up on the next poll.
 *
 * Requires `SQS_JOBS_DLQ_QUEUE_NAME` in env; silently skips when unset.
 *
 * Enabled by `@nestjs/schedule`'s `@Cron` — `ScheduleModule.forRoot()` must be
 * imported by the owning module.
 */
@Injectable()
export class SqsDlqWorkerService {
  private readonly logger = new Logger(SqsDlqWorkerService.name);
  /** Cache the resolved DLQ URL so we don't call GetQueueUrl every 30s. */
  private dlqUrl: string | null | undefined;

  constructor(
    @Inject(SQS_CLIENT) private readonly sqs: SQSClient,
    private readonly urlResolver: SqsQueueUrlResolver,
    private readonly failedJobService: SqsFailedJobService,
    private readonly jobDispatcher: JobDispatcher,
    private readonly configService: ConfigService,
  ) {}

  /**
   * Poll the DLQ every 30 seconds and auto-retry any messages found.
   */
  @Cron('*/30 * * * * *')
  async pollDlq(): Promise<void> {
    // Lazily resolve the DLQ URL. Cache is maintained across ticks so a missing
    // or temporarily-unavailable queue only logs once per resolution attempt.
    const queueName = this.configService.get<string>('SQS_JOBS_DLQ_QUEUE_NAME');
    if (!queueName) {
      // DLQ not configured — skip silently. The env var is optional.
      return;
    }

    let dlqUrl: string;
    try {
      dlqUrl = await this.resolveDlqUrl(queueName);
    } catch {
      // Resolution failed (queue doesn't exist yet?) — try again next tick.
      return;
    }

    const result = await this.sqs.send(
      new ReceiveMessageCommand({
        QueueUrl: dlqUrl,
        MaxNumberOfMessages: 10,
        WaitTimeSeconds: 1,
      }),
    );

    const messages = result.Messages ?? [];
    if (messages.length === 0) return;

    let retried = 0;
    let failed = 0;

    for (const msg of messages) {
      try {
        let body: { type?: string; payload?: Record<string, unknown> };
        try {
          body = JSON.parse(msg.Body ?? '{}');
        } catch {
          // Poison pill: unparseable body — delete so it can't loop forever.
          await this.deleteFromDlq(dlqUrl, msg.ReceiptHandle!);
          this.logger.warn(`Deleted unparseable DLQ message ${msg.MessageId}`);
          continue;
        }

        const { type, payload } = body;
        if (!type) {
          await this.deleteFromDlq(dlqUrl, msg.ReceiptHandle!);
          this.logger.warn(
            `Deleted DLQ message ${msg.MessageId} with no type field`,
          );
          continue;
        }

        // Record in worker_failed_jobs so the admin panel shows DLQ entries
        // alongside terminal failures from the regular worker. Idempotent:
        // ON CONFLICT DO NOTHING on (queueUrl, messageId) — if a prior tick
        // or another pod already inserted this row, this is a no-op.
        await this.failedJobService.record(
          type,
          dlqUrl,
          msg.MessageId ?? '',
          payload ?? {},
          'DLQ auto-retry',
        );

        // Re-dispatch to the normal lane. The job goes through its full
        // retry cycle and lands back in the DLQ if it fails again.
        await this.jobDispatcher.dispatch(type, payload ?? {}, {
          lane: 'normal',
        });

        // Remove from DLQ only after a successful dispatch. If dispatch
        // fails we leave the message in place for the next poll tick.
        await this.deleteFromDlq(dlqUrl, msg.ReceiptHandle!);

        retried++;
      } catch (err) {
        failed++;
        this.logger.error(
          `Failed to auto-retry DLQ message ${msg.MessageId}: ${String(err)}`,
        );
      }
    }

    if (retried > 0 || failed > 0) {
      this.logger.log(
        `DLQ worker: retried ${retried}/${messages.length} message(s) (${failed} failed)`,
      );
    }
  }

  /** Resolve and cache the DLQ queue URL. Resets cache on failure. */
  private async resolveDlqUrl(queueName: string): Promise<string> {
    if (this.dlqUrl) return this.dlqUrl;
    this.dlqUrl = await this.urlResolver.resolve(queueName);
    return this.dlqUrl;
  }

  /** Delete a message from the DLQ with best-effort error handling. */
  private async deleteFromDlq(
    dlqUrl: string,
    receiptHandle: string,
  ): Promise<void> {
    try {
      await this.sqs.send(
        new DeleteMessageCommand({
          QueueUrl: dlqUrl,
          ReceiptHandle: receiptHandle,
        }),
      );
    } catch (err) {
      this.logger.warn(
        `Delete from DLQ failed (message retries on next poll): ${String(err)}`,
      );
    }
  }
}
