import { Injectable, Inject } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import type {
  EntitlementReader,
  EntitlementTier,
} from '@common/security/entitlement-reader';
import type { AppConfig } from '@/config/app.config';
import { Subscription } from '../entities/subscription.entity';
import { Plan } from '../entities/plan.entity';
import { SubscriptionStatus } from '../enums';

/** Catalog convention: the `Plan.slug` that marks the lifetime tier. */
const LIFETIME_PLAN_SLUG = 'lifetime';

@Injectable()
export class EntitlementService implements EntitlementReader {
  constructor(
    private readonly em: EntityManager,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
  ) {}

  async isPremium(userId: string): Promise<boolean> {
    return (await this.resolveActiveSubscription(userId)) !== null;
  }

  /**
   * `free` (no active/in-grace subscription), `pro` (an active/in-grace
   * subscription whose plan isn't the lifetime slug), or `lifetime` (an
   * active/in-grace subscription on the `Plan.slug === 'lifetime'` row).
   * Fails safe to `pro` when the subscription's `Plan` row is missing —
   * a dangling `planId` shouldn't silently downgrade an otherwise-active
   * subscriber to `free`.
   */
  async getTier(userId: string): Promise<EntitlementTier> {
    const sub = await this.resolveActiveSubscription(userId);
    if (!sub) return 'free';

    const plan = await this.em.findOne(Plan, { id: sub.planId });
    if (!plan) return 'pro';
    return plan.slug === LIFETIME_PLAN_SLUG ? 'lifetime' : 'pro';
  }

  async invalidate(_userId: string): Promise<void> {
    // no-op: cache removed; DB is queried directly on every call
  }

  /**
   * The user's currently-active subscription (active/trialing, or past_due
   * within the configured grace period), or `null` if none. Extracted so
   * `isPremium`/`getTier` share one DB query + status/grace evaluation.
   */
  private async resolveActiveSubscription(
    userId: string,
  ): Promise<Subscription | null> {
    const now = new Date();

    const sub = await this.em.findOne(
      Subscription,
      {
        userId,
        currentPeriodEnd: { $gt: now },
      },
      { orderBy: { currentPeriodEnd: 'DESC' } },
    );

    if (!sub) return null;

    // Active or trialing → premium
    if (
      sub.status === SubscriptionStatus.ACTIVE ||
      sub.status === SubscriptionStatus.TRIALING
    ) {
      return sub;
    }

    // Past_due within grace period → still premium
    if (sub.status === SubscriptionStatus.PAST_DUE) {
      const graceEnd = new Date(
        sub.updatedAt.getTime() +
          this.config.payment.gracePeriodDays * 24 * 60 * 60 * 1000,
      );
      if (graceEnd > now) return sub;
    }

    return null;
  }
}
