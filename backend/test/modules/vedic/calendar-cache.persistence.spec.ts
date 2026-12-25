// @ts-nocheck
import { jest } from '@jest/globals';
import { randomUUID } from 'node:crypto';
import { MikroORM } from '@mikro-orm/postgresql';
import { User, userSchema } from '@/modules/users/entities/user.entity';
import {
  BirthData,
  birthDataSchema,
} from '@/modules/identity/entities/birth-data.entity';
import {
  CalendarMonthCache,
  calendarMonthCacheSchema,
} from '@/modules/vedic/entities/calendar-month-cache.entity';
import { CalendarMonthCacheService } from '@/modules/vedic/services/calendar-month-cache.service';
import { AccountDeletionState } from '@/modules/account-deletion/enums';

const enabled = process.env.CALENDAR_CACHE_DATABASE_TEST === 'true';
if (enabled && !process.env.DATABASE_NAME?.startsWith('astara_calendar_')) {
  throw new Error(
    'Calendar cache persistence tests require a disposable astara_calendar_ database.',
  );
}
const describeDatabase = enabled ? describe : describe.skip;
const revision = new Date('2099-01-01T00:00:00Z');
const future = new Date('2099-01-01T00:00:00Z');

const deferred = () => {
  let resolve;
  const promise = new Promise((done) => {
    resolve = done;
  });
  return { promise, resolve };
};

function resultFor({ from, to }) {
  const days = [];
  for (
    const date = new Date(`${from}T00:00:00Z`);
    date.toISOString().slice(0, 10) <= to;
    date.setUTCDate(date.getUTCDate() + 1)
  ) {
    days.push({
      date: date.toISOString().slice(0, 10),
      panchanga: {},
      dayTags: [],
      personalPeriods: [
        { tag: 'supportive', startTime: '07:00:00', endTime: '22:00:00' },
      ],
      transits: [],
      natalActivations: [],
      transitAspects: [],
      dasha: {},
    });
  }
  return { days };
}

describeDatabase('Calendar month cache on PostgreSQL', () => {
  let orm, otherOrm;
  const ownedUserIds = new Set();
  const logger = { warn: jest.fn() };
  const rows = (userId) =>
    orm.em.fork().find(CalendarMonthCache, { userId }, { limit: 50 });
  const setup = (
    em = orm.em,
    core = jest.fn(async (input) => resultFor(input)),
  ) => {
    const identity = { getOrHeal: jest.fn().mockResolvedValue(undefined) };
    return {
      core,
      identity,
      service: new CalendarMonthCacheService(
        em,
        { personalizedCalendar: core },
        identity,
        logger,
        { notifications: { calendarRefreshIntervalSeconds: 15 } },
      ),
    };
  };
  const seed = async () => {
    const em = orm.em.fork();
    const user = em.create(
      User,
      {
        id: randomUUID(),
        language: 'en',
        timezone: 'UTC',
        notificationNextPlanAt: future,
      },
      { partial: true },
    );
    ownedUserIds.add(user.id);
    const context = {
      userId: user.id,
      customerId: `customer-${user.id}`,
      chartId: `chart-${user.id}`,
      mode: 'vedic',
      language: 'en',
      timezone: 'UTC',
      sourceRevision: revision.toISOString(),
    };
    const birth = em.create(
      BirthData,
      {
        ownerUserId: user.id,
        customerId: context.customerId,
        chartId: context.chartId,
        chartResultExpiresAt: revision,
        timezone: 'UTC',
      },
      { partial: true },
    );
    await em.persist([user, birth]).flush();
    return context;
  };
  const cacheMonth = async (service, context, month) => {
    await service.queueMonth(context, month);
    const row = (await rows(context.userId)).find(
      (entry) => entry.request.month === month,
    );
    const result = resultFor(row.request.input);
    await orm.em
      .fork()
      .nativeUpdate(
        CalendarMonthCache,
        { id: row.id },
        { result, nextAttemptAt: null },
      );
    return result;
  };

  beforeAll(async () => {
    const options = {
      host: process.env.DATABASE_HOST ?? 'localhost',
      port: Number(process.env.DATABASE_PORT ?? 5432),
      dbName: process.env.DATABASE_NAME,
      user: process.env.DATABASE_USER ?? 'postgres',
      password: process.env.DATABASE_PASSWORD ?? 'postgres',
      driverOptions:
        process.env.DATABASE_SSL === 'true'
          ? { ssl: { rejectUnauthorized: false } }
          : {},
      entities: [userSchema, birthDataSchema, calendarMonthCacheSchema],
      pool: { min: 0, max: 1 },
    };
    // The caller applies real migrations to the guarded disposable database.
    orm = await MikroORM.init(options);
    otherOrm = await MikroORM.init(options);
    await orm.em.fork().count(CalendarMonthCache, {});
  });

  afterEach(async () => {
    if (!orm || !ownedUserIds.size) return;
    const ids = [...ownedUserIds];
    const em = orm.em.fork();
    await em.nativeDelete(
      CalendarMonthCache,
      { userId: { $in: ids } },
      { filters: false },
    );
    await em.nativeDelete(BirthData, { ownerUserId: { $in: ids } });
    await em.nativeDelete(User, { id: { $in: ids } }, { filters: false });
    ownedUserIds.clear();
  });

  afterAll(async () => {
    await otherOrm?.close(true);
    await orm?.close(true);
  });

  it('serves persisted cache hits across instances without Core or identity calls', async () => {
    const context = await seed();
    const first = setup();
    const expected = await cacheMonth(first.service, context, '2028-02');
    const second = setup(otherOrm.em);
    await expect(
      second.service.getRange(context.userId, {
        from: '2028-02-10',
        to: '2028-02-11',
        mode: 'vedic',
        language: 'en',
        currentTimezone: 'UTC',
      }),
    ).resolves.toEqual({ days: expected.days.slice(9, 11) });
    expect(first.core).not.toHaveBeenCalled();
    expect(second.core).not.toHaveBeenCalled();
    expect(second.identity.getOrHeal).not.toHaveBeenCalled();
  });

  it('keeps one row and preserves retries when replicas queue the same month', async () => {
    const context = await seed();
    const first = setup();
    const second = setup(otherOrm.em);
    await Promise.all([
      first.service.queueMonth(context, '2028-02'),
      second.service.queueMonth(context, '2028-02'),
    ]);
    expect(await rows(context.userId)).toHaveLength(1);
    const [row] = await rows(context.userId);
    const retryAt = new Date(Date.now() + 600_000);
    await orm.em
      .fork()
      .nativeUpdate(
        CalendarMonthCache,
        { id: row.id },
        { attempts: 4, nextAttemptAt: retryAt },
      );
    await second.service.queueMonth(context, '2028-02');
    const [persisted] = await rows(context.userId);
    expect(persisted.attempts).toBe(4);
    expect(persisted.nextAttemptAt).toEqual(retryAt);
    expect(first.core).not.toHaveBeenCalled();
    expect(second.core).not.toHaveBeenCalled();
  });

  it('heals missing chart identifiers before calculating an uncached month', async () => {
    const context = await seed();
    await orm.em
      .fork()
      .nativeUpdate(
        BirthData,
        { ownerUserId: context.userId },
        { customerId: null, chartId: null },
      );
    const { service, core, identity } = setup();
    identity.getOrHeal.mockImplementation(async () => {
      await otherOrm.em
        .fork()
        .nativeUpdate(
          BirthData,
          { ownerUserId: context.userId },
          { customerId: context.customerId, chartId: context.chartId },
        );
    });
    const response = await service.getRange(context.userId, {
      from: '2028-02-01',
      to: '2028-02-01',
      mode: 'vedic',
      language: 'en',
      currentTimezone: 'UTC',
    });
    expect(response.days.map((day) => day.date)).toEqual(['2028-02-01']);
    expect(identity.getOrHeal).toHaveBeenCalledTimes(1);
    expect(core).toHaveBeenCalledTimes(1);
    expect(core).toHaveBeenCalledWith(
      expect.objectContaining({
        customerId: context.customerId,
        chartId: context.chartId,
        from: '2028-02-01',
        to: '2028-02-29',
      }),
      expect.objectContaining({ deadline: expect.any(Number) }),
    );
  });

  it('isolates month, timezone, chart source, mode and language cache keys', async () => {
    const context = await seed();
    const { service, core } = setup();
    const variants = [
      [context, '2028-02'],
      [context, '2028-03'],
      [{ ...context, timezone: 'Asia/Ho_Chi_Minh' }, '2028-02'],
      [{ ...context, sourceRevision: '2099-02-01T00:00:00.000Z' }, '2028-02'],
      [{ ...context, chartId: 'replacement-chart' }, '2028-02'],
      [{ ...context, mode: 'western' }, '2028-02'],
      [{ ...context, language: 'vi' }, '2028-02'],
    ];
    await Promise.all(
      variants.map(([input, month]) => service.queueMonth(input, month)),
    );
    const persisted = await rows(context.userId);
    expect(persisted).toHaveLength(variants.length);
    expect(new Set(persisted.map((row) => row.cacheKey)).size).toBe(
      variants.length,
    );
    const leap = persisted.find(
      (row) =>
        row.request.month === '2028-02' &&
        row.request.context.timezone === 'UTC' &&
        row.request.context.chartId === context.chartId &&
        row.request.context.sourceRevision === context.sourceRevision &&
        row.request.context.mode === 'vedic' &&
        row.request.context.language === 'en',
    );
    expect(leap.request.input).toMatchObject({
      from: '2028-02-01',
      to: '2028-02-29',
      currentTimezone: 'UTC',
    });
    expect(core).not.toHaveBeenCalled();
  });

  it('returns exactly 35 inclusive dates across a leap month and three cached months', async () => {
    const context = await seed();
    const { service, core, identity } = setup();
    for (const month of ['2028-01', '2028-02', '2028-03']) {
      await cacheMonth(service, context, month);
    }
    const response = await service.getRange(context.userId, {
      from: '2028-01-30',
      to: '2028-03-04',
      mode: 'vedic',
      language: 'en',
      currentTimezone: 'UTC',
    });
    expect(response.days).toHaveLength(35);
    expect(response.days[0].date).toBe('2028-01-30');
    expect(response.days.at(-1).date).toBe('2028-03-04');
    expect(new Set(response.days.map((day) => day.date)).size).toBe(35);
    expect(core).not.toHaveBeenCalled();
    expect(identity.getOrHeal).not.toHaveBeenCalled();
  });

  it('prioritizes the current month using each context timezone at rollover', async () => {
    const context = await seed();
    const { service } = setup();
    const now = new Date('2026-11-01T00:30:00Z');
    await service.queueMonth(context, '2026-11', now);
    await service.queueMonth(context, '2026-10', now);
    await service.queueMonth(
      { ...context, timezone: 'America/Los_Angeles' },
      '2026-10',
      now,
    );
    const persisted = await rows(context.userId);
    expect(
      persisted.find((row) => row.request.month === '2026-11').priority,
    ).toBe(0);
    expect(
      persisted.find(
        (row) =>
          row.request.month === '2026-10' &&
          row.request.context.timezone === 'UTC',
      ).priority,
    ).toBe(2);
    expect(
      persisted.find(
        (row) => row.request.context.timezone === 'America/Los_Angeles',
      ).priority,
    ).toBe(0);
  });

  it.each([
    ['2026-02-29', '2026-03-01'],
    ['2028-02-02', '2028-02-01'],
    ['2028-01-01', '2028-02-05'],
    ['2028-13-01', '2028-13-02'],
  ])('rejects invalid range %s–%s before Core', async (from, to) => {
    const context = await seed();
    const { service, core, identity } = setup();
    await expect(
      service.getRange(context.userId, { from, to }),
    ).rejects.toMatchObject({ code: 'VAL-001' });
    expect(await rows(context.userId)).toHaveLength(0);
    expect(core).not.toHaveBeenCalled();
    expect(identity.getOrHeal).not.toHaveBeenCalled();
  });

  it('serializes Core globally while a second scheduler and API run concurrently', async () => {
    const context = await seed();
    const entered = deferred();
    const release = deferred();
    const apiEntered = deferred();
    let active = 0;
    let maximum = 0;
    const core = jest.fn(async (input) => {
      active++;
      maximum = Math.max(maximum, active);
      try {
        if (core.mock.calls.length === 1) {
          entered.resolve();
          await release.promise;
        }
        return resultFor(input);
      } finally {
        active--;
      }
    });
    const first = setup(orm.em, core);
    const second = setup(otherOrm.em, core);
    second.identity.getOrHeal.mockImplementation(async () => {
      apiEntered.resolve();
    });
    await first.service.queueMonth(context, '2028-02');
    const refreshing = first.service.refreshPending(1);
    await entered.promise;
    const reading = second.service.getRange(context.userId, {
      from: '2028-03-02',
      to: '2028-03-02',
      mode: 'vedic',
      language: 'en',
      currentTimezone: 'UTC',
    });
    try {
      await apiEntered.promise;
      await expect(second.service.refreshPending(1)).resolves.toBe(0);
      // The Core RPC is blocked, but the only connection remains usable and
      // the durable lease prevents either replica from admitting another RPC.
      let timer;
      try {
        const query = Promise.race([
          orm.em.fork().execute('select 1 as available'),
          new Promise((_, reject) => {
            timer = setTimeout(
              () => reject(new Error('DB connection pinned during Core RPC')),
              2000,
            );
          }),
        ]);
        await expect(query).resolves.toEqual([{ available: 1 }]);
      } finally {
        clearTimeout(timer);
      }
      const cached = await rows(context.userId);
      expect(
        cached.find((row) => row.request.month === '2028-02').refreshLeaseToken,
      ).toBeTruthy();
      expect(core).toHaveBeenCalledTimes(1);
      expect(maximum).toBe(1);
    } finally {
      release.resolve();
      await refreshing;
      await reading;
    }
    expect(core).toHaveBeenCalledTimes(2);
    expect(maximum).toBe(1);
    expect((await rows(context.userId)).every((row) => row.result)).toBe(true);
  }, 15_000);

  it('fences a late response after another replica reclaims the expired refresh lease', async () => {
    const context = await seed();
    const entered = deferred();
    const release = deferred();
    const firstCore = jest.fn(async (input) => {
      entered.resolve();
      await release.promise;
      return resultFor(input);
    });
    const secondCore = jest.fn(async (input) => ({
      days: resultFor(input).days.map((day) => ({
        ...day,
        dayTags: [{ tag: 'neutral' }],
      })),
    }));
    const first = setup(orm.em, firstCore);
    const second = setup(otherOrm.em, secondCore);
    await first.service.queueMonth(context, '2028-02');
    const running = first.service.refreshPending(1);
    await entered.promise;
    const [claimed] = await rows(context.userId);
    await otherOrm.em.fork().nativeUpdate(
      CalendarMonthCache,
      { id: claimed.id },
      {
        refreshLeaseUntil: new Date(Date.now() - 1000),
        lastAttemptAt: new Date(Date.now() - 60_000),
      },
    );
    try {
      expect(await second.service.refreshPending(1)).toBe(1);
    } finally {
      release.resolve();
      await running;
    }
    const [finished] = await rows(context.userId);
    expect(finished.result.days[0].dayTags).toEqual([{ tag: 'neutral' }]);
    expect(finished.refreshLeaseToken).toBeNull();
    expect(finished.refreshLeaseUntil).toBeNull();
  });

  it('commits exponential backoff and respects it after a service restart', async () => {
    const context = await seed();
    const core = jest.fn().mockRejectedValue(new Error('Core unavailable'));
    const first = setup(orm.em, core);
    await first.service.queueMonth(context, '2028-02');
    const started = Date.now();
    await expect(first.service.refreshPending(1)).resolves.toBe(1);
    const [failed] = await rows(context.userId);
    expect(failed.result).toBeNull();
    expect(failed.attempts).toBe(1);
    expect(failed.nextAttemptAt.getTime()).toBeGreaterThanOrEqual(
      started + 60_000,
    );
    const second = setup(otherOrm.em, core);
    await second.service.queueMonth(context, '2028-02');
    await expect(second.service.refreshPending(1)).resolves.toBe(0);
    expect(core).toHaveBeenCalledTimes(1);
    expect((await rows(context.userId))[0].nextAttemptAt).toEqual(
      failed.nextAttemptAt,
    );
    await orm.em.fork().nativeUpdate(
      CalendarMonthCache,
      { id: failed.id },
      {
        nextAttemptAt: new Date(Date.now() - 1000),
        lastAttemptAt: new Date(Date.now() - 60_000),
      },
    );
    const retriedAt = Date.now();
    await expect(second.service.refreshPending(1)).resolves.toBe(1);
    const [retried] = await rows(context.userId);
    expect(retried.attempts).toBe(2);
    expect(retried.nextAttemptAt.getTime()).toBeGreaterThanOrEqual(
      retriedAt + 120_000,
    );
    expect(core).toHaveBeenCalledTimes(2);
  });

  it('discards queued work whose owned chart changed before the calculation', async () => {
    const context = await seed();
    const { service, core } = setup();
    await service.queueMonth(context, '2028-02');
    await otherOrm.em
      .fork()
      .nativeUpdate(
        BirthData,
        { ownerUserId: context.userId },
        { chartId: 'replacement-chart' },
      );
    await expect(service.refreshPending(1)).resolves.toBe(1);
    expect(await rows(context.userId)).toHaveLength(0);
    expect(core).not.toHaveBeenCalled();
  });

  it.each([
    { chartId: 'replacement-chart' },
    { customerId: 'replacement-customer' },
    { chartResultExpiresAt: new Date('2099-02-01T00:00:00Z') },
  ])(
    'discards a Core response when chart ownership/revision changes during RPC (%o)',
    async (change) => {
      const context = await seed();
      const core = jest.fn(async (input) => {
        await otherOrm.em
          .fork()
          .nativeUpdate(BirthData, { ownerUserId: context.userId }, change);
        return resultFor(input);
      });
      const { service } = setup(orm.em, core);
      await service.queueMonth(context, '2028-02');
      await expect(service.refreshPending(1)).resolves.toBe(1);
      expect(core).toHaveBeenCalledTimes(1);
      const [discarded] = await rows(context.userId);
      expect(discarded.result).toBeNull();
      expect(discarded.nextAttemptAt).toBeNull();
      expect(discarded.lastAttemptAt).toBeInstanceOf(Date);
    },
  );

  it('removes expired snapshots and relies on the real user FK cascade', async () => {
    const context = await seed();
    const { service } = setup();
    await service.queueMonth(context, '2028-02');
    await service.queueMonth(context, '2028-03');
    const before = await rows(context.userId);
    const expired = before.find((row) => row.request.month === '2028-02');
    await orm.em
      .fork()
      .nativeUpdate(
        CalendarMonthCache,
        { id: expired.id },
        { expiresAt: new Date(Date.now() - 1000) },
      );
    await service.cleanup();
    const remaining = await rows(context.userId);
    expect(remaining).toHaveLength(1);
    expect(remaining[0].request.month).toBe('2028-03');
    await orm.em.fork().nativeDelete(User, { id: context.userId });
    expect(await rows(context.userId)).toHaveLength(0);
    await expect(
      service.queueMonth({ ...context, userId: randomUUID() }, '2028-04'),
    ).rejects.toMatchObject({ code: '23503' });
  });

  it('requeues an inert month after same-source account recovery without losing pacing', async () => {
    const context = await seed();
    const core = jest.fn(async (input) => {
      if (core.mock.calls.length === 1) {
        await otherOrm.em.fork().nativeUpdate(
          User,
          { id: context.userId },
          {
            deletionState: AccountDeletionState.DELETION_PENDING,
            deletedAt: new Date(),
          },
        );
      }
      return resultFor(input);
    });
    const first = setup(orm.em, core);
    await first.service.queueMonth(context, '2028-02');
    await expect(first.service.refreshPending(1)).resolves.toBe(1);
    const inert = await orm.em
      .fork()
      .findOneOrFail(
        CalendarMonthCache,
        { userId: context.userId },
        { filters: false },
      );
    expect(inert.result).toBeNull();
    expect(inert.nextAttemptAt).toBeNull();
    expect(inert.lastAttemptAt).toBeInstanceOf(Date);

    await otherOrm.em
      .fork()
      .nativeUpdate(
        User,
        { id: context.userId },
        { deletionState: AccountDeletionState.ACTIVE, deletedAt: null },
        { filters: false },
      );
    const second = setup(otherOrm.em, core);
    const queuedAt = new Date();
    await second.service.queueMonth(context, '2028-02', queuedAt);
    const [requeued] = await rows(context.userId);
    expect(requeued.nextAttemptAt).toEqual(queuedAt);
    expect(requeued.lastAttemptAt).toEqual(inert.lastAttemptAt);
    expect(requeued.attempts).toBe(0);
    // Preserve the real timestamp assertion above; make this retry due for pacing.
    await orm.em
      .fork()
      .nativeUpdate(
        CalendarMonthCache,
        { id: inert.id },
        { lastAttemptAt: new Date(Date.now() - 16000) },
      );
    await expect(second.service.refreshPending(1)).resolves.toBe(1);
    const [completed] = await rows(context.userId);
    expect(completed.result).toEqual(resultFor(completed.request.input));
    expect(completed.nextAttemptAt).toBeNull();
    expect(core).toHaveBeenCalledTimes(2);
  });
});
