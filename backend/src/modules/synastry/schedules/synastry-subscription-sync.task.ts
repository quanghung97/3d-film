import { Injectable } from '@nestjs/common';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import { Cron } from '@nestjs/schedule';
import { EntityManager } from '@mikro-orm/postgresql';

import { advisoryLockKeys } from '@common/sqs/helpers';

import { Subscription } from '@/modules/payment/entities/subscription.entity';
import { SubscriptionStatus } from '@/modules/payment/enums';
import { Plan } from '@/modules/payment/entities/plan.entity';

import { SynastryWalletService } from '@/modules/synastry/services/synastry-wallet.service';
import { SYNASTRY_SUBSCRIPTION_SYNC_CRON } from '@/modules/synastry/constants';

/**
 * Catalog convention (matches `LIFETIME_PLAN_SLUG` in EntitlementService): the
 * `Plan.slug` that marks the yearly-billed plan.
 */
const YEARLY_PLAN_SLUG = 'yearly';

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
 *     after a gap); if the plan is yearly and the yearly anniversary has passed
 *     since `last_topup_at`, grant the +4 uncapped top-up.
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

        // Preload every Plan referenced in this batch in ONE query instead
        // of one findOne() per subscription (HIGH-21 — was N+1).
        const planIds = [...new Set(subs.map((s) => s.planId))];
        const plans = await tx.find(Plan, { id: { $in: planIds } });
        const planById = new Map(plans.map((p) => [p.id, p]));

        for (const sub of subs) {
          // Permanent account deletion clears the legacy subscription owner;
          // the canonical lineage is retained, but there is no wallet to sync.
          if (!sub.userId) continue;

          const isYearly = this.isYearlyPlan(planById.get(sub.planId));
          const lineageId = this.lineageId(sub.lineageId);

          if (
            sub.status === SubscriptionStatus.ACTIVE ||
            sub.status === SubscriptionStatus.TRIALING
          ) {
            // Repurchase / still-active → unlock content (idempotent); grants
            // the paid cap only once per lineage (C2 — see
            // SynastryWalletService.applyRepurchaseUnlock).
            await this.wallet.applyRepurchaseUnlock(sub.userId, lineageId);

            if (isYearly) {
              // Gated inside applyYearlyTopup on the balance's OWN
              // last_topup_at (per-lineage, C2) — no wallet pre-check needed.
              await this.wallet.applyYearlyTopup(sub.userId, lineageId);
            }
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

  /**
   * A plan is yearly by catalog identity (`slug`), not by a price heuristic
   * (HIGH-18 — comparing `priceYearly` vs. `priceMonthly * 12` misclassifies a
   * yearly plan whenever a promo prices it at or above 12× the monthly price,
   * silently applying the wrong top-up cadence to that subscriber).
   */
  private isYearlyPlan(plan?: Plan | null): boolean {
    return plan?.slug === YEARLY_PLAN_SLUG;
  }

  /** Narrows the `Entity | string` FK union `mapToPk` leaves on a relation. */
  private lineageId(lineageId: Subscription['lineageId']): string | undefined {
    return typeof lineageId === 'string' ? lineageId : lineageId?.id;
  }
}
