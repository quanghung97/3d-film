import { Injectable, Inject } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import type {
  EntitlementReader,
  EntitlementTier,
} from '@common/security/entitlement-reader';
import type { AppConfig } from '@/config/app.config';
import { Subscription } from '../entities/subscription.entity';
import { Plan } from '../entities/plan.entity';
import { isSubscriptionActive } from './subscription-status.util';

/** Catalog convention: the `Plan.slug` that marks the lifetime tier. */
const LIFETIME_PLAN_SLUG = 'lifetime';

// Short-lived per-user premium cache. Keeps the hot entitlement read off the DB
// without stale-premium risk: webhook/purchase handlers call invalidate() after
// any change, and the TTL bounds how long a miss can survive.
const PREMIUM_CACHE_TTL_MS = 15 * 1000;
// PERF-3: bound the in-memory cache so it cannot grow without limit as the user
// base grows. When over capacity we evict the least-recently-inserted entry
// (JS Map iteration order == insertion order).
const PREMIUM_CACHE_MAX = 5000;

@Injectable()
export class EntitlementService implements EntitlementReader {
  private readonly cache = new Map<
    string,
    { value: boolean; expiresAt: number }
  >();

  constructor(
    private readonly em: EntityManager,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
  ) {}

  async isPremium(userId: string): Promise<boolean> {
    const cached = this.cache.get(userId);
    if (cached && cached.expiresAt > Date.now()) {
      return cached.value;
    }
    const value = (await this.resolveActiveSubscription(userId)) !== null;
    this.setCache(userId, value);
    return value;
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

  async invalidate(userId?: string): Promise<void> {
    if (userId) {
      this.cache.delete(userId);
    } else {
      this.cache.clear();
    }
  }

  private setCache(userId: string, value: boolean): void {
    this.cache.set(userId, {
      value,
      expiresAt: Date.now() + PREMIUM_CACHE_TTL_MS,
    });
    if (this.cache.size > PREMIUM_CACHE_MAX) {
      const oldest = this.cache.keys().next().value;
      if (oldest !== undefined) this.cache.delete(oldest);
    }
  }

  /**
   * The user's currently-active subscription (active/trialing, or past_due
   * within the configured grace period), or `null` if none. Extracted so
   * `isPremium`/`getTier` share one DB query + status/grace evaluation.
   *
   * BEH-3: evaluate ALL of the user's subscriptions, not just the one with the
   * MAX currentPeriodEnd. A user may hold a CANCELED-but-still-paid (or
   * PAST_DUE-in-grace) row whose currentPeriodEnd is earlier than an expired
   * row's; picking MAX would wrongly deny premium. Return the first row that is
   * active per the shared predicate (or null).
   */
  private async resolveActiveSubscription(
    userId: string,
  ): Promise<Subscription | null> {
    const now = new Date();

    const subs = await this.em.find(Subscription, { userId });
    return (
      subs.find((sub) =>
        isSubscriptionActive(sub, now, this.config.payment.gracePeriodDays),
      ) ?? null
    );
  }
}
