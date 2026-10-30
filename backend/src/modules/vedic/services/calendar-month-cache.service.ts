import { createHash } from 'node:crypto';
import { Injectable } from '@nestjs/common';
import { EntityManager, LockMode } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import type { PersonalizedCalendarResponse } from 'public-vedic-sdk';

import { AppException } from '@common/exceptions';
import { advisoryLockKeys } from '@common/sqs/helpers';
import { AccountDeletionState } from '@/modules/account-deletion/enums';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';
import { User } from '@/modules/users/entities/user.entity';
import type { PersonalizedCalendarDto } from '../dto';
import { CalendarMonthCache } from '../entities/calendar-month-cache.entity';
import type { CalendarCacheContext } from '../interfaces';
import { VedicGrpcClient } from './vedic-grpc-client.service';

const CORE_TIMEOUT_MS = 30_000;
const CORE_SPACING_MS = 2_000;
const FAILURE_COOLDOWN_MS = 30_000;
const MAX_BATCH_SIZE = 3;
const CACHE_RETENTION_MS = 40 * 86_400_000;

@Injectable()
export class CalendarMonthCacheService {
  constructor(
    private readonly em: EntityManager,
    private readonly vedic: VedicGrpcClient,
    private readonly identity: CustomerChartResolverService,
    @InjectPinoLogger(CalendarMonthCacheService.name)
    private readonly logger: PinoLogger,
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
      let result = await this.queueMonth(context, month);
      if (!result) {
        // Cache hits never make the resolver's Core customer-existence request.
        if (!healed) {
          await this.identity.getOrHeal(userId);
          context = await this.context(userId, dto);
          healed = true;
        }
        result = await this.queueMonth(context, month);
        if (!result) {
          await this.refreshOne(this.key(context, month), true);
          result = await this.queueMonth(context, month);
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
    const priority = month === localMonth ? 0 : month > localMonth ? 1 : 2;
    const em = this.em.fork();
    const row = await em.findOne(
      CalendarMonthCache,
      { cacheKey, userId: context.userId },
      { fields: ['result', 'expiresAt', 'priority', 'nextAttemptAt'] },
    );
    if (row && row.expiresAt > now) {
      if (!row.result && !row.nextAttemptAt)
        await em.nativeUpdate(
          CalendarMonthCache,
          { cacheKey, result: null, nextAttemptAt: null },
          { nextAttemptAt: now, priority },
        );
      else if (!row.result && row.priority !== priority)
        await em.nativeUpdate(
          CalendarMonthCache,
          { cacheKey, nextAttemptAt: { $ne: null } },
          { priority },
        );
      return row.result ?? null;
    }
    const expiresAt = new Date(
      Math.max(end.getTime(), now.getTime()) + CACHE_RETENTION_MS,
    );
    if (row) {
      await em.nativeUpdate(
        CalendarMonthCache,
        { cacheKey, expiresAt: { $lte: now } },
        { result: null, nextAttemptAt: now, attempts: 0, priority, expiresAt },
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

  /** Bounded, sequential work shared safely by all scheduler replicas. */
  async refreshPending(
    limit = MAX_BATCH_SIZE,
    now = new Date(),
  ): Promise<number> {
    let attempted = 0;
    for (
      let i = 0;
      i < Math.min(MAX_BATCH_SIZE, Math.max(0, Math.floor(limit)));
      i++
    ) {
      if (!(await this.refreshOne(undefined, false, now))) break;
      attempted++;
    }
    return attempted;
  }

  async cleanup(now = new Date()): Promise<void> {
    // REASON: delete a fixed-size expiry page without materializing JSONB blobs.
    await this.em.fork().execute(
      `delete from calendar_month_caches where id in (
      select id from calendar_month_caches where expires_at <= ?
      order by expires_at, id limit 1000
    )`,
      [now],
    );
  }

  private async refreshOne(
    cacheKey?: string,
    wait = false,
    cutoff = new Date(),
  ): Promise<boolean> {
    return this.em.fork().transactional(async (tx) => {
      // REASON: one transaction-scoped advisory lock serializes all calendar
      // calculations across API/scheduler replicas; the native RPC deadline
      // bounds network IO. No account lock is held during the calculation.
      const connection = tx.getConnection();
      if (wait)
        await connection.execute(
          "set local lock_timeout = '30s'",
          [],
          'all',
          tx.getTransactionContext(),
        );
      const locks = await connection.execute<{ locked: boolean }[]>(
        wait
          ? 'select pg_advisory_xact_lock(?, ?)'
          : 'select pg_try_advisory_xact_lock(?, ?) as locked',
        advisoryLockKeys('calendar-month-core-compute:v1'),
        'all',
        tx.getTransactionContext(),
      );
      if (!wait && !locks[0]?.locked) return false;
      const row = await tx.findOne(
        CalendarMonthCache,
        {
          ...(cacheKey ? { cacheKey } : {}),
          nextAttemptAt: { $lte: cutoff },
          expiresAt: { $gt: cutoff },
        },
        {
          orderBy: { priority: 'ASC', nextAttemptAt: 'ASC', id: 'ASC' },
          refresh: true,
        },
      );
      if (!row) return false;
      const latest = await tx.findOne(
        CalendarMonthCache,
        { lastAttemptAt: { $ne: null } },
        {
          fields: ['lastAttemptAt', 'attempts'],
          orderBy: { lastAttemptAt: 'DESC' },
          refresh: true,
        },
      );
      const spacing = latest?.attempts ? FAILURE_COOLDOWN_MS : CORE_SPACING_MS;
      const pause =
        (latest?.lastAttemptAt?.getTime() ?? 0) + spacing - Date.now();
      if (pause > 0) {
        if (pause > CORE_SPACING_MS) return false;
        await new Promise((resolve) => setTimeout(resolve, pause));
      }
      if (!(await this.sourceMatches(tx, row.request.context))) {
        tx.remove(row);
        await tx.flush();
        return true;
      }
      row.lastAttemptAt = new Date();
      try {
        const result = await this.vedic.personalizedCalendar(
          row.request.input,
          { deadline: Date.now() + CORE_TIMEOUT_MS },
        );
        this.assertComplete(
          result,
          row.request.input.from,
          row.request.input.to,
        );
        if (!(await this.sourceMatches(tx, row.request.context, true))) {
          // Retain the attempt timestamp for global pacing even when a
          // concurrent source change makes its calculated content obsolete.
          row.result = null;
          row.nextAttemptAt = null;
          row.attempts = 0;
          await tx.flush();
          return true;
        }
        row.result = result;
        row.nextAttemptAt = null;
        row.attempts = 0;
        // Wake idle owners without replacing a running planner's lease/version.
        await tx.nativeUpdate(
          User,
          { id: row.request.context.userId, notificationPlanLeaseToken: null },
          { notificationNextPlanAt: new Date() },
        );
      } catch {
        row.attempts++;
        row.nextAttemptAt = new Date(
          Date.now() +
            Math.min(60 * 60_000, 60_000 * 2 ** Math.min(row.attempts - 1, 6)),
        );
        this.logger.warn(
          { userId: row.request.context.userId, attempts: row.attempts },
          'calendar month calculation deferred',
        );
      }
      // Failures commit their retry deadline, so a restart cannot reset backoff.
      await tx.flush();
      return true;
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
