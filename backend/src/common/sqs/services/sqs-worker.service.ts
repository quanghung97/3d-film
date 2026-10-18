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
 * via DeleteMessage; 'keep' covers retry / terminal-record / lock-busy, where
 * visibility was already adjusted in place and SQS owns the message's fate.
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

/**
 * Max messages pulled per poll. Capped at 10 (the SQS ReceiveMessage ceiling) so
 * a single poll can hand the worker a whole batch to process concurrently. This
 * is the main lane's throughput lever — previously the lane pulled one message,
 * processed it to completion (a slow job could take its full timeout), then
 * polled again, so a single slow job stalled the entire lane.
 */
const MAX_RECEIVE_BATCH = 10;

/**
 * How many messages from one batch run concurrently. Mirrors OutboxRelayTask's
 * DISPATCH_CONCURRENCY: a slow job (e.g. a push near its timeout) no longer
 * head-of-line-blocks the rest of the batch. Kept equal to MAX_RECEIVE_BATCH so
 * the whole poll runs concurrently, but decoupled so the two can be tuned
 * independently. Per-unique-job pg_try_advisory_xact_lock still prevents the
 * same logical job running twice (cross-worker and within a batch).
 */
const WORKER_CONCURRENCY = 10;

/**
 * Polls the configured SQS **priority lanes** in a single loop and processes
 * the highest-priority lane that has messages first (Laravel/lumina `poll()`
 * semantics). Each poll's batch is processed with bounded concurrency;
 * horizontal scale = more worker processes competing on the same lane URLs.
 *
 * Lanes are drained in order high → normal → low. All lanes except the last are
 * short-polled (`WaitTimeSeconds=1`) so a busy higher lane is re-hit quickly;
 * the last lane long-polls (`WaitTimeSeconds=20`) so an idle worker parks on
 * SQS instead of hot-looping. After the polled batch settles the cycle restarts
 * from the top, so a steady stream of high work starves lower lanes — by design.
 *
 * - On success: acks the message with a single DeleteMessage.
 * - On handler throw (before tries exhausted): does NOT delete, does NOT record
 *   → SQS visibility timeout → retry.
 * - On handler throw (at terminal attempt, receiveCount >= tries): records once
 *   in worker_failed_jobs; does NOT delete → SQS routes to DLQ. Dedup across
 *   worker pods is enforced by the (queueUrl, messageId) unique constraint in
 *   SqsFailedJobService, so no in-memory dedup set is needed.
 * - On unparseable body / unknown type: deletes (poison pill guard).
 *
 * RequestContext is forked once per message here, so individual handlers do NOT
 * need to wrap themselves in RequestContext.create.
 *
 * Resilience: the poll loop self-heals on unexpected errors, shutdown drains
 * the in-flight message, and a per-message heartbeat re-extends visibility so a
 * slow handler isn't double-processed.
 */
@Injectable()
export class SqsWorkerService implements OnModuleDestroy {
  private stopSignal = false;
  /** In-flight message promises — awaited on shutdown so we drain them. */
  private readonly inFlight = new Set<Promise<void>>();
  /** Outstanding long poll, drained on shutdown before providers are torn down. */
  private pendingReceive: Promise<Message[]> | null = null;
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
    if (this.inFlight.size === 0 && !this.pendingReceive) return;

    this.logger.info(
      `Shutdown — draining ${this.inFlight.size} in-flight message(s)`,
    );
    const draining: Promise<unknown>[] = [...this.inFlight];
    if (this.pendingReceive) draining.push(this.pendingReceive);
    await Promise.race([
      Promise.allSettled(draining),
      sleep(SHUTDOWN_DRAIN_TIMEOUT_MS),
    ]);
  }

  /** Begin polling (call once from the entry point, not from a module init). */
  async start(): Promise<void> {
    // Lanes arrive already ordered high → normal → low from parseLaneConfigs, but
    // sort defensively so the drain order is guaranteed regardless of input.
    this.lanes = [...this.configuredLanes].sort(LANE_ORDER);
    this.logger.info(
      `SQS worker starting — ${this.lanes.length} lane(s): ${this.lanes.map((l) => l.lane).join(', ')}`,
    );

    await this.runPriorityLoop();

    this.logger.info('SQS worker stopped');
  }

  /**
   * The single priority loop: drain lanes high → normal → low, one poll's batch
   * at a time (processed with bounded concurrency). Ordering matters — high
   * must be checked before lower lanes so a busy high lane always preempts them
   * (Laravel priority).
   */
  private async runPriorityLoop(): Promise<void> {
    while (!this.stopSignal) {
      let currentLane: SqsLaneConfig | undefined;
      try {
        for (let i = 0; i < this.lanes.length; i++) {
          if (this.stopSignal) break;
          const lane = this.lanes[i];
          currentLane = lane;
          // Only the last lane long-polls (20s); the rest short-poll (1s) so a
          // busy higher lane is re-hit quickly. When all lanes are empty the
          // last lane's long-poll absorbs the idle wait instead of hot-looping.
          const wait = i === this.lanes.length - 1 ? 20 : 1;
          const messages = await this.receiveTracked(lane, wait);
          if (this.stopSignal) break;
          if (messages.length > 0) {
            // Process the batch with bounded concurrency so one slow message
            // can't head-of-line-block the rest. After the batch settles,
            // restart the cycle from the top so a newly-arrived high message
            // preempts any lower-lane work.
            await this.processBatch(lane, messages);
            break;
          }
        }
      } catch (err) {
        // Self-heal: an unexpected throw (including a receive error) must not
        // kill the loop. Back off briefly and continue.
        this.logger.error(
          { err, lane: currentLane?.lane },
          `Priority loop error; recovering in ${LOOP_ERROR_BACKOFF_MS}ms`,
        );
        await sleep(LOOP_ERROR_BACKOFF_MS);
      }
    }
  }

  private async receiveTracked(
    lane: SqsLaneConfig,
    waitSeconds: number,
  ): Promise<Message[]> {
    const promise = this.receive(lane, waitSeconds);
    this.pendingReceive = promise;
    try {
      return await promise;
    } finally {
      this.pendingReceive = null;
    }
  }

  /**
   * Process a poll's messages with bounded concurrency (WORKER_CONCURRENCY),
   * mirroring OutboxRelayTask's DISPATCH_CONCURRENCY pattern. A slow message can
   * no longer head-of-line-block the rest of the batch. Individual failures are
   * swallowed inside processOne (it decides delete/keep and self-heals), so we
   * await allSettled and never abort the batch on one bad message. Each message
   * is still tracked in inFlight so shutdown drains all of them.
   */
  private async processBatch(
    lane: SqsLaneConfig,
    messages: Message[],
  ): Promise<void> {
    for (let i = 0; i < messages.length; i += WORKER_CONCURRENCY) {
      const slice = messages.slice(i, i + WORKER_CONCURRENCY);
      await Promise.allSettled(
        slice.map((msg) => this.trackMessage(this.processOne(lane, msg))),
      );
    }
  }

  /** Track an in-flight message promise so shutdown can drain it. */
  private async trackMessage(msg: Promise<unknown>): Promise<void> {
    const wrapped = msg.then(
      () => undefined,
      () => undefined,
    );
    this.inFlight.add(wrapped);
    try {
      await msg;
    } finally {
      this.inFlight.delete(wrapped);
    }
  }

  /**
   * Public for testing. Pulls up to `MAX_RECEIVE_BATCH` messages in one call.
   * Throws on an SQS error so runPriorityLoop's catch can back off — swallowing
   * here would hide a transient failure and silently skip the lane for a cycle.
   *
   * The lane carries a queue NAME; the URL is resolved via GetQueueUrl (cached).
   */
  async receive(lane: SqsLaneConfig, waitSeconds: number): Promise<Message[]> {
    const queueUrl = await this.urlResolver.resolve(lane.queueName);
    const result = await this.sqs.send(
      new ReceiveMessageCommand({
        QueueUrl: queueUrl,
        MaxNumberOfMessages: MAX_RECEIVE_BATCH,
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
      // One RequestContext fork per message so handlers don't create their own;
      // the unique lock + timeout share that fork's connection. The heartbeat
      // keeps the message invisible while a slow handler runs.
      await this.withHeartbeat(queueUrl, msg.ReceiptHandle!, () =>
        RequestContext.create(this.em, () =>
          this.runHandler(handler, payload, meta),
        ),
      );
      await this.deleteMessage(queueUrl, msg.ReceiptHandle!);
      return { action: 'delete', receiptHandle: msg.ReceiptHandle! };
    } catch (err) {
      // Lock busy = another worker has this unique job. Not a failure: retry
      // shortly without burning an attempt or recording it.
      if (err instanceof JobLockBusyError) {
        this.logger.debug(
          { err, job_type: type, message_id: msg.MessageId },
          'SQS job lock busy — retrying shortly',
        );
        await this.tryChangeVisibility(
          queueUrl,
          msg.ReceiptHandle!,
          Math.min(
            SQS_VISIBILITY_MAX,
            Math.max(1, err.retryAfterSeconds ?? 10),
          ),
        );
        return { action: 'keep' };
      }

      const errorMessage = err instanceof Error ? err.message : String(err);

      const receiveCount = parseInt(
        msg.Attributes?.ApproximateReceiveCount ?? '1',
        10,
      );
      const tries = meta?.tries ?? 3;

      if (receiveCount < tries) {
        // Not terminal: set the visibility timeout to the backoff delay and let
        // SQS redeliver. Don't record, don't delete.
        const delay = resolveBackoffSeconds(meta?.backoff ?? 30, receiveCount);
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
