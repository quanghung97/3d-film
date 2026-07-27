import { Inject, Injectable, Optional } from '@nestjs/common';
import type { EntityManager } from '@mikro-orm/core';
import { AppException } from '../exceptions';
import { QUOTA_STORE, type QuotaStore } from './quota-store';
import {
  ENTITLEMENT_READER,
  type EntitlementReader,
} from '@common/security/entitlement-reader';

/**
 * QuotaService — per-(user, taskType, day) DAILY counters with a user-timezone
 * reset.
 *
 * SCOPE BOUNDARY: this service owns DAILY counter quotas only (affirmation
 * regen, story/day). The "wish active slots" quota (Free ≤3 / Premium ≤10) is
 * an ACTIVE-COUNT limit, not a daily counter — it is enforced in the wishes
 * module by counting active rows, NOT here.
 *
 * RESERVE → COMMIT / ROLLBACK CONTRACT (brainstorm §5a):
 *   1. `checkAndReserve(user, taskType)` BEFORE the expensive work (LLM call):
 *      atomically increments the daily counter and rejects if it would exceed
 *      the tier limit. A successful call has RESERVED one slot.
 *   2. Do the work inside `runAtomic(em, () => persist(...))`. The DB write and
 *      the reserved quota are tied together: the reservation already happened in
 *      step 1, and the DB write commits in step 2.
 *   3. If the work THROWS, `runAtomic` rolls the DB tx back AND the caller MUST
 *      call `rollback(user, taskType)` to release the reserved slot, so a failed
 *      generation does not consume quota.
 *
 * Reservation is the INCR; "commit" is therefore a no-op (the INCR already
 * happened), and "rollback" is the DECR. We expose `rollback` and `runAtomic`;
 * there is no separate `commit` because reserving == committing the counter.
 */

export type QuotaTaskType = 'affirmation_regen' | 'story';

interface TierLimits {
  free: number;
  premium: number;
}

// Per permission-matrix.md §3/§9: affirmation regen Free 0 / Premium 2/day;
// story Free 0 / Premium 1/day.
const QUOTA_LIMITS: Record<QuotaTaskType, TierLimits> = {
  affirmation_regen: { free: 0, premium: 2 },
  story: { free: 0, premium: 1 },
};

// Over-limit error code per taskType (08-error-catalog.md).
const OVER_LIMIT_ERROR: Record<QuotaTaskType, { code: string }> = {
  affirmation_regen: { code: 'PRAC-002' },
  story: { code: 'QUOTA-002' },
};

const SECONDS_PER_DAY = 24 * 60 * 60;

interface QuotaUser {
  userId: string;
}

@Injectable()
export class QuotaService {
  constructor(
    @Inject(QUOTA_STORE) private readonly store: QuotaStore,
    @Optional()
    @Inject(ENTITLEMENT_READER)
    private readonly entitlement: EntitlementReader | null,
  ) {}

  /**
   * Daily counter key: `quota:{userId}:{taskType}:{YYYYMMDD in user tz}`.
   * `now` is passable so the period boundary is unit-testable without monkey-
   * patching the global Date; `tz` is an IANA zone (defaults to UTC until the
   * user profile / timezone lands).
   */
  periodKey(
    userId: string,
    taskType: QuotaTaskType,
    now: Date = new Date(),
    tz = 'UTC',
  ): string {
    return `quota:${userId}:${taskType}:${this.dateInTz(now, tz)}`;
  }

  /**
   * Reserve one slot for `taskType`. Increments first, then checks against the
   * tier limit; if the reservation would exceed the limit it releases (DECR) the
   * slot and throws the catalog error, leaving the counter net-unchanged. On
   * success refreshes the key TTL so it expires at end-of-day.
   */
  async checkAndReserve(
    user: QuotaUser,
    taskType: QuotaTaskType,
    now: Date = new Date(),
    tz = 'UTC',
  ): Promise<void> {
    const limit = await this.limitFor(user, taskType);
    const key = this.periodKey(user.userId, taskType, now, tz);

    const reserved = await this.store.incr(key);

    if (reserved > limit) {
      // Release the slot we just took so a rejected reservation leaves no trace.
      await this.store.decr(key);
      throw new AppException(OVER_LIMIT_ERROR[taskType].code, 429);
    }

    await this.store.expire(key, this.secondsUntilEndOfDay(now, tz));
  }

  /** Release a previously reserved slot (call when the wrapped work fails). */
  async rollback(
    user: QuotaUser,
    taskType: QuotaTaskType,
    now: Date = new Date(),
    tz = 'UTC',
  ): Promise<void> {
    const key = this.periodKey(user.userId, taskType, now, tz);
    await this.store.decr(key);
  }

  /**
   * Run `work` inside a single DB transaction. The caller reserves quota first
   * (`checkAndReserve`), then persists the result here; if `work` throws, the tx
   * rolls back and the caller releases the reservation (`rollback`).
   */
  async runAtomic<T>(em: EntityManager, work: () => Promise<T>): Promise<T> {
    return em.transactional(async () => work());
  }

  private async limitFor(
    user: QuotaUser,
    taskType: QuotaTaskType,
  ): Promise<number> {
    const limits = QUOTA_LIMITS[taskType];
    if (!this.entitlement) return limits.free;
    const premium = await this.entitlement.isPremium(user.userId);
    return premium ? limits.premium : limits.free;
  }

  // YYYYMMDD for `now` rendered in IANA `tz`.
  private dateInTz(now: Date, tz: string): string {
    const parts = new Intl.DateTimeFormat('en-CA', {
      timeZone: tz,
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
    }).format(now); // en-CA → "YYYY-MM-DD"
    return parts.replace(/-/g, '');
  }

  // Seconds remaining until midnight in `tz` (TTL so the key clears on reset).
  private secondsUntilEndOfDay(now: Date, tz: string): number {
    const secondsIntoDay = this.secondsIntoDay(now, tz);
    return Math.max(1, SECONDS_PER_DAY - secondsIntoDay);
  }

  private secondsIntoDay(now: Date, tz: string): number {
    const parts = new Intl.DateTimeFormat('en-GB', {
      timeZone: tz,
      hour: '2-digit',
      minute: '2-digit',
      second: '2-digit',
      hour12: false,
    }).formatToParts(now);
    const get = (type: string) =>
      Number(parts.find((p) => p.type === type)?.value ?? '0');
    return get('hour') * 3600 + get('minute') * 60 + get('second');
  }
}
