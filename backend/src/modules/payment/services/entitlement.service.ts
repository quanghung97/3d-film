import { Injectable, Inject, Optional } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import type {
  EntitlementReader,
  EntitlementTier,
} from '@common/security/entitlement-reader';
import type { AppConfig } from '@/config/app.config';
import { Subscription } from '../entities/subscription.entity';
import { Plan } from '../entities/plan.entity';
import { isSubscriptionActive } from './subscription-status.util';
import { LIFETIME_PLAN_SLUG } from '../constants';
import { PaymentStateService } from './payment-state.service';

// Short-lived per-user cache of the resolved active-subscription lookup.
// Keeps the hot entitlement read (QuotaService.limitFor / SynastryWalletService
// tier checks, both called on every quota-gated request) off the DB without
// stale-premium risk: webhook/purchase handlers call invalidate() after any
// change, and the TTL bounds how long a miss can survive.
const PREMIUM_CACHE_TTL_MS = 15 * 1000;
// PERF-3: bound the in-memory cache so it cannot grow without limit as the user
// base grows. When over capacity we evict the least-recently-inserted entry
// (JS Map iteration order == insertion order).
const PREMIUM_CACHE_MAX = 5000;

/**
 * HIGH-22: one cache entry per user, shared by `isPremium`/`getTier`. `sub` is
 * resolved (and cached) on first access within the TTL window; `tier` is
 * filled in lazily the first time `getTier` needs it, so a bare `isPremium`
 * check never pays for the extra `Plan` lookup, but a `getTier` call right
 * after (or before) an `isPremium` call for the same user reuses the same
 * cached subscription instead of re-querying it.
 */
interface CacheEntry {
  sub: Subscription | null;
  tier?: EntitlementTier;
  expiresAt: number;
}

@Injectable()
export class EntitlementService implements EntitlementReader {
  private readonly cache = new Map<string, CacheEntry>();

  constructor(
    private readonly em: EntityManager,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
    @Optional() private readonly paymentState?: PaymentStateService,
  ) {}

  async isPremium(userId: string): Promise<boolean> {
    const entry = await this.getCachedEntry(userId);
    return entry.tier === 'pro' || entry.sub !== null;
  }

  /**
   * `free` (no active/in-grace subscription), `pro` (an active/in-grace
   * subscription whose plan isn't the lifetime slug), or `lifetime` (an
   * active/in-grace subscription on the `Plan.slug === 'lifetime'` row).
   * Fails safe to `pro` when the subscription's `Plan` row is missing —
   * a dangling `planId` shouldn't silently downgrade an otherwise-active
   * subscriber to `free`.
   *
   * HIGH-22: shares the same 15s cache entry as `isPremium` (via
   * `getCachedEntry`) instead of re-running the subscription scan on every
   * call — `QuotaService.limitFor()` and `SynastryWalletService.tier()` both
   * call this on every quota-gated request. The resolved tier itself is also
   * cached on the entry, so a repeat `getTier` within the TTL costs zero DB
   * round trips.
   */
  async getTier(userId: string): Promise<EntitlementTier> {
    const entry = await this.getCachedEntry(userId);
    if (entry.tier !== undefined) return entry.tier;

    entry.tier = await this.resolveTier(entry.sub);
    return entry.tier;
  }

  async invalidate(userId?: string): Promise<void> {
    if (userId) {
      this.cache.delete(userId);
    } else {
      this.cache.clear();
    }
  }

  private async resolveTier(
    sub: Subscription | null,
  ): Promise<EntitlementTier> {
    if (!sub) return 'free';

    const [plan] = await this.em.find(Plan, { id: sub.planId });
    if (!plan) return 'pro';
    return plan.slug === LIFETIME_PLAN_SLUG ? 'lifetime' : 'pro';
  }

  private async getCachedEntry(userId: string): Promise<CacheEntry> {
    const cached = this.cache.get(userId);
    if (cached && cached.expiresAt > Date.now()) {
      return cached;
    }

    const canonicalState = this.paymentState
      ? await this.paymentState.getSnapshot(userId)
      : undefined;
    const entry = canonicalState?.subscription
      ? {
          sub: null,
          tier: canonicalState.entitlement.plan,
          expiresAt: Date.now() + PREMIUM_CACHE_TTL_MS,
        }
      : {
          sub: await this.resolveActiveSubscription(userId),
          expiresAt: Date.now() + PREMIUM_CACHE_TTL_MS,
        };
    this.cache.set(userId, entry);
    if (this.cache.size > PREMIUM_CACHE_MAX) {
      const oldest = this.cache.keys().next().value;
      if (oldest !== undefined) this.cache.delete(oldest);
    }
    return entry;
  }

  /**
   * The user's currently-active subscription (active/trialing, or past_due
   * within the configured grace period), or `null` if none.
   *
   * HIGH-28: this is now the single canonical "current subscription" selector
   * — `SubscriptionService.getActiveSubscription()` and
   * `EntitlementTicketService.mintTicket()` call this instead of each
   * re-implementing their own selection query, so all three call sites always
   * agree on which subscription is "the" active one. Uncached (always fresh) —
   * only `isPremium`/`getTier` wrap it with the TTL cache above, since those
   * are the true hot paths; a subscription-detail view or a ticket mint isn't.
   *
   * BEH-3: evaluate ALL of the user's subscriptions, not just the one with the
   * MAX currentPeriodEnd. A user may hold a CANCELED-but-still-paid (or
   * PAST_DUE-in-grace) row whose currentPeriodEnd is earlier than an expired
   * row's; picking MAX would wrongly deny premium.
   *
   * When more than one row is simultaneously active — e.g. a user who bought
   * Lifetime while a monthly plan was still inside its paid period — the
   * `Plan.slug === 'lifetime'` row always wins, regardless of currentPeriodEnd;
   * otherwise the row with the latest currentPeriodEnd wins. Previously each
   * of the three call sites picked differently (first-match, MAX
   * currentPeriodEnd, or a separate manual sort) and none of them special-cased
   * lifetime, so a lifetime purchaser with a still-active legacy subscription
   * could be shown/priced as if they were still on the old plan.
   */
  async resolveActiveSubscription(
    userId: string,
  ): Promise<Subscription | null> {
    const now = new Date();

    const subs = await this.em.find(Subscription, { userId });
    const active = subs.filter((sub) =>
      isSubscriptionActive(sub, now, this.config.payment.gracePeriodDays),
    );
    if (active.length === 0) return null;
    if (active.length === 1) return active[0];

    const planIds = [...new Set(active.map((sub) => sub.planId))];
    const plans = await this.em.find(Plan, { id: { $in: planIds } });
    const lifetimePlanIds = new Set(
      plans.filter((p) => p.slug === LIFETIME_PLAN_SLUG).map((p) => p.id),
    );
    const lifetime = active.find((sub) => lifetimePlanIds.has(sub.planId));
    if (lifetime) return lifetime;

    // HIGH-26: currentPeriodEnd is null for a never-expiring subscription.
    // The lifetime-plan row is already handled above and returned early, so
    // this only compares non-lifetime rows — but treat a null defensively as
    // "latest" rather than crashing/losing to a real Date.
    return active.reduce((latest, sub) => {
      const subEnd = sub.currentPeriodEnd?.getTime() ?? Infinity;
      const latestEnd = latest.currentPeriodEnd?.getTime() ?? Infinity;
      return subEnd > latestEnd ? sub : latest;
    });
  }
}
