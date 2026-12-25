import { Injectable, Inject, Optional, OnModuleDestroy } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import {
  SQSClient,
  ReceiveMessageCommand,
  DeleteMessageCommand,
  ChangeMessageVisibilityCommand,
  Message,
} from '@aws-sdk/client-sqs';
import { EntityManager, RequestContext } from '@mikro-orm/postgresql';
import { SQS_CLIENT, SQS_LANE_CONFIGS } from '@common/sqs/constants';
import { getSqsJobMetadata } from '@common/sqs/decorators';
import type { SqsJobMetadata } from '@common/sqs/decorators';
import type {
  SqsJobHandler,
  SqsLane,
  SqsLaneConfig,
} from '@common/sqs/interfaces';
import {
  resolveBackoffSeconds,
  runWithTimeout,
  buildLockKey,
  advisoryLockKeys,
  JobLockBusyError,
  JobTimeoutError,
  SQS_VISIBILITY_MAX,
  sleep,
  LOOP_ERROR_BACKOFF_MS,
  HEARTBEAT_INTERVAL_SECONDS,
  HEARTBEAT_LEASE_SECONDS,
  SHUTDOWN_DRAIN_TIMEOUT_MS,
} from '@common/sqs/helpers';
import { SqsJobRegistry } from './sqs-job-registry.service';
import { SqsFailedJobService } from './sqs-failed-job.service';
import { SqsQueueUrlResolver } from './sqs-queue-url-resolver.service';

/**
 * Internal signal used by processOne only. processOne acks ('delete') directly
 * via DeleteMessage; 'keep' covers retries and terminal records, where SQS
 * owns the message's fate.
 * Kept as a return type so tests can assert the decision.
 */
type MessageOutcome =
  | { action: 'delete'; receiptHandle: string }
  | { action: 'keep' };

type PoisonReason =
  | 'parse_error'
  | 'invalid_envelope'
  | 'invalid_type'
  | 'unregistered_type'
  | 'schema_validation_failed';

function isPlainObject(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value);
}

/** Fixed per-instance limit shared by Dev and PRD. Receive only free slots. */
const WORKER_CONCURRENCY = 5;
const MAX_RECEIVE_BATCH = WORKER_CONCURRENCY;
const LOW_LANE_CONCURRENCY = 1;
const PRIORITY_BURST = 4;
const EMPTY_POLL_BACKOFF_MS = 200;
// Covers the current push and generation leases (90s and 150s) with slack.
const LOCK_BUSY_MAX_WAIT_MS = 180_000;

function lockBusyRetrySeconds(error: JobLockBusyError): number {
  return Math.min(
    SQS_VISIBILITY_MAX,
    Math.max(1, Math.ceil(error.retryAfterSeconds ?? 10)),
  );
}

/**
 * Polls the configured SQS lanes in one loop and receives only enough messages
 * to fill free handler slots. Normal work has priority, with periodic low
 * polls for progress under sustained higher-priority load. Low can occupy one of
 * the five slots per instance. An optional legacy high queue is drained first.
 * Idle long polls keep the worker parked on SQS between deliveries.
 *
 * - On success: acks the message with a single DeleteMessage.
 * - On handler throw (before tries exhausted): does NOT delete, does NOT record
 *   → SQS visibility timeout → retry.
 * - On handler throw (at terminal attempt, receiveCount >= tries): records once
 *   in worker_failed_jobs; does NOT delete → SQS routes to DLQ. Dedup across
 *   worker pods is enforced by the (queueUrl, messageId) unique constraint in
 *   SqsFailedJobService, so no in-memory dedup set is needed.
 * - On a busy job lock: waits under the current receipt and heartbeat, up to
 *   the lock-wait budget, before falling back to the ordinary failure path.
 * - On unparseable body / unknown type: deletes (poison pill guard).
 *
 * A fresh RequestContext is forked for each handler attempt, including a local
 * lock retry, so individual handlers do NOT need to wrap themselves in one.
 *
 * Resilience: the poll loop self-heals on unexpected errors, shutdown drains
 * the in-flight message, and a per-message heartbeat re-extends visibility so a
 * slow handler isn't double-processed.
 */
@Injectable()
export class SqsWorkerService implements OnModuleDestroy {
  private stopSignal = false;
  private readonly lockWaitAbort = new AbortController();
  /** Active handlers and their source lanes, including their acknowledgement. */
  private readonly inFlight = new Map<Promise<void>, SqsLane>();
  /** Outstanding poll, including returning any deliveries received on shutdown. */
  private pendingReceive: Promise<number> | null = null;
  private drainPromise: Promise<void> | null = null;
  private priorityStartsSinceLow = 0;
  /** Lanes ordered high → low, built once in start(). */
  private lanes: SqsLaneConfig[] = [];

  constructor(
    @InjectPinoLogger(SqsWorkerService.name)
    private readonly logger: PinoLogger,
    @Inject(SQS_CLIENT) private readonly sqs: SQSClient,
    private readonly registry: SqsJobRegistry,
    @Inject(SQS_LANE_CONFIGS) private readonly configuredLanes: SqsLaneConfig[],
    private readonly em: EntityManager,
    private readonly urlResolver: SqsQueueUrlResolver,
    @Optional() private readonly failedJobService?: SqsFailedJobService,
  ) {}

  /**
   * Stop the loop, then wait (bounded by SHUTDOWN_DRAIN_TIMEOUT_MS) for the
   * running message so Nest doesn't tear down the DB connection mid-handler. A
   * stuck handler can't block shutdown forever — the unfinished message reappears
   * on the queue (at-least-once) and is retried.
   */
  async onModuleDestroy(): Promise<void> {
    this.stopSignal = true;
    this.lockWaitAbort.abort();
    this.drainPromise ??= this.drain();
    await this.drainPromise;
  }

  private async drain(): Promise<void> {
    if (this.inFlight.size === 0 && !this.pendingReceive) return;

    this.logger.info(
      `Shutdown — draining ${this.inFlight.size} in-flight message(s)`,
    );
    const draining: Promise<unknown>[] = [...this.inFlight.keys()];
    if (this.pendingReceive) draining.push(this.pendingReceive);
    let timer: ReturnType<typeof setTimeout> | undefined;
    try {
      await Promise.race([
        Promise.allSettled(draining),
        new Promise<void>((resolve) => {
          timer = setTimeout(resolve, SHUTDOWN_DRAIN_TIMEOUT_MS);
        }),
      ]);
    } finally {
      if (timer) clearTimeout(timer);
    }
  }

  /** Begin polling (call once from the entry point, not from a module init). */
  async start(): Promise<void> {
    // Lanes arrive already ordered high → normal → low from parseLaneConfigs, but
    // sort defensively so the drain order is guaranteed regardless of input.
    this.lanes = [...this.configuredLanes].sort(LANE_ORDER);
    this.logger.info(
      `SQS worker starting — ${this.lanes.length} lane(s): ${this.lanes.map((l) => l.lane).join(', ')}; ` +
        `concurrency=${WORKER_CONCURRENCY}, low=${LOW_LANE_CONCURRENCY}`,
    );

    await this.runPriorityLoop();
    await this.drainPromise;

    this.logger.info('SQS worker stopped');
  }

  /**
   * Wait for any occupied slot to finish when full. With a free slot, poll
   * eligible lanes again without waiting for other messages to settle.
   */
  private async runPriorityLoop(): Promise<void> {
    while (!this.stopSignal) {
      if (this.inFlight.size >= WORKER_CONCURRENCY) {
        await Promise.race(this.inFlight.keys());
        continue;
      }

      const lanes = this.pollLanes();
      let startedWork = false;
      for (let i = 0; i < lanes.length; i++) {
        if (this.stopSignal) break;
        const lane = lanes[i];
        const capacity = this.availableSlots(lane);
        if (capacity <= 0) continue;

        let wait = 1;
        if (i === lanes.length - 1) {
          // Keep multi-lane waits short so new normal work is checked promptly.
          // The sole idle lane may long-poll for the full SQS interval.
          wait = lanes.length > 1 ? 5 : 20;
          if (this.inFlight.size > 0) wait = 2;
        }
        if (lane.lane === 'low') this.priorityStartsSinceLow = 0;

        try {
          const started = await this.receiveTracked(lane, wait, capacity);
          if (started) {
            startedWork = true;
            if (lane.lane !== 'low') {
              this.priorityStartsSinceLow = Math.min(
                PRIORITY_BURST,
                this.priorityStartsSinceLow + started,
              );
            }
            break;
          }
        } catch (err) {
          // A saturated or unavailable lane may fail its receive. Give another
          // configured lane a chance after backing off from the error.
          this.logger.error(
            { err, lane: lane.lane },
            `Priority loop error; recovering in ${LOOP_ERROR_BACKOFF_MS}ms`,
          );
          if (!this.stopSignal) await sleep(LOOP_ERROR_BACKOFF_MS);
        }
      }
      // A queue at its in-flight limit or a local emulator can return an
      // empty poll immediately. Avoid spinning when no lane has available work.
      if (!startedWork && !this.stopSignal) await sleep(EMPTY_POLL_BACKOFF_MS);
    }
  }

  /** Allow one low poll after a higher-priority burst when a low slot is free. */
  private pollLanes(): SqsLaneConfig[] {
    const available = this.lanes.filter(
      (lane) => this.availableSlots(lane) > 0,
    );
    if (this.priorityStartsSinceLow >= PRIORITY_BURST) {
      const lowIndex = available.findIndex((lane) => lane.lane === 'low');
      if (lowIndex > 0) available.unshift(...available.splice(lowIndex, 1));
    }
    return available;
  }

  private availableSlots(lane: SqsLaneConfig): number {
    const slots = WORKER_CONCURRENCY - this.inFlight.size;
    if (lane.lane !== 'low') return slots;
    const activeLow = [...this.inFlight.values()].filter(
      (active) => active === 'low',
    ).length;
    return Math.min(slots, LOW_LANE_CONCURRENCY - activeLow);
  }

  private async receiveTracked(
    lane: SqsLaneConfig,
    waitSeconds: number,
    maxMessages: number,
  ): Promise<number> {
    const promise = (async () => {
      const messages = await this.receive(lane, waitSeconds, maxMessages);
      if (this.stopSignal) {
        if (messages.length) {
          const queueUrl = await this.urlResolver.resolve(lane.queueName);
          await Promise.all(
            messages.map((message) =>
              this.tryChangeVisibility(queueUrl, message.ReceiptHandle!, 0),
            ),
          );
        }
        return 0;
      }

      for (const message of messages) this.startMessage(lane, message);
      return messages.length;
    })();
    this.pendingReceive = promise;
    try {
      return await promise;
    } finally {
      this.pendingReceive = null;
    }
  }

  /** Keep the slot occupied through the handler's acknowledgement or retry. */
  private startMessage(lane: SqsLaneConfig, message: Message): void {
    const tracked = this.processOne(lane, message)
      .then(
        () => undefined,
        (err) => {
          this.logger.error(
            { err, lane: lane.lane, message_id: message.MessageId },
            'Unexpected SQS message processing failure',
          );
        },
      )
      .finally(() => {
        this.inFlight.delete(tracked);
      });
    this.inFlight.set(tracked, lane.lane);
  }

  /**
   * Public for testing. Pulls up to `MAX_RECEIVE_BATCH` messages in one call.
   * Throws on an SQS error so runPriorityLoop's catch can back off — swallowing
   * here would hide a transient failure and silently skip the lane for a cycle.
   *
   * The lane carries a queue NAME; the URL is resolved via GetQueueUrl (cached).
   */
  async receive(
    lane: SqsLaneConfig,
    waitSeconds: number,
    maxMessages = MAX_RECEIVE_BATCH,
  ): Promise<Message[]> {
    const queueUrl = await this.urlResolver.resolve(lane.queueName);
    const result = await this.sqs.send(
      new ReceiveMessageCommand({
        QueueUrl: queueUrl,
        MaxNumberOfMessages: Math.min(maxMessages, MAX_RECEIVE_BATCH),
        WaitTimeSeconds: waitSeconds,
        // ApproximateReceiveCount lets processOne detect the terminal attempt.
        MessageSystemAttributeNames: ['ApproximateReceiveCount'],
      }),
    );
    return result.Messages ?? [];
  }

  /**
   * Process exactly one message: parse → registry lookup → run handler under a
   * heartbeat (keeps the message invisible while a slow handler runs). Ack with
   * a single DeleteMessage on success or poison-pill; leave the message for
   * SQS retry/DLQ on a transient failure. Returns the decision for testability.
   */
  async processOne(lane: SqsLaneConfig, msg: Message): Promise<MessageOutcome> {
    const queueUrl = await this.urlResolver.resolve(lane.queueName);
    let body: unknown;
    try {
      body = JSON.parse(msg.Body ?? '{}');
    } catch {
      return this.recordPoisonAndDelete(
        lane,
        queueUrl,
        msg,
        undefined,
        'parse_error',
      );
    }

    if (!isPlainObject(body) || !isPlainObject(body.payload)) {
      return this.recordPoisonAndDelete(
        lane,
        queueUrl,
        msg,
        isPlainObject(body) && typeof body.type === 'string'
          ? body.type
          : undefined,
        'invalid_envelope',
      );
    }

    const { type } = body;
    if (typeof type !== 'string' || !type.trim()) {
      return this.recordPoisonAndDelete(
        lane,
        queueUrl,
        msg,
        undefined,
        'invalid_type',
      );
    }

    const handler = this.registry.get(type);
    if (!handler) {
      return this.recordPoisonAndDelete(
        lane,
        queueUrl,
        msg,
        type,
        'unregistered_type',
      );
    }

    const meta = getSqsJobMetadata(handler.constructor);
    let payload = body.payload;
    if (meta?.payloadSchema) {
      const result = meta.payloadSchema.safeParse(payload);
      if (!result.success) {
        return this.recordPoisonAndDelete(
          lane,
          queueUrl,
          msg,
          type,
          'schema_validation_failed',
        );
      }
      payload = result.data;
    }

    try {
      // Keep the same receipt and heartbeat through lock contention, and use
      // a fresh ORM context for each attempt so no transaction stays open while waiting.
      await this.withHeartbeat(queueUrl, msg.ReceiptHandle!, () =>
        this.runWithLockWait(
          () =>
            RequestContext.create(this.em, () =>
              this.runHandler(handler, payload, meta),
            ),
          type,
          msg.MessageId,
        ),
      );
      await this.deleteMessage(queueUrl, msg.ReceiptHandle!);
      return { action: 'delete', receiptHandle: msg.ReceiptHandle! };
    } catch (err) {
      const errorMessage = err instanceof Error ? err.message : String(err);

      const receiveCount = parseInt(
        msg.Attributes?.ApproximateReceiveCount ?? '1',
        10,
      );
      const tries = meta?.tries ?? 3;

      if (receiveCount < tries) {
        // Not terminal: set the visibility timeout to the backoff delay and let
        // SQS redeliver. Don't record, don't delete.
        const delay =
          err instanceof JobLockBusyError
            ? lockBusyRetrySeconds(err)
            : resolveBackoffSeconds(meta?.backoff ?? 30, receiveCount);
        await this.tryChangeVisibility(queueUrl, msg.ReceiptHandle!, delay);
        this.logger.warn(
          {
            err,
            job_type: type,
            message_id: msg.MessageId,
            receive_count: receiveCount,
            tries,
          },
          `SQS job attempt ${receiveCount}/${tries} failed; retry in ${delay}s`,
        );
      } else {
        // Terminal: record once, then let SQS route to the DLQ. The (queueUrl,
        // messageId) unique constraint makes a duplicate delivery a no-op insert.
        this.logger.error(
          {
            err,
            job_type: type,
            message_id: msg.MessageId,
            receive_count: receiveCount,
            tries,
          },
          'SQS job failed terminally; recording to worker_failed_jobs and routing to DLQ',
        );
        await this.failedJobService?.record(
          type,
          queueUrl,
          msg.MessageId ?? '',
          payload,
          errorMessage,
        );
      }
      return { action: 'keep' };
    }
  }

  /** Wait for ordinary lock contention without consuming another SQS receive. */
  private async runWithLockWait(
    work: () => Promise<void>,
    type: string,
    messageId?: string,
  ): Promise<void> {
    let deadline: number | undefined;
    for (;;) {
      try {
        await work();
        return;
      } catch (err) {
        if (!(err instanceof JobLockBusyError)) throw err;

        const delay = lockBusyRetrySeconds(err);
        const now = Date.now();
        deadline ??= now + LOCK_BUSY_MAX_WAIT_MS;
        if (this.stopSignal || now + delay * 1000 > deadline) throw err;

        this.logger.debug(
          {
            err,
            job_type: type,
            message_id: messageId,
            retry_in_seconds: delay,
          },
          'SQS job lock busy — waiting under the current receipt',
        );
        await sleep(delay * 1000, this.lockWaitAbort.signal);
        if (this.stopSignal) throw err;
      }
    }
  }

  private async recordPoisonAndDelete(
    lane: SqsLaneConfig,
    queueUrl: string,
    msg: Message,
    type: string | undefined,
    reason: PoisonReason,
  ): Promise<MessageOutcome> {
    const details = {
      lane: lane.lane,
      type: type ?? 'unknown',
      message_id: msg.MessageId ?? '',
      reason,
    };
    try {
      await this.failedJobService?.record(
        details.type,
        queueUrl,
        details.message_id,
        {},
        reason,
      );
    } catch (err) {
      this.logger.error(
        { err, ...details },
        'Failed to audit poison SQS message',
      );
      return { action: 'keep' };
    }

    this.logger.warn(details, 'Rejected poison SQS message');
    await this.deleteMessage(queueUrl, msg.ReceiptHandle!);
    return { action: 'delete', receiptHandle: msg.ReceiptHandle! };
  }

  /**
   * Run `work` while periodically extending the message's visibility timeout so
   * a handler that outlives the queue's VisibilityTimeout isn't redelivered to
   * another worker mid-flight. Best-effort, and always cleared in `finally`.
   */
  private async withHeartbeat<T>(
    queueUrl: string,
    receiptHandle: string,
    work: () => Promise<T>,
  ): Promise<T> {
    const timer = setInterval(() => {
      void this.tryChangeVisibility(
        queueUrl,
        receiptHandle,
        HEARTBEAT_LEASE_SECONDS,
      );
    }, HEARTBEAT_INTERVAL_SECONDS * 1000);
    // Don't let the heartbeat keep the event loop alive on shutdown.
    if (typeof timer.unref === 'function') timer.unref();

    try {
      return await work();
    } finally {
      clearInterval(timer);
    }
  }

  /**
   * Run a handler with its configured timeout and, for unique jobs, under a
   * Postgres advisory transaction lock so the same logical job never runs
   * concurrently across instances (Laravel WithoutOverlapping / ShouldBeUnique).
   *
   * Must be called inside a RequestContext fork — it uses the contextual EM.
   */
  private async runHandler(
    handler: SqsJobHandler,
    payload: Record<string, unknown>,
    meta?: SqsJobMetadata,
  ): Promise<void> {
    const timeout = meta?.timeout ?? 0;
    const work = () => {
      const controller = new AbortController();
      return runWithTimeout(
        handler.handle(payload, { signal: controller.signal }),
        timeout,
        () => controller.abort(new JobTimeoutError(timeout)),
      );
    };

    if (!meta?.unique) {
      await work();
      return;
    }

    // pg_try_advisory_xact_lock is non-blocking and auto-released at tx end, so
    // a crashed worker can never strand the lock. Run the handler inside that
    // same transaction; if the lock is taken, another instance has the job.
    const lockKey = buildLockKey(meta.type, payload, meta.uniqueBy);
    const [a, b] = advisoryLockKeys(lockKey);
    const em = RequestContext.getEntityManager() ?? this.em;

    await em.transactional(async (tx) => {
      // Run the lock probe on the transaction's own connection so the xact lock
      // belongs to this transaction and auto-releases on commit/rollback.
      const rows = (await tx
        .getConnection()
        .execute(
          'select pg_try_advisory_xact_lock(?, ?) as locked',
          [a, b],
          'all',
          tx.getTransactionContext(),
        )) as Array<{ locked: boolean }>;
      if (!rows[0]?.locked) throw new JobLockBusyError(lockKey);
      await work();
    });
  }

  private async tryChangeVisibility(
    queueUrl: string,
    receiptHandle: string,
    seconds: number,
  ): Promise<void> {
    try {
      await this.sqs.send(
        new ChangeMessageVisibilityCommand({
          QueueUrl: queueUrl,
          ReceiptHandle: receiptHandle,
          VisibilityTimeout: seconds,
        }),
      );
    } catch (err) {
      // Non-fatal: the message just retries on the queue's default timeout.
      this.logger.warn(
        { err },
        'ChangeMessageVisibility failed (will use default timeout)',
      );
    }
  }

  /**
   * Delete one acked message. Acks are issued individually per message (SQS has
   * no batch delete here) but many may be in flight concurrently. A failure is
   * logged but not thrown: the message reappears and is reprocessed idempotently
   * (SQS is at-least-once).
   */
  private async deleteMessage(
    queueUrl: string,
    receiptHandle: string,
  ): Promise<void> {
    try {
      await this.sqs.send(
        new DeleteMessageCommand({
          QueueUrl: queueUrl,
          ReceiptHandle: receiptHandle,
        }),
      );
    } catch (err) {
      this.logger.warn(
        { err },
        'Delete failed (message may have been retried)',
      );
    }
  }
}

/** Lane priority comparator: high < normal < low (ascending = checked first). */
const LANE_PRIORITY: Record<SqsLane, number> = { high: 0, normal: 1, low: 2 };
const LANE_ORDER = (a: SqsLaneConfig, b: SqsLaneConfig): number =>
  LANE_PRIORITY[a.lane] - LANE_PRIORITY[b.lane];
