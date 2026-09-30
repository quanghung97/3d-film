import { Injectable, Inject } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { ConfigService } from '@nestjs/config';
import { Cron } from '@nestjs/schedule';
import {
  SQSClient,
  ReceiveMessageCommand,
  DeleteMessageCommand,
} from '@aws-sdk/client-sqs';
import { SQS_CLIENT } from '@common/sqs/constants';
import { SqsFailedJobService } from '@common/sqs/services/sqs-failed-job.service';
import { JobDispatcher } from '@common/sqs/services/job-dispatcher.service';
import { SqsQueueUrlResolver } from '@common/sqs/services/sqs-queue-url-resolver.service';

const MAX_DLQ_REDELIVERIES = 3;

/**
 * Periodically polls the shared dead-letter queue (`jobs-dlq`) and automatically
 * retries any message found by re-dispatching it to the `normal` lane.
 *
 * A DLQ message reached the terminal attempt on its original lane without being
 * successfully processed. The regular {@link SqsWorkerService} already recorded the
 * failure in `worker_failed_jobs` at that point. This task:
 *
 * 1. Records the message in `worker_failed_jobs` using the ORIGINAL lane's
 *    queue URL — read back from the `sourceQueueUrl` message attribute that
 *    {@link JobDispatcher} stamps on send (LOW-45; SQS attributes survive the
 *    redrive to the DLQ, but there is no built-in way to otherwise recover
 *    which lane a shared-DLQ message came from). This keeps the recorded
 *    `(queueUrl, messageId)` identical to the one SqsWorkerService already
 *    recorded, so ON CONFLICT DO NOTHING actually dedupes as intended. Falls
 *    back to the DLQ's own URL only if the attribute is missing (e.g. a
 *    message sent before this attribute existed).
 * 2. Re-dispatches the job to the `normal` lane via {@link JobDispatcher}.
 * 3. Deletes the message from the DLQ.
 *
 * If the retry fails again, the job goes through the normal retry cycle (3
 * attempts) and lands back in the DLQ — picked up on the next poll.
 *
 * Requires `SQS_JOBS_DLQ_QUEUE_NAME` in env; silently skips when unset.
 */
@Injectable()
export class SqsDlqWorkerTask {
  /** Cache the resolved DLQ URL so we don't call GetQueueUrl every 30s. */
  private dlqUrl: string | null | undefined;

  constructor(
    @InjectPinoLogger(SqsDlqWorkerTask.name)
    private readonly logger: PinoLogger,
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
    const queueName = this.configService.get<string>('SQS_JOBS_DLQ_QUEUE_NAME');
    if (!queueName) {
      return;
    }

    let dlqUrl: string;
    try {
      dlqUrl = await this.resolveDlqUrl(queueName);
    } catch (err) {
      this.logger.warn(
        `Failed to resolve DLQ URL for queue "${queueName}": ${String(err)}`,
      );
      return;
    }

    const result = await this.sqs.send(
      new ReceiveMessageCommand({
        QueueUrl: dlqUrl,
        MaxNumberOfMessages: 10,
        WaitTimeSeconds: 1,
        // LOW-45: needed to read back the source lane's URL (see class doc).
        MessageAttributeNames: ['sourceQueueUrl'],
      }),
    );

    const messages = result.Messages ?? [];
    if (messages.length === 0) return;

    let retried = 0;
    let failed = 0;

    for (const msg of messages) {
      try {
        let body: {
          type?: string;
          payload?: Record<string, unknown>;
          dlqAttempt?: number;
        };
        try {
          body = JSON.parse(msg.Body ?? '{}');
        } catch {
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

        // LOW-45: prefer the original lane's URL (stamped by JobDispatcher on
        // send) so this recording lands on the SAME idempotency key as the
        // one SqsWorkerService already wrote — falls back to the DLQ's own
        // URL only if the attribute is absent.
        const sourceQueueUrl =
          msg.MessageAttributes?.sourceQueueUrl?.StringValue ?? dlqUrl;

        await this.failedJobService.record(
          type,
          sourceQueueUrl,
          msg.MessageId ?? '',
          payload ?? {},
          'DLQ auto-retry',
        );

        const dlqAttempt = body.dlqAttempt ?? 0;
        if (dlqAttempt >= MAX_DLQ_REDELIVERIES) {
          this.logger.warn(
            `DLQ message ${msg.MessageId} (type=${type}) reached ${MAX_DLQ_REDELIVERIES} redeliveries; leaving in DLQ`,
          );
          continue;
        }

        await this.jobDispatcher.dispatch(type, payload ?? {}, {
          lane: 'normal',
          dlqAttempt: dlqAttempt + 1,
        });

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
      this.logger.info(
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
