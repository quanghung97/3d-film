import { Injectable } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { Cron } from '@nestjs/schedule';
import { EntityManager } from '@mikro-orm/postgresql';

import { JobDispatcher } from '@common/sqs/services';
import { advisoryLockKeys } from '@common/sqs/helpers';
import { OutboxMessage } from '../entities';
import { OutboxStatus } from '../enums';
import { OUTBOX_CONSTANTS } from '../constants';

/**
 * How many outbox rows to dispatch concurrently in a single tick.
 * Prevents overwhelming Redis/network while still getting parallelism.
 */
const DISPATCH_CONCURRENCY = 10;

/**
 * Fixed advisory-lock key that serializes the relay across API replicas. Only
 * one replica may relay at a time; the rest block on `pg_advisory_xact_lock`
 * until the winner commits (then find nothing PENDING and return). The lock is
 * transactional and auto-releases on commit/rollback, so a crashed relay can
 * never strand it. This is the single-flight guard that stops duplicate SQS
 * publishes across replicas; handler idempotency still absorbs any straggler.
 */
const OUTBOX_RELAY_LOCK_KEY = 'outbox-relay:single-flight';

/**
 * Publishes PENDING transactional-outbox rows to SQS.
 *
 * The producer commits the business row + a PENDING outbox row atomically; this
 * relay is the second half — it polls PENDING rows and dispatches each to its
 * queue via JobDispatcher, marking it SENT on success. This closes the
 * commit→dispatch crash window a bare post-commit `dispatch()` still has.
 *
 * At-least-once by design: if the process dies after `dispatch()` but before the
 * SENT flush, the row stays PENDING and is re-dispatched next sweep. SQS is
 * already at-least-once and every @SqsJob handler is idempotent, so a duplicate
 * publish is a no-op — the same guarantee the worker relies on.
 *
 * Multi-instance note: the relay is instance-locked with a transactional
 * `pg_advisory_xact_lock` (OUTBOX_RELAY_LOCK_KEY). HIGH-43: the lock/transaction
 * only wraps the CLAIM step — selecting the oldest PENDING batch and flipping it
 * to SENDING — and commits (releasing the lock) immediately after. The actual
 * SQS dispatch happens OUTSIDE any transaction/lock, so a slow or hanging SQS
 * call no longer holds up the other replicas waiting on the lock. A row leaving
 * PENDING (→ SENDING) is what stops a losing replica's next tick from re-claiming
 * the same rows, so single-flight is preserved without holding the lock across
 * the network call. The dispatch outcome (SENT / back to PENDING / FAILED) is
 * persisted in a short separate finalize transaction that needs no lock — these
 * rows are exclusively owned by this tick once claimed.
 *
 * Dispatch concurrency: rows are dispatched in parallel (up to 10 at a time) so
 * a single slow/failing row no longer blocks the entire batch — avoiding the
 * head-of-line blocking the original sequential dispatch had.
 */
@Injectable()
export class OutboxRelayTask {
  constructor(
    @InjectPinoLogger(OutboxRelayTask.name) private readonly logger: PinoLogger,
    private readonly em: EntityManager,
    private readonly jobDispatcher: JobDispatcher,
  ) {}

  @Cron(OUTBOX_CONSTANTS.RELAY_CRON)
  async tick(): Promise<void> {
    // Fork a contextual EM for this tick, exactly as the HTTP middleware does per request.
    const em = this.em.fork();

    // Phase 1 — claim: single-flight across replicas via the transactional
    // advisory lock (auto-releases on commit/rollback, so a crashed relay can't
    // strand it). A losing replica blocks here until the winner commits, then
    // finds nothing PENDING and returns. Select the oldest PENDING batch and
    // flip it to SENDING, then commit — this releases the lock BEFORE any SQS
    // call.
    const claimed = await em.transactional(async (tx) => {
      const [lockA, lockB] = advisoryLockKeys(OUTBOX_RELAY_LOCK_KEY);
      await tx
        .getConnection()
        .execute(
          'select pg_advisory_xact_lock(?, ?)',
          [lockA, lockB],
          'all',
          tx.getTransactionContext(),
        );

      // Bounded sweep: oldest PENDING first, capped at RELAY_BATCH_SIZE.
      const pending = await tx.find(
        OutboxMessage,
        { status: OutboxStatus.PENDING },
        {
          limit: OUTBOX_CONSTANTS.RELAY_BATCH_SIZE,
          orderBy: { createdAt: 'ASC' },
        },
      );

      if (pending.length === 0) return pending;

      for (const row of pending) {
        row.status = OutboxStatus.SENDING;
      }
      await tx.flush();

      return pending;
    });

    if (claimed.length === 0) return;

    // Phase 2 — dispatch: no transaction/lock held here. Dispatch in concurrent
    // batches so a slow/failing row does not block the entire batch (avoids
    // head-of-line blocking the sequential loop had).
    let sent = 0;
    for (let i = 0; i < claimed.length; i += DISPATCH_CONCURRENCY) {
      const batch = claimed.slice(i, i + DISPATCH_CONCURRENCY);
      const results = await Promise.allSettled(
        batch.map((row) => this.jobDispatcher.dispatch(row.type, row.payload)),
      );

      for (let j = 0; j < batch.length; j++) {
        const row = batch[j];
        const result = results[j];

        if (result.status === 'fulfilled') {
          row.status = OutboxStatus.SENT;
          row.sentAt = new Date();
          sent++;
        } else {
          const err = result.reason;
          row.attempts += 1;
          row.lastError = (
            err instanceof Error ? err.message : String(err)
          ).slice(0, OUTBOX_CONSTANTS.ERROR_MAX_LENGTH);

          if (row.attempts >= OUTBOX_CONSTANTS.RELAY_MAX_ATTEMPTS) {
            // Poison row: park as FAILED so it stops being re-swept. Left PENDING it
            // would retry every tick forever and, being oldest-first, block newer
            // rows from publishing (head-of-line). Inspect/replay manually.
            row.status = OutboxStatus.FAILED;
            this.logger.error(
              `Outbox row id=${row.id} type="${row.type}" parked as FAILED after ${row.attempts} attempts: ${row.lastError}`,
            );
          } else {
            // Compensating update: hand the claimed row back to PENDING so the
            // next sweep retries it.
            row.status = OutboxStatus.PENDING;
            this.logger.error(
              `Outbox publish failed for id=${row.id} type="${row.type}" (attempt ${row.attempts})`,
              err instanceof Error ? err.stack : undefined,
            );
          }
        }
      }
    }

    // Phase 3 — finalize: persist the dispatch outcome for the whole batch. No
    // lock needed — these rows left PENDING in phase 1, so no other replica can
    // be racing them.
    await em.transactional(async (tx) => {
      await tx.flush();
    });

    this.logger.debug(
      `Outbox relay published ${sent}/${claimed.length} row(s)`,
    );
  }
}
