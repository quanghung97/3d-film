import { createHash } from 'node:crypto';
import { Injectable, Inject } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { SQSClient, SendMessageCommand } from '@aws-sdk/client-sqs';
import { SQS_CLIENT, SQS_LANE_CONFIGS } from '@common/sqs/constants';
import { getSqsJobMetadata } from '@common/sqs/decorators';
import { buildLockKey } from '@common/sqs/helpers';
import type { SqsLane, SqsLaneConfig } from '@common/sqs/interfaces';
import { SqsJobRegistry } from './sqs-job-registry.service';
import { SqsQueueUrlResolver } from './sqs-queue-url-resolver.service';

const SQS_DELAY_MAX = 900; // SQS hard limit in seconds

/**
 * Dispatches jobs to SQS **priority lanes** (Laravel/lumina-style).
 *
 * A job is `{ type, payload }` on the wire. The producer picks the **lane**
 * (QoS only — `high`/`normal`/`low`); the job `type` is routed by the worker's
 * handler registry. Every job type shares the same lane queues. This replaces
 * the legacy per-type queue routing.
 *
 * The FIFO branch is reached when the resolved lane URL ends in `.fifo` (a lane
 * may be a FIFO queue); then `@SqsJob.fifoGroupBy` supplies the MessageGroupId.
 *
 * The registry is populated at boot by SqsBootstrap in BOTH the API process
 * (AppModule → GlobalConfigModule → SqsModule.forRoot) and the worker process
 * (WorkerModule), so metadata lookup is available wherever a job is dispatched.
 *
 * Usage:
 *   await jobDispatcher.dispatch('notification', { notificationId });
 *   await jobDispatcher.dispatch('notification', { notificationId }, { lane: 'high' });
 *   await jobDispatcher.dispatch('notification', { notificationId }, { delaySeconds: 30 });
 *
 * Admin retry (worker_failed_jobs) re-dispatches by the stored `type` the same way.
 */
@Injectable()
export class JobDispatcher {
  private readonly laneToName: Map<SqsLane, string>;

  constructor(
    @InjectPinoLogger(JobDispatcher.name) private readonly logger: PinoLogger,
    @Inject(SQS_CLIENT) private readonly sqs: SQSClient,
    @Inject(SQS_LANE_CONFIGS) lanes: SqsLaneConfig[],
    private readonly registry: SqsJobRegistry,
    private readonly urlResolver: SqsQueueUrlResolver,
  ) {
    this.laneToName = new Map(lanes.map((l) => [l.lane, l.queueName]));
  }

  /**
   * Dispatch a job to its lane's SQS queue.
   *
   * @param type    The @SqsJob `type` (also the wire routing key).
   * @param payload IDs + primitives only — never an entity or a live EM/tx.
   * @param opts.lane         Priority lane; default `normal`. Unknown lane falls
   *                          back to `normal` (QoS degrade, never throws/drops).
   * @param opts.delaySeconds SQS delivery delay, clamped to [0, 900].
   */
  async dispatch(
    type: string,
    payload: Record<string, unknown>,
    opts?: { delaySeconds?: number; lane?: SqsLane; dlqAttempt?: number },
  ): Promise<void> {
    // Resolve the lane NAME. An unknown/omitted lane falls back to `normal` so a
    // typo degrades QoS instead of dropping the job (mirrors lumina's
    // config.job_queue_name fallback). `normal` must be configured.
    const requestedLane = opts?.lane ?? 'normal';
    const lane: SqsLane = this.laneToName.has(requestedLane)
      ? requestedLane
      : 'normal';
    const queueName = this.laneToName.get(lane);
    if (!queueName) {
      throw new Error(
        `No SQS queue name for lane "${lane}". SQS_JOBS_NORMAL_QUEUE_NAME must be set.`,
      );
    }
    // Resolve the URL by NAME via GetQueueUrl (cached) — never pasted in env.
    const queueUrl = await this.urlResolver.resolve(queueName);

    // FIFO grouping only matters when the lane is a .fifo queue; metadata is
    // looked up solely for fifoGroupBy in that case.
    const handler = this.registry.get(type);
    const meta = handler ? getSqsJobMetadata(handler.constructor) : undefined;

    const messageBody = JSON.stringify({
      type,
      payload,
      ...(opts?.dlqAttempt !== undefined ? { dlqAttempt: opts.dlqAttempt } : {}),
    });
    const isFifo = queueName.endsWith('.fifo');

    // FIFO queues reject per-message DelaySeconds (delay is queue-level only).
    // Drop it with a warning rather than letting SQS 400 the send.
    let delaySeconds = this.clampDelay(opts?.delaySeconds);
    if (isFifo && opts?.delaySeconds !== undefined) {
      this.logger.warn(
        `Ignoring delaySeconds=${opts.delaySeconds} for FIFO lane ${lane} (${queueUrl}) — ` +
          'FIFO queues do not support per-message delay.',
      );
      delaySeconds = 0;
    }

    await this.sqs.send(
      new SendMessageCommand({
        QueueUrl: queueUrl,
        MessageBody: messageBody,
        // LOW-45: stamp the source lane's queue URL as a message attribute.
        // SQS attributes survive a redrive to the shared DLQ untouched, but
        // AWS gives no built-in way to recover which queue a DLQ message
        // originally came from — SqsDlqWorkerTask reads this back so its own
        // worker_failed_jobs recording uses the SAME (queueUrl, messageId)
        // idempotency key as SqsWorkerService's terminal-failure recording.
        MessageAttributes: {
          sourceQueueUrl: { DataType: 'String', StringValue: queueUrl },
        },
        ...(!isFifo && delaySeconds > 0 ? { DelaySeconds: delaySeconds } : {}),
        ...(isFifo
          ? {
              // Group by the configured payload field(s), falling back to the job
              // type so a FIFO job with no fifoGroupBy still gets one order.
              MessageGroupId: buildLockKey(type, payload, meta?.fifoGroupBy),
              // Content-based dedup id so a duplicate dispatch within SQS's 5-min
              // window is collapsed even if the queue lacks ContentBasedDeduplication.
              MessageDeduplicationId: createHash('sha256')
                .update(messageBody)
                .digest('hex'),
            }
          : {}),
      }),
    );

    this.logger.debug(
      `Dispatched type="${type}" to lane ${lane} (${queueUrl})`,
    );
  }

  /** Clamp an SQS delivery delay to the valid [0, 900] range (defaults to 0). */
  private clampDelay(seconds?: number): number {
    return Math.min(Math.max(seconds ?? 0, 0), SQS_DELAY_MAX);
  }
}
