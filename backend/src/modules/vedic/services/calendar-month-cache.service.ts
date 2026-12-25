import { createHash, randomUUID } from 'node:crypto';
import { Inject, Injectable } from '@nestjs/common';
import { EntityManager, LockMode } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import type { PersonalizedCalendarResponse } from 'public-vedic-sdk';

import { AppException } from '@common/exceptions';
import { advisoryLockKeys, sleep } from '@common/sqs/helpers';
import type { AppConfig } from '@/config/app.config';
import { AccountDeletionState } from '@/modules/account-deletion/enums';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';
import { User } from '@/modules/users/entities/user.entity';
import type { PersonalizedCalendarDto } from '../dto';
import { CalendarMonthCache } from '../entities/calendar-month-cache.entity';
import type { CalendarCacheContext, CalendarMonthRequest } from '../interfaces';
import { VedicGrpcClient } from './vedic-grpc-client.service';

const CORE_TIMEOUT_MS = 30_000;
const CORE_SPACING_MS = 2_000;
const FAILURE_COOLDOWN_MS = 30_000;
const REFRESH_LEASE_MS = CORE_TIMEOUT_MS + 15_000;
const CACHE_RETENTION_MS = 40 * 86_400_000;

type RefreshClaim =
  | { state: 'none' | 'discarded' }
  | { state: 'busy'; retryAfterMs: number }
  | {
      state: 'claimed';
      id: string;
      token: string;
      request: CalendarMonthRequest;
      attempts: number;
    };

@Injectable()
export class CalendarMonthCacheService {
  constructor(
    private readonly em: EntityManager,
    private readonly vedic: VedicGrpcClient,
    private readonly identity: CustomerChartResolverService,
    @InjectPinoLogger(CalendarMonthCacheService.name)
    private readonly logger: PinoLogger,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
  ) {}

  /** Preserve the API's range response while sharing complete-month snapshots. */
  async getRange(
    userId: string,
    dto: PersonalizedCalendarDto,
  ): Promise<PersonalizedCalendarResponse> {
    const months = this.rangeMonths(dto.from, dto.to);
    let healed = false;
    let context: CalendarCacheContext;
    try {
      context = await this.context(userId, dto);
    } catch (error) {
      if (!(error instanceof AppException) || error.code !== 'RES-001')
        throw error;
      await this.identity.getOrHeal(userId);
      context = await this.context(userId, dto);
      healed = true;
    }
    const days: PersonalizedCalendarResponse['days'] = [];
    for (const month of months) {
      let result = await this.queueMonth(context, month, new Date(), true);
      if (!result) {
        // Cache hits never make the resolver's Core customer-existence request.
        if (!healed) {
          await this.identity.getOrHeal(userId);
          context = await this.context(userId, dto);
          healed = true;
        }
        result = await this.queueMonth(context, month, new Date(), true);
        if (!result) {
          await this.refreshOne(this.key(context, month), true);
          result = await this.queueMonth(context, month, new Date(), true);
        }
      }
      if (!result) throw new AppException('AI-001', 503);
      days.push(
        ...result.days.filter(
          (day) => day.date >= dto.from && day.date <= dto.to,
        ),
      );
    }
    return { days };
  }

  /** DB only: misses are durable pending work, never a fan-out of Core calls. */
  async queueMonth(
    context: CalendarCacheContext,
    month: string,
    now = new Date(),
    foreground = false,
  ): Promise<PersonalizedCalendarResponse | null> {
    const from = `${month}-01`;
    this.assertDate(from);
    const end = new Date(`${from}T00:00:00Z`);
    end.setUTCMonth(end.getUTCMonth() + 1, 0);
    const cacheKey = this.key(context, month);
    const localMonth = new Intl.DateTimeFormat('en-CA', {
      timeZone: context.timezone,
      year: 'numeric',
      month: '2-digit',
    }).format(now);
    const priority = foreground
      ? -1
      : month === localMonth
        ? 0
        : month > localMonth
          ? 1
          : 2;
    const em = this.em.fork();
    const row = await em.findOne(
      CalendarMonthCache,
      { cacheKey, userId: context.userId },
      { fields: ['result', 'expiresAt', 'priority', 'nextAttemptAt'] },
    );
    if (row && row.expiresAt > now) {
      const pendingPriority = row.priority === -1 ? -1 : priority;
      if (!row.result && !row.nextAttemptAt)
        await em.nativeUpdate(
          CalendarMonthCache,
          { cacheKey, result: null, nextAttemptAt: null },
          { nextAttemptAt: now, priority: pendingPriority },
        );
      else if (!row.result && row.priority !== pendingPriority)
        await em.nativeUpdate(
          CalendarMonthCache,
          {
            cacheKey,
            nextAttemptAt: { $ne: null },
            ...(foreground ? {} : { priority: { $ne: -1 } }),
          },
          { priority: pendingPriority },
        );
      return row.result ?? null;
    }
    const expiresAt = new Date(
      Math.max(end.getTime(), now.getTime()) + CACHE_RETENTION_MS,
    );
    if (row) {
      await em.nativeUpdate(
        CalendarMonthCache,
        {
          cacheKey,
          expiresAt: { $lte: now },
          $or: [
            { refreshLeaseUntil: null },
            { refreshLeaseUntil: { $lte: now } },
          ],
        },
        {
          result: null,
          nextAttemptAt: now,
          attempts: 0,
          priority,
          expiresAt,
          refreshLeaseToken: null,
          refreshLeaseUntil: null,
        },
      );
    } else {
      await em.upsert(
        CalendarMonthCache,
        {
          userId: context.userId,
          cacheKey,
          request: {
            context: {
              ...context,
              sourceRevision: context.sourceRevision ?? null,
            },
            month,
            input: {
              customerId: context.customerId,
              chartId: context.chartId,
              from,
              to: end.toISOString().slice(0, 10),
              mode: context.mode,
              language: context.language,
              currentTimezone: context.timezone,
            },
          },
          result: null,
          nextAttemptAt: now,
          attempts: 0,
          priority,
          expiresAt,
        },
        { onConflictFields: ['cacheKey'], onConflictAction: 'ignore' },
      );
    }
    return null;
  }

  /** One background month per tick; all replicas share the persisted pacing. */
  async refreshPending(limit = 1, now = new Date()): Promise<number> {
    if (limit < 1) return 0;
    return (await this.refreshOne(undefined, false, now)) ? 1 : 0;
  }

  async cleanup(now = new Date()): Promise<void> {
    // REASON: delete a fixed-size expiry page without materializing JSONB blobs.
    await this.em.fork().execute(
      `delete from calendar_month_caches where id in (
      select id from calendar_month_caches where expires_at <= ?
        and (refresh_lease_until is null or refresh_lease_until <= ?)
      order by expires_at, id limit 1000
    )`,
      [now, now],
    );
  }

  private async refreshOne(
    cacheKey?: string,
    wait = false,
    cutoff = new Date(),
  ): Promise<boolean> {
    const waitUntil = Date.now() + CORE_TIMEOUT_MS;
    while (true) {
      const claim = await this.claimRefresh(cacheKey, wait, cutoff);
      if (claim.state === 'claimed') {
        await this.calculateClaim(claim);
        return true;
      }
      if (claim.state === 'discarded') return true;
      if (claim.state !== 'busy' || !wait || Date.now() >= waitUntil)
        return false;
      // An API miss may wait for the current calculation, without a pinned DB
      // connection or a blocking advisory-lock query.
      await sleep(Math.min(claim.retryAfterMs, waitUntil - Date.now()));
      if (Date.now() >= waitUntil) return false;
    }
  }

  private async claimRefresh(
    cacheKey: string | undefined,
    foreground: boolean,
    cutoff: Date,
  ): Promise<RefreshClaim> {
    return this.em.fork().transactional(async (tx): Promise<RefreshClaim> => {
      // The transaction serializes lease acquisition, never the Core RPC.
      const connection = tx.getConnection();
      const locks = await connection.execute<{ locked: boolean }[]>(
        'select pg_try_advisory_xact_lock(?, ?) as locked',
        advisoryLockKeys('calendar-month-core-compute:v1'),
        'all',
        tx.getTransactionContext(),
      );
      if (!locks[0]?.locked) return { state: 'busy', retryAfterMs: 250 };
      const row = await tx.findOne(
        CalendarMonthCache,
        {
          ...(cacheKey ? { cacheKey } : {}),
          nextAttemptAt: { $lte: cutoff },
          expiresAt: { $gt: cutoff },
        },
        {
          fields: ['id', 'request', 'attempts'],
          orderBy: { priority: 'ASC', nextAttemptAt: 'ASC', id: 'ASC' },
          refresh: true,
        },
      );
      if (!row) return { state: 'none' };
      const now = new Date();
      const active = await tx.findOne(
        CalendarMonthCache,
        { refreshLeaseUntil: { $gt: now } },
        { fields: ['id', 'refreshLeaseUntil'], refresh: true },
      );
      if (active) return { state: 'busy', retryAfterMs: 1000 };

      const latest = await tx.findOne(
        CalendarMonthCache,
        { lastAttemptAt: { $ne: null } },
        {
          fields: ['lastAttemptAt', 'attempts'],
          orderBy: { lastAttemptAt: 'DESC' },
          refresh: true,
        },
      );
      const backgroundSpacing =
        this.config.notifications.calendarRefreshIntervalSeconds * 1000;
      const spacing = latest?.attempts
        ? Math.max(FAILURE_COOLDOWN_MS, foreground ? 0 : backgroundSpacing)
        : foreground
          ? CORE_SPACING_MS
          : Math.max(CORE_SPACING_MS, backgroundSpacing);
      const pause =
        (latest?.lastAttemptAt?.getTime() ?? 0) + spacing - Date.now();
      if (pause > 0) {
        if (!foreground || pause > CORE_SPACING_MS) return { state: 'none' };
        return { state: 'busy', retryAfterMs: pause };
      }
      if (!(await this.sourceMatches(tx, row.request.context))) {
        tx.remove(row);
        await tx.flush();
        return { state: 'discarded' };
      }
      const token = randomUUID();
      const startedAt = new Date();
      const claimed = await tx.nativeUpdate(
        CalendarMonthCache,
        {
          id: row.id,
          nextAttemptAt: { $lte: cutoff },
          expiresAt: { $gt: cutoff },
          $or: [
            { refreshLeaseUntil: null },
            { refreshLeaseUntil: { $lte: startedAt } },
          ],
        },
        {
          lastAttemptAt: startedAt,
          refreshLeaseToken: token,
          refreshLeaseUntil: new Date(startedAt.getTime() + REFRESH_LEASE_MS),
        },
      );
      if (!claimed) return { state: 'none' };
      return {
        state: 'claimed',
        id: row.id,
        token,
        request: row.request,
        attempts: row.attempts,
      };
    });
  }

  private async calculateClaim(
    claim: Extract<RefreshClaim, { state: 'claimed' }>,
  ): Promise<void> {
    const owned = { id: claim.id, refreshLeaseToken: claim.token };
    const release = { refreshLeaseToken: null, refreshLeaseUntil: null };
    let result: PersonalizedCalendarResponse;
    try {
      result = await this.vedic.personalizedCalendar(claim.request.input, {
        deadline: Date.now() + CORE_TIMEOUT_MS,
      });
      this.assertComplete(
        result,
        claim.request.input.from,
        claim.request.input.to,
      );
    } catch {
      const attempts = claim.attempts + 1;
      const updated = await this.em
        .fork()
        .nativeUpdate(CalendarMonthCache, owned, {
          ...release,
          attempts,
          nextAttemptAt: new Date(
            Date.now() +
              Math.min(60 * 60_000, 60_000 * 2 ** Math.min(attempts - 1, 6)),
          ),
        });
      if (updated)
        this.logger.warn(
          { userId: claim.request.context.userId, attempts },
          'calendar month calculation deferred',
        );
      return;
    }

    await this.em.fork().transactional(async (tx) => {
      const matches = await this.sourceMatches(tx, claim.request.context, true);
      const updated = await tx.nativeUpdate(CalendarMonthCache, owned, {
        ...release,
        result: matches ? result : null,
        nextAttemptAt: null,
        attempts: 0,
      });
      if (!matches || !updated) return;

      // Persist readiness even if a planner is currently running. Its fenced
      // finish consumes the wakeup, so no follow-up planning request is lost.
      const now = new Date();
      await tx.execute(
        `update users set
          notification_next_plan_at = case when notification_plan_lease_token is null then ?::timestamptz else notification_next_plan_at end,
          notification_plan_wakeup_at = case when notification_plan_lease_token is null then null else ?::timestamptz end
         where id = ?`,
        [now, now, claim.request.context.userId],
      );
    });
  }

  private async sourceMatches(
    em: EntityManager,
    context: CalendarCacheContext,
    lock = false,
  ): Promise<boolean> {
    const user = await em.findOne(
      User,
      { id: context.userId },
      {
        fields: ['id', 'deletionState'],
        refresh: true,
        ...(lock ? { lockMode: LockMode.PESSIMISTIC_WRITE } : {}),
      },
    );
    if (!user || user.deletionState !== AccountDeletionState.ACTIVE)
      return false;
    const birth = await em.findOne(
      BirthData,
      { ownerUserId: context.userId },
      {
        fields: ['chartId', 'customerId', 'chartResultExpiresAt'],
        refresh: true,
      },
    );
    return (
      !!birth &&
      birth.chartId === context.chartId &&
      birth.customerId === context.customerId &&
      (birth.chartResultExpiresAt?.toISOString() ?? null) ===
        (context.sourceRevision ?? null)
    );
  }

  private async context(
    userId: string,
    dto: PersonalizedCalendarDto,
  ): Promise<CalendarCacheContext> {
    const em = this.em.fork();
    const user = await em.findOne(
      User,
      { id: userId },
      { fields: ['id', 'timezone', 'deletionState'] },
    );
    if (!user || user.deletionState !== AccountDeletionState.ACTIVE)
      throw new AppException('AUTH-009', 401);
    const birth = await em.findOne(
      BirthData,
      { ownerUserId: userId },
      { fields: ['customerId', 'chartId', 'chartResultExpiresAt', 'timezone'] },
    );
    if (!birth?.customerId || !birth.chartId)
      throw new AppException('RES-001', 404);
    return {
      userId,
      customerId: birth.customerId,
      chartId: birth.chartId,
      mode: dto.mode ?? 'vedic',
      language: dto.language ?? 'vi',
      timezone: dto.currentTimezone ?? user.timezone ?? birth.timezone ?? 'UTC',
      sourceRevision: birth.chartResultExpiresAt?.toISOString() ?? null,
    };
  }

  private key(context: CalendarCacheContext, month: string): string {
    return createHash('sha256')
      .update(
        JSON.stringify({
          version: 1,
          userId: context.userId,
          customerId: context.customerId,
          chartId: context.chartId,
          mode: context.mode,
          language: context.language,
          timezone: context.timezone,
          sourceRevision: context.sourceRevision ?? null,
          month,
        }),
      )
      .digest('hex');
  }

  private rangeMonths(from: string, to: string): string[] {
    this.assertDate(from);
    this.assertDate(to);
    const length = (Date.parse(to) - Date.parse(from)) / 86_400_000 + 1;
    if (length < 1 || length > 35) throw new AppException('VAL-001', 400);
    const cursor = new Date(`${from.slice(0, 7)}-01T00:00:00Z`);
    const months: string[] = [];
    while (cursor.toISOString().slice(0, 7) <= to.slice(0, 7)) {
      months.push(cursor.toISOString().slice(0, 7));
      cursor.setUTCMonth(cursor.getUTCMonth() + 1);
    }
    return months;
  }

  private assertDate(date: string): void {
    if (
      !/^\d{4}-\d{2}-\d{2}$/.test(date) ||
      !Number.isFinite(Date.parse(date)) ||
      new Date(date).toISOString().slice(0, 10) !== date
    )
      throw new AppException('VAL-001', 400);
  }

  private assertComplete(
    result: PersonalizedCalendarResponse,
    from: string,
    to: string,
  ): void {
    const count = (Date.parse(to) - Date.parse(from)) / 86_400_000 + 1;
    const dates = new Set(
      Array.from({ length: count }, (_, i) =>
        new Date(Date.parse(from) + i * 86_400_000).toISOString().slice(0, 10),
      ),
    );
    if (
      result.days.length !== count ||
      result.days.some((day) => !dates.delete(day.date)) ||
      dates.size
    )
      throw new AppException('AI-001', 503);
  }
}
