import { Inject, Injectable, Optional } from '@nestjs/common';
// Value import, not `import type`: it is used as a DI token at runtime below,
// and a type-only import is erased, leaving `EntityManager is not defined`.
// @mikro-orm/postgresql is the token the rest of the codebase injects.
import { EntityManager } from '@mikro-orm/postgresql';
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
import type { AppConfig } from '@/config/app.config';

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

/**
 * Which identity a task type's counter is scoped to (entitlement-quota-
 * ownership design doc §3, "The classification"):
 *
 * - `'entitlement'` — the allowance exists BECAUSE OF the subscription. The
 *   counter must key on the entitling `subscription_lineages.id`
 *   (entitlementId), not on `userId`, so it survives "delete account ->
 *   register a different identity -> restore the same purchase" instead of
 *   resetting.
 * - `'user'` — the allowance would exist for a Free account too, or it is a
 *   safety/security counter. Keys on the user subject exactly as before.
 *
 * All four current task types are Pro-only benefits, so all four map to
 * `'entitlement'` today; the union exists so a future Free-tier daily/
 * monthly counter can opt out.
 */
const QUOTA_OWNER: Record<QuotaTaskType, 'user' | 'entitlement'> = {
  affirmation_regen: 'entitlement',
  story: 'entitlement',
  'rectification-monthly': 'entitlement',
  'conversation-daily': 'entitlement',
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
  // TODO(quota): restore { free: 1, premium: 3 } before release. These are
  // temporarily raised so manual testing is not blocked by the daily cap;
  // permission-matrix row 12 (Free 1/day, Pro 3/day, Lifetime 10/day) is the
  // real contract, and this line is the only thing contradicting it.
  'conversation-daily': { free: 200, premium: 500 },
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

// Outside production, `rectification-monthly` resets every 5 minutes instead of
// every month, so a re-rectification can be exercised in one sitting rather
// than by waiting for the month to turn over. Deliberately scoped to this one
// task type — the daily counters are already cheap to re-test — and gated on
// `nodeEnv`, which is only ever bound through real DI, so a service built
// without a config (unit specs, non-API processes) keeps production cadence.
const DEV_PERIOD_TASK_TYPES: readonly QuotaTaskType[] = [
  'rectification-monthly',
];
const DEV_PERIOD_SECONDS = 5 * 60;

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
    @Inject(QUOTA_STORE)
    private readonly store: QuotaStore,

    @Inject(ENTITLEMENT_READER)
    private readonly entitlement: EntitlementReader,

    // Task 3 (quota:{quotaSubjectId}:... key format, database reference M2):
    // resolves `userId` -> `quotaSubjectId`. Optional-in-practice only for
    // the handful of pre-existing unit tests that instantiate this service
    // directly with 2 args — real DI (QuotaModule) always supplies both.
    //
    // @Optional() + explicit @Inject() are BOTH required: a `?` parameter makes
    // TypeScript emit `Object` as the design:type, so Nest cannot infer the
    // token and every process fails to boot with "argument Function at index
    // [2] is not available". Naming the token restores resolution.
    @Optional()
    @Inject(EntityManager)
    private readonly em?: EntityManager,

    @Optional()
    @Inject('APP_CONFIG')
    private readonly config?: AppConfig,
  ) {}

  /**
   * Counter key: `quota:{userId}:{taskType}:{period bucket in user tz}` — the
   * bucket is `YYYYMMDD` for a `daily` task type, `YYYYMM` for a `monthly`
   * one (see `QUOTA_PERIOD`), or a 5-minute epoch bucket when the dev period
   * applies (see `DEV_PERIOD_TASK_TYPES`). `now` is passable so the period
   * boundary is unit-testable without monkey-patching the global Date; `tz` is
   * an IANA zone (defaults to UTC until the user profile / timezone lands).
   */
  periodKey(
    userId: string,
    taskType: QuotaTaskType,
    now: Date = new Date(),
    tz = 'UTC',
  ): string {
    const bucket = this.devPeriodApplies(taskType)
      ? `dev${Math.floor(now.getTime() / 1000 / DEV_PERIOD_SECONDS)}`
      : QUOTA_PERIOD[taskType] === 'monthly'
        ? this.monthInTz(now, tz)
        : this.dateInTz(now, tz);
    return `quota:${userId}:${taskType}:${bucket}`;
  }

  /**
   * The instant the current period's counter resets, i.e. the first moment
   * `taskType` is available again after being spent. Derived from the same
   * seconds-remaining the TTL uses, so what a client is told never disagrees
   * with when the key actually clears.
   */
  resetsAt(taskType: QuotaTaskType, now: Date = new Date(), tz = 'UTC'): Date {
    return new Date(
      now.getTime() + this.secondsUntilReset(taskType, now, tz) * 1000,
    );
  }

  /** Whether the shortened dev period replaces `taskType`'s real cadence. */
  private devPeriodApplies(taskType: QuotaTaskType): boolean {
    return (
      DEV_PERIOD_TASK_TYPES.includes(taskType) &&
      !!this.config &&
      this.config.nodeEnv !== 'production'
    );
  }

  /** Seconds until the current period bucket for `taskType` expires. */
  private secondsUntilReset(
    taskType: QuotaTaskType,
    now: Date,
    tz: string,
  ): number {
    if (this.devPeriodApplies(taskType)) {
      const intoPeriod = Math.floor(now.getTime() / 1000) % DEV_PERIOD_SECONDS;
      return DEV_PERIOD_SECONDS - intoPeriod;
    }
    return QUOTA_PERIOD[taskType] === 'monthly'
      ? this.secondsUntilEndOfMonth(now, tz)
      : this.secondsUntilEndOfDay(now, tz);
  }

  private subjectKeysEnabled(): boolean {
    return Boolean(this.config?.quota?.subjectKeysEnabled);
  }

  /**
   * The user's `quota_subject_id`, or null. Raw SQL, not the ORM: `common/
   * quota` must not import the `users` module's entity (would invert the
   * common → module dependency direction). One column, parameterized.
   */
  private async lookupSubjectId(
    userId: string,
    transaction?: QuotaTransaction,
  ): Promise<string | null> {
    const em = transaction ?? this.em;
    if (!em) return null;
    const sql = 'select quota_subject_id from users where id = ?';

    // The two EntityManager flavours declare `execute` with incompatible
    // overload sets, so the union has no callable signature — tsc rejects it
    // even though either branch alone is fine. Narrow to one shape here; the
    // explicit row type keeps the result from widening to `any`.
    type Row = { quota_subject_id: string | null };
    const connection = em.getConnection() as {
      execute(
        query: string,
        params?: unknown[],
        method?: 'all' | 'get' | 'run',
        ctx?: unknown,
      ): Promise<Row[]>;
    };

    const rows: Row[] = transaction
      ? await connection.execute(
          sql,
          [userId],
          'all',
          transaction.getTransactionContext(),
        )
      : await connection.execute(sql, [userId]);
    return rows[0]?.quota_subject_id ?? null;
  }

  /**
   * The id of the `subscription_lineages` row this user currently owns, or
   * null if they own none (a Free user, or an account whose lineage was
   * detached by deletion/never claimed one). Raw SQL, not the ORM, for the
   * same reason as `lookupSubjectId`: `common/quota` must not import
   * `payment` module entities (would invert the common -> module dependency
   * direction).
   *
   * Deliberately does NOT filter on `subscriptions.is_entitling`: this
   * resolves WHICH counter row a reservation lands in, not WHETHER the user
   * is authorized to reserve at all — `limitFor` (via
   * `EntitlementReader.getTier`) is the authorization check, and every
   * entitlement-scoped task type has a Free limit of 0, so a non-entitled
   * caller is rejected in `reserveSlot` before this is ever reached. Adding
   * an `is_entitling` join would also fragment one lineage's counter across
   * a transient entitlement lapse (grace period, billing retry) even though
   * the same purchase stays owned throughout — ownership, not current
   * entitlement status, is the stable identity this key needs.
   *
   * Tie-break `order by id` ascending, `limit 1`: deterministic if an
   * account somehow owns two lineages (design doc §3, "Worked example").
   */
  private async lookupEntitlementSubjectId(
    userId: string,
    transaction?: QuotaTransaction,
  ): Promise<string | null> {
    const em = transaction ?? this.em;
    if (!em) return null;
    const sql =
      'select id from subscription_lineages where current_owner_user_id = ? order by id limit 1';

    // See the identical narrowing comment in `lookupSubjectId` — the two
    // EntityManager flavours' `execute` overload sets don't unify.
    type Row = { id: string };
    const connection = em.getConnection() as {
      execute(
        query: string,
        params?: unknown[],
        method?: 'all' | 'get' | 'run',
        ctx?: unknown,
      ): Promise<Row[]>;
    };

    const rows: Row[] = transaction
      ? await connection.execute(
          sql,
          [userId],
          'all',
          transaction.getTransactionContext(),
        )
      : await connection.execute(sql, [userId]);
    return rows[0]?.id ?? null;
  }

  /**
   * The key a WRITE (incr/decr) targets.
   *
   * Entitlement-scoped task types (`QUOTA_OWNER`) resolve the owned lineage
   * first, UNCONDITIONALLY — independent of `QUOTA_SUBJECT_KEYS_ENABLED`.
   * That flag governs only the pre-existing user-subject migration path
   * (legacy `userId` key -> `quota_subject_id` key); entitlement keying is a
   * new, correct-by-construction path, not a migration of those keys, so it
   * does not need the flag (design doc §"Implementation order", the
   * recommended option). When the caller owns no lineage (a Free user
   * consuming a Free allowance), it falls through to that existing
   * user-subject behavior unchanged.
   */
  private async writeKey(
    userId: string,
    taskType: QuotaTaskType,
    now: Date,
    tz: string,
    transaction?: QuotaTransaction,
  ): Promise<string> {
    if (QUOTA_OWNER[taskType] === 'entitlement') {
      const lineageId = await this.lookupEntitlementSubjectId(
        userId,
        transaction,
      );
      if (lineageId) return this.periodKey(lineageId, taskType, now, tz);
    }
    if (!this.subjectKeysEnabled())
      return this.periodKey(userId, taskType, now, tz);
    const subjectId = await this.lookupSubjectId(userId, transaction);
    return this.periodKey(subjectId ?? userId, taskType, now, tz);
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

    const key = await this.writeKey(
      user.userId,
      taskType,
      now,
      tz,
      transaction,
    );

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

    const ttl = this.secondsUntilReset(taskType, now, tz);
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
    const key = await this.writeKey(user.userId, taskType, now, tz);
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
    const legacyKey = this.periodKey(user.userId, taskType, now, tz);

    let used: number;
    if (QUOTA_OWNER[taskType] === 'entitlement') {
      // Mirror `writeKey`: resolve the owned lineage first, unconditionally,
      // so a read never diverges from where the write landed.
      const lineageId = await this.lookupEntitlementSubjectId(user.userId);
      if (lineageId) {
        used = await this.store.get(
          this.periodKey(lineageId, taskType, now, tz),
        );
        return { remaining: Math.max(0, limit - used), limit };
      }
    }

    if (this.subjectKeysEnabled()) {
      // Dual-read (database reference M2): the subject key first, falling
      // back to the legacy user key — writes only ever go to the subject
      // key, so pre-migration usage can still live under the legacy key.
      const subjectId = await this.lookupSubjectId(user.userId);
      used = subjectId
        ? await this.store.get(this.periodKey(subjectId, taskType, now, tz))
        : 0;
      if (used === 0) used = await this.store.get(legacyKey);
    } else {
      used = await this.store.get(legacyKey);
    }

    return { remaining: Math.max(0, limit - used), limit };
  }

  private async limitFor(
    user: QuotaUser,
    taskType: QuotaTaskType,
  ): Promise<number> {
    const limits = QUOTA_LIMITS[taskType];

    // An unbound reader means we cannot prove the caller is entitled, so the
    // free allowance is the only safe answer — never the premium one. Tests
    // and non-API processes construct this service without a reader; the
    // guard was lost when this method moved from `isPremium` to `getTier`.
    if (!this.entitlement) return limits.free;

    const tier: EntitlementTier = await this.entitlement.getTier(user.userId);

    return tier === 'free' ? limits.free : limits.premium;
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
