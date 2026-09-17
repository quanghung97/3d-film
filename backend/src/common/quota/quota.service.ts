import { Inject, Injectable, Optional } from '@nestjs/common';
import type { EntityManager } from '@mikro-orm/core';
import { AppException } from '../exceptions';
import {
  QUOTA_STORE,
  type QuotaStore,
  type QuotaTransaction,
} from './quota-store';
import {
  ENTITLEMENT_READER,
  type EntitlementReader,
  type EntitlementTier,
} from '@common/security/entitlement-reader';
import type { QuotaReader, QuotaRemaining } from './quota-reader';

/**
 * QuotaService — per-(user, taskType, day) DAILY counters with a user-timezone
 * reset.
 *
 * SCOPE BOUNDARY: this service owns DAILY counter quotas only (affirmation
 * regen, story/day). The "wish active slots" quota (Free ≤3 / Premium ≤10) is
 * an ACTIVE-COUNT limit, not a daily counter — it is enforced in the wishes
 * module by counting active rows, NOT here.
 *
 * RESERVE → PERSIST / ROLLBACK CONTRACT (brainstorm §5a):
 *   1. `checkAndReserve(user, taskType)` BEFORE the expensive work (LLM call):
 *      atomically increments the daily counter and rejects if it would exceed
 *      the tier limit. A successful call has RESERVED one slot.
 *   2. Persist the result. Wrap the persist/flush in try/catch — on failure,
 *      the caller MUST call `rollback(user, taskType)` to release the reserved
 *      slot, so a failed generation does not consume quota (see
 *      ConversationService.sendAsk / RectificationService for the worked pattern).
 *   3. A caller that owns a transaction can use `reserve(..., tx)` and
 *      `refund(key, tx)` so the counter write shares the same transaction as
 *      its business rows. `reserve` returns the exact period key; persist that
 *      key with the business row and pass it to `refund` rather than deriving
 *      a new key after a period boundary.
 *   4. `runAtomic(em, work)` remains an optional helper for callers whose
 *      `work` performs multiple writes that must commit-or-rollback together.
 *
 * Reservation is the INCR; "commit" is therefore a no-op (the INCR already
 * happened), and "rollback" is the DECR. We expose `rollback` (required on
 * failure) and `runAtomic` (optional multi-write helper); there is no
 * separate `commit` because reserving == committing the counter.
 */

export type QuotaTaskType =
  | 'affirmation_regen'
  | 'story'
  | 'rectification-monthly'
  | 'conversation-daily';

/** Which reset cadence a task type's counter uses (see `periodKey`/TTL). */
type QuotaPeriod = 'daily' | 'monthly';

const QUOTA_PERIOD: Record<QuotaTaskType, QuotaPeriod> = {
  affirmation_regen: 'daily',
  story: 'daily',
  'rectification-monthly': 'monthly',
  'conversation-daily': 'daily',
};

interface TierLimits {
  free: number;
  premium: number;
}

// Per permission-matrix.md §3/§9: affirmation regen Free 0 / Premium 2/day;
// story Free 0 / Premium 1/day. rectification-monthly per
// 04-database-spec.md §4.65/permission-matrix.md #8 (FR-03.6): re-rect
// (2nd+ session) Free 0 / Pro 1 per month — the first session is always free
// and is never checked against this quota (see
// RectificationService).
const QUOTA_LIMITS: Record<QuotaTaskType, TierLimits> = {
  affirmation_regen: { free: 0, premium: 2 },
  story: { free: 0, premium: 1 },
  'rectification-monthly': { free: 0, premium: 1 },
  'conversation-daily': { free: 1, premium: 3 },
};

// Over-limit error per taskType — code + HTTP status (08-error-catalog.md).
// affirmation_regen/story are 429 (rate-limit style); rectification-monthly
// is QUOTA-001/402 (paywall — permission-matrix.md #8, 08-error-catalog.md).
const OVER_LIMIT_ERROR: Record<
  QuotaTaskType,
  { code: string; status: number }
> = {
  affirmation_regen: { code: 'PRAC-002', status: 429 },
  story: { code: 'QUOTA-002', status: 429 },
  'rectification-monthly': { code: 'QUOTA-001', status: 402 },
  'conversation-daily': { code: 'QUOTA-001', status: 402 },
};

const SECONDS_PER_DAY = 24 * 60 * 60;

interface QuotaUser {
  userId: string;
}

/** Data persisted by a business row and supplied when refunding a reservation. */
export interface QuotaRefund {
  userId: string;
  taskType: QuotaTaskType;
  quotaKey: string;
  /** Caller-owned idempotency marker; the business-row state guards reuse. */
  idempotencyKey?: string;
}

@Injectable()
export class QuotaService implements QuotaReader {
  constructor(
    @Inject(QUOTA_STORE) private readonly store: QuotaStore,
    @Optional()
    @Inject(ENTITLEMENT_READER)
    private readonly entitlement: EntitlementReader | null,
  ) {}

  /**
   * Counter key: `quota:{userId}:{taskType}:{period bucket in user tz}` — the
   * bucket is `YYYYMMDD` for a `daily` task type, `YYYYMM` for a `monthly`
   * one (see `QUOTA_PERIOD`). `now` is passable so the period boundary is
   * unit-testable without monkey-patching the global Date; `tz` is an IANA
   * zone (defaults to UTC until the user profile / timezone lands).
   */
  periodKey(
    userId: string,
    taskType: QuotaTaskType,
    now: Date = new Date(),
    tz = 'UTC',
  ): string {
    const bucket =
      QUOTA_PERIOD[taskType] === 'monthly'
        ? this.monthInTz(now, tz)
        : this.dateInTz(now, tz);
    return `quota:${userId}:${taskType}:${bucket}`;
  }

  /**
   * Reserve one slot for `taskType`. Increments first, then checks against the
   * tier limit; if the reservation would exceed the limit it releases (DECR) the
   * slot and throws the catalog error, leaving the counter net-unchanged. On
   * success refreshes the key TTL so it expires at the end of the task type's
   * period (end of day for `daily`, end of month for `monthly`).
   */
  async checkAndReserve(
    user: QuotaUser,
    taskType: QuotaTaskType,
    now: Date = new Date(),
    tz = 'UTC',
  ): Promise<void> {
    await this.reserveSlot(user, taskType, undefined, now, tz);
  }

  /**
   * Reserve one slot through a caller-owned transaction and return the exact
   * quota key that was incremented. The caller must invoke this inside its
   * `em.transactional(...)` callback and persist the returned key with the
   * business row if a later refund must target this same period bucket.
   */
  async reserve(
    user: QuotaUser,
    taskType: QuotaTaskType,
    transaction: QuotaTransaction,
    now: Date = new Date(),
    tz = 'UTC',
  ): Promise<string> {
    return this.reserveSlot(user, taskType, transaction, now, tz);
  }

  /**
   * Refund a reservation by its stored key through a caller-owned
   * transaction. Idempotency belongs to the caller's business-row guard; this
   * method deliberately performs exactly one decrement for the exact key.
   */
  async refund(key: string, transaction: QuotaTransaction): Promise<void> {
    await this.store.decr(key, transaction);
  }

  /**
   * Refund the reservation represented by a persisted business-row snapshot.
   * `quotaKey` is authoritative; `userId`, `taskType`, and the optional
   * idempotency marker describe the caller's reservation and are intentionally
   * not used to derive a replacement key.
   */
  async refundByKey(
    reservation: QuotaRefund,
    transaction: QuotaTransaction,
  ): Promise<void> {
    await this.refund(reservation.quotaKey, transaction);
  }

  private async reserveSlot(
    user: QuotaUser,
    taskType: QuotaTaskType,
    transaction: QuotaTransaction | undefined,
    now: Date,
    tz: string,
  ): Promise<string> {
    const limit = await this.limitFor(user, taskType);

    // A hard limit of 0 means the tier is blocked outright (Free for every
    // quota'd task type). Reject before touching the counter so a blocked
    // request costs zero DB writes — no INCR/DECR round-trip just to refuse.
    if (limit === 0) {
      throw new AppException(OVER_LIMIT_ERROR[taskType].code, 429);
    }

    const key = this.periodKey(user.userId, taskType, now, tz);

    const reserved = transaction
      ? await this.store.incr(key, transaction)
      : await this.store.incr(key);

    if (reserved > limit) {
      // Release the slot we just took so a rejected reservation leaves no trace.
      if (transaction) {
        await this.store.decr(key, transaction);
      } else {
        await this.store.decr(key);
      }
      const { code, status } = OVER_LIMIT_ERROR[taskType];
      throw new AppException(code, status);
    }

    const ttl =
      QUOTA_PERIOD[taskType] === 'monthly'
        ? this.secondsUntilEndOfMonth(now, tz)
        : this.secondsUntilEndOfDay(now, tz);
    if (transaction) {
      await this.store.expire(key, ttl, transaction);
    } else {
      await this.store.expire(key, ttl);
    }
    return key;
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
   * OPTIONAL helper: run `work` inside a single DB transaction. Only needed
   * when `work` performs multiple writes that must commit-or-rollback
   * together — a caller reserving quota around a single-row write does not
   * need this (see the RESERVE → PERSIST / ROLLBACK CONTRACT above). The
   * caller reserves quota first (`checkAndReserve`), then persists the result
   * here; if `work` throws, the tx rolls back and the caller still releases
   * the reservation (`rollback`).
   */
  async runAtomic<T>(em: EntityManager, work: () => Promise<T>): Promise<T> {
    return em.transactional(async () => work());
  }

  /**
   * Read how many slots remain for `taskType` in the current period, for
   * display only. This never reserves, so a caller must still go through
   * `checkAndReserve`/`reserve` — the value can be stale by the time it is
   * acted on.
   *
   * The counter is clamped at zero: a reservation that raced past the limit
   * before being released would otherwise surface as a negative count.
   */
  async remaining(
    user: QuotaUser,
    taskType: QuotaTaskType,
    now: Date = new Date(),
    tz = 'UTC',
  ): Promise<QuotaRemaining> {
    const limit = await this.limitFor(user, taskType);
    const used = await this.store.get(
      this.periodKey(user.userId, taskType, now, tz),
    );

    return { remaining: Math.max(0, limit - used), limit };
  }

  private async limitFor(
    user: QuotaUser,
    taskType: QuotaTaskType,
  ): Promise<number> {
    const limits = QUOTA_LIMITS[taskType];
    if (!this.entitlement) return limits.free;
    const tier: EntitlementTier = await this.entitlement.getTier(user.userId);
    if (tier === 'free') return limits.free;
    return limits.premium;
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

  // YYYYMM for `now` rendered in IANA `tz`.
  private monthInTz(now: Date, tz: string): string {
    return this.dateInTz(now, tz).slice(0, 6);
  }

  // Seconds remaining until midnight in `tz` (TTL so the key clears on reset).
  private secondsUntilEndOfDay(now: Date, tz: string): number {
    const secondsIntoDay = this.secondsIntoDay(now, tz);
    return Math.max(1, SECONDS_PER_DAY - secondsIntoDay);
  }

  // Seconds remaining until the first moment of next month in `tz` (TTL so
  // a monthly-bucket key clears on the monthly reset).
  private secondsUntilEndOfMonth(now: Date, tz: string): number {
    const parts = new Intl.DateTimeFormat('en-CA', {
      timeZone: tz,
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
    }).formatToParts(now);
    const get = (type: string) =>
      Number(parts.find((p) => p.type === type)?.value ?? '0');
    const year = get('year');
    const month = get('month'); // 1-12

    // First moment of next month, expressed as a UTC instant of the wall-clock
    // date/time in `tz`, then compared to the wall-clock "now in tz" — both
    // sides go through the same Date-diff trick `secondsIntoDay` avoids
    // needing (no IANA-aware Date arithmetic available in plain JS), so we
    // instead compute via days-remaining-in-month + secondsUntilEndOfDay.
    const daysInMonth = new Date(Date.UTC(year, month, 0)).getUTCDate();
    const day = get('day');
    const daysRemaining = daysInMonth - day;
    return daysRemaining * SECONDS_PER_DAY + this.secondsUntilEndOfDay(now, tz);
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
    // en-GB + hour12:false can emit an hour of "24" at local midnight on some
    // Node versions, making the end-of-day TTL collapse to 1 second. Normalise to
    // "00" to mirror localHHmm() in reminder.task.ts.
    const hourPart = parts.find((p) => p.type === 'hour')?.value;
    const hour = hourPart === '24' ? '00' : (hourPart ?? '0');
    return Number(hour) * 3600 + get('minute') * 60 + get('second');
  }
}
