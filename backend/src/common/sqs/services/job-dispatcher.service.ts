import { createHash } from 'node:crypto';
import { Injectable, Inject } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import {
  SQSClient,
  SendMessageCommand,
  GetQueueAttributesCommand,
} from '@aws-sdk/client-sqs';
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
 * A job is `{ type, payload }` on the wire. Producers use `normal` by default
 * for push, planning and other jobs, and `low` for Conversation/Synastry
 * generation. The worker routes by job type. Legacy high requests use normal.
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
 *   await jobDispatcher.dispatch('conversation-generate-reply', { assistantMessageId }, { lane: 'low' });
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
   * @param opts.lane         Priority lane; default `normal`. Legacy high and
   *                          unconfigured lanes use the required normal queue.
   * @param opts.delaySeconds SQS delivery delay, clamped to [0, 900].
   */
  async dispatch(
    type: string,
    payload: Record<string, unknown>,
    opts?: { delaySeconds?: number; lane?: SqsLane },
  ): Promise<void> {
    const lane = this.resolveLane(opts?.lane);
    const queueName = this.queueName(lane);
    // Resolve the URL by NAME via GetQueueUrl (cached) — never pasted in env.
    const queueUrl = await this.urlResolver.resolve(queueName);

    // FIFO grouping only matters when the lane is a .fifo queue; metadata is
    // looked up solely for fifoGroupBy in that case.
    const handler = this.registry.get(type);
    const meta = handler ? getSqsJobMetadata(handler.constructor) : undefined;

    const messageBody = JSON.stringify({ type, payload });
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
        // Preserve the source lane for operators inspecting messages in the DLQ.
        // Terminal failures are recorded by SqsWorkerService before SQS redrive.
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

  /** Approximate outstanding work on the physical lane (including fallback). */
  async getBacklog(requestedLane: SqsLane): Promise<number> {
    const lane = this.resolveLane(requestedLane);
    const queueUrl = await this.urlResolver.resolve(this.queueName(lane));
    const { Attributes } = await this.sqs.send(
      new GetQueueAttributesCommand({
        QueueUrl: queueUrl,
        AttributeNames: [
          'ApproximateNumberOfMessages',
          'ApproximateNumberOfMessagesNotVisible',
          'ApproximateNumberOfMessagesDelayed',
        ],
      }),
    );
    return (
      Number(Attributes?.ApproximateNumberOfMessages ?? 0) +
      Number(Attributes?.ApproximateNumberOfMessagesNotVisible ?? 0) +
      Number(Attributes?.ApproximateNumberOfMessagesDelayed ?? 0)
    );
  }

  private resolveLane(requestedLane: SqsLane = 'normal'): SqsLane {
    return requestedLane === 'low' && this.laneToName.has('low')
      ? 'low'
      : 'normal';
  }

  private queueName(lane: SqsLane): string {
    const queueName = this.laneToName.get(lane);
    if (!queueName) {
      throw new Error(
        `No SQS queue name for lane "${lane}". SQS_JOBS_NORMAL_QUEUE_NAME must be set.`,
      );
    }
    return queueName;
  }

  /** Clamp an SQS delivery delay to the valid [0, 900] range (defaults to 0). */
  private clampDelay(seconds?: number): number {
    return Math.min(Math.max(seconds ?? 0, 0), SQS_DELAY_MAX);
  }
}
