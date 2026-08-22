import { Injectable } from '@nestjs/common';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import { Cron } from '@nestjs/schedule';
import { EntityManager } from '@mikro-orm/postgresql';

import { Subscription } from '@/modules/payment/entities/subscription.entity';
import { SubscriptionStatus } from '@/modules/payment/enums';
import { Plan } from '@/modules/payment/entities/plan.entity';

import { SynastryWalletService } from '@/modules/synastry/services/synastry-wallet.service';
import { SYNASTRY_SUBSCRIPTION_SYNC_CRON } from '@/modules/synastry/constants';

const MS_PER_YEAR = 365 * 24 * 60 * 60 * 1000;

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
      const subs = await tx.find(Subscription, {});
      for (const sub of subs) {
        const plan = await tx.findOne(Plan, { id: sub.planId });
        const isYearly = this.isYearlyPlan(plan);

        if (
          sub.status === SubscriptionStatus.ACTIVE ||
          sub.status === SubscriptionStatus.TRIALING
        ) {
          // Repurchase / still-active → unlock content (idempotent).
          await this.wallet.applyRepurchaseUnlock(sub.userId);

          if (isYearly) {
            const w = await this.wallet.ensureWallet(sub.userId);
            const last = w.lastTopupAt;
            if (!last || Date.now() - last.getTime() >= MS_PER_YEAR) {
              await this.wallet.applyYearlyTopup(sub.userId);
            }
          }
        } else if (
          sub.status === SubscriptionStatus.EXPIRED ||
          sub.status === SubscriptionStatus.CANCELED
        ) {
          await this.wallet.applyDropLock(sub.userId);
        }
      }
    });
  }

  /** A plan is yearly when its yearly price is set and cheaper than 12× monthly. */
  private isYearlyPlan(plan?: Plan | null): boolean {
    if (!plan) return false;
    return plan.priceYearly > 0 && plan.priceMonthly * 12 > plan.priceYearly;
  }
}
