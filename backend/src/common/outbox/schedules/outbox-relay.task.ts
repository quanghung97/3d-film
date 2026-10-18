import { randomUUID } from 'node:crypto';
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
 * Serializes short claim transactions across replicas. Publishing starts after
 * this transactional lock is released; the persisted owner and lease fence
 * finalization and allow recovery when a publisher crashes.
 */
const OUTBOX_RELAY_LOCK_KEY = 'outbox-relay:single-flight';

/**
 * Claims bounded durable commands in one short commit, publishes outside the
 * transaction and finalizes only its own unexpired lease. A crashed tick's
 * SENDING rows are reclaimable; late dispatch outcomes cannot overwrite the
 * replacement owner. Delivery remains at least once, including a crash after
 * SQS accepted a message and before its SENT commit.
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
    const em = this.em.fork();
    const ownerId = randomUUID();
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
      const now = new Date();
      const pending = await tx.find(
        OutboxMessage,
        {
          $or: [
            { status: OutboxStatus.PENDING },
            {
              status: OutboxStatus.SENDING,
              relayLeaseExpiresAt: { $lte: now },
            },
            // Historical SENDING rows predate leases and must also recover.
            { status: OutboxStatus.SENDING, relayLeaseExpiresAt: null },
          ],
        },
        {
          limit: OUTBOX_CONSTANTS.RELAY_BATCH_SIZE,
          orderBy: { createdAt: 'ASC', id: 'ASC' },
          refresh: true,
        },
      );
      for (const row of pending) {
        row.status = OutboxStatus.SENDING;
        row.relayOwnerId = ownerId;
        row.relayLeaseExpiresAt = new Date(
          Date.now() + OUTBOX_CONSTANTS.RELAY_LEASE_MS,
        );
      }
      if (pending.length) await tx.flush();
      return pending;
    });

    let sent = 0;
    for (let i = 0; i < claimed.length; i += DISPATCH_CONCURRENCY) {
      const batch = claimed.slice(i, i + DISPATCH_CONCURRENCY);
      await Promise.all(
        batch.map(async (row) => {
          // Renew each row before its batch, since an earlier slow batch may have
          // outlived claims queued behind it. Never revive an expired own lease.
          const owned = () => ({
            id: row.id,
            status: OutboxStatus.SENDING,
            relayOwnerId: ownerId,
            relayLeaseExpiresAt: { $gt: new Date() },
          });
          const write = em.fork();
          const renewed = await write.nativeUpdate(OutboxMessage, owned(), {
            relayLeaseExpiresAt: new Date(
              Date.now() + OUTBOX_CONSTANTS.RELAY_LEASE_MS,
            ),
          });
          if (!renewed) return;
          let outcome: Partial<OutboxMessage>;
          try {
            if (row.type === 'synastry-reply') {
              await this.jobDispatcher.dispatch(row.type, row.payload, {
                lane: 'low',
              });
            } else {
              await this.jobDispatcher.dispatch(row.type, row.payload);
            }
            outcome = { status: OutboxStatus.SENT, sentAt: new Date() };
          } catch (error) {
            const attempts = row.attempts + 1;
            outcome = {
              attempts,
              status:
                attempts >= OUTBOX_CONSTANTS.RELAY_MAX_ATTEMPTS
                  ? OutboxStatus.FAILED
                  : OutboxStatus.PENDING,
              lastError: (error instanceof Error
                ? error.message
                : String(error)
              ).slice(0, OUTBOX_CONSTANTS.ERROR_MAX_LENGTH),
            };
            this.logger.error(
              `Outbox publish failed for id=${row.id} type="${row.type}" (attempt ${attempts})`,
            );
          }
          const finalized = await write.nativeUpdate(OutboxMessage, owned(), {
            ...outcome,
            relayOwnerId: null,
            relayLeaseExpiresAt: null,
          });
          if (finalized && outcome.status === OutboxStatus.SENT) sent++;
        }),
      );
    }
    if (claimed.length)
      this.logger.debug(
        `Outbox relay published ${sent}/${claimed.length} row(s)`,
      );
  }
}
