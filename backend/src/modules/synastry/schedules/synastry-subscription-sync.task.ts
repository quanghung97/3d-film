import { Injectable } from '@nestjs/common';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import { Cron } from '@nestjs/schedule';
import { EntityManager } from '@mikro-orm/postgresql';

import { advisoryLockKeys } from '@common/sqs/helpers';

import { Subscription } from '@/modules/payment/entities/subscription.entity';
import { SubscriptionStatus } from '@/modules/payment/enums';

import { SynastryWalletService } from '@/modules/synastry/services/synastry-wallet.service';
import { SYNASTRY_SUBSCRIPTION_SYNC_CRON } from '@/modules/synastry/constants';

/**
 * HIGH-21 — page the Subscription scan instead of loading the whole table in
 * one `find({})`. Batches are ordered by `id ASC` and cursor-paginated on the
 * last id of the previous batch.
 */
const SYNC_BATCH_SIZE = 500;

/**
 * HIGH-23 — fixed advisory-lock key that serializes this task across API
 * replicas, same pattern as `OutboxRelayTask`. Only one replica syncs at a
 * time; the rest block on `pg_advisory_xact_lock` until the winner commits.
 * Transactional, so a crashed run can never strand the lock.
 */
const SYNASTRY_SYNC_LOCK_KEY = 'synastry-subscription-sync:single-flight';

/**
 * Every 6h, reconciles each user's synastry wallet pool + content lock with
 * their subscription state (F11 entitlement sync):
 *
 *   - Active/trialing subscription → ensure content is unlocked (repurchase
 *     after a gap). Never grants turns based on elapsed time.
 *   - Expired/canceled subscription → drop lock (content locked + profiles
 *     locked, newest-created first).
 *
 * Runs ONLY in the Schedule process (AppScheduleModule). `SynastryWalletService`
 * is injected with `@Optional()` entitlement, so the tier-dependent
 * `profileCapOk` is never called here — only topup/lock/unlock.
 *
 * HIGH-21 / HIGH-23: the scan is cursor-paginated by `id` (`SYNC_BATCH_SIZE`
 * per page) with the Plan lookup preloaded once per batch (no N+1), and the
 * whole tick is serialized across replicas with a transactional advisory
 * lock (`SYNASTRY_SYNC_LOCK_KEY`), the same pattern as `OutboxRelayTask`.
 */
@Injectable()
export class SynastrySubscriptionSyncTask {
  constructor(
    @InjectPinoLogger(SynastrySubscriptionSyncTask.name)
    private readonly logger: PinoLogger,
    private readonly em: EntityManager,
    private readonly wallet: SynastryWalletService,
  ) {}

  @Cron(SYNASTRY_SUBSCRIPTION_SYNC_CRON)
  async handleSync(): Promise<void> {
    const em = this.em.fork();
    await em.transactional(async (tx) => {
      // Single-flight across replicas (HIGH-23). Transactional xact lock
      // auto-releases on commit/rollback, so a crashed run can't strand it.
      const [lockA, lockB] = advisoryLockKeys(SYNASTRY_SYNC_LOCK_KEY);
      await tx
        .getConnection()
        .execute(
          'select pg_advisory_xact_lock(?, ?)',
          [lockA, lockB],
          'all',
          tx.getTransactionContext(),
        );

      let cursor: string | undefined;
      let processed = 0;
      for (;;) {
        // Bounded, cursor-paginated batch (HIGH-21) — never loads the whole
        // table in one query.
        const subs = await tx.find(
          Subscription,
          cursor ? { id: { $gt: cursor } } : {},
          { limit: SYNC_BATCH_SIZE, orderBy: { id: 'ASC' } },
        );
        if (subs.length === 0) break;

        for (const sub of subs) {
          // Permanent account deletion clears the legacy subscription owner;
          // the canonical lineage is retained, but there is no wallet to sync.
          if (!sub.userId) continue;

          const lineageId = this.lineageId(sub.lineageId);

          if (
            sub.status === SubscriptionStatus.ACTIVE ||
            sub.status === SubscriptionStatus.TRIALING
          ) {
            // Repurchase / still-active → unlock content (idempotent); grants
            // the paid cap only once per lineage (C2 — see
            // SynastryWalletService.applyRepurchaseUnlock).
            await this.wallet.applyRepurchaseUnlock(sub.userId, lineageId);

            // Renewal grants belong exclusively to verified Store snapshots.
            // Elapsed time and active subscription status are not purchase proof.
          } else if (
            sub.status === SubscriptionStatus.EXPIRED ||
            sub.status === SubscriptionStatus.CANCELED
          ) {
            await this.wallet.applyDropLock(sub.userId);
          }
        }

        processed += subs.length;
        cursor = subs[subs.length - 1].id;
      }

      if (processed > 0) {
        this.logger.debug(
          `Synastry subscription sync processed ${processed} row(s)`,
        );
      }
    });
  }

  /** Narrows the `Entity | string` FK union `mapToPk` leaves on a relation. */
  private lineageId(lineageId: Subscription['lineageId']): string | undefined {
    return typeof lineageId === 'string' ? lineageId : lineageId?.id;
  }
}
