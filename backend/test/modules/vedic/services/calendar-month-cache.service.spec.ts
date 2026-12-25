// @ts-nocheck
import { jest } from '@jest/globals';
import { AppException } from '@common/exceptions';
import { CalendarMonthCache } from '@/modules/vedic/entities/calendar-month-cache.entity';
import { CalendarMonthCacheService } from '@/modules/vedic/services/calendar-month-cache.service';
import { User } from '@/modules/users/entities/user.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { personalizedCalendarFixture } from '../fixtures/personalized-calendar.fixture';

const NOW = new Date('2026-10-30T00:00:00.000Z');
const CONTEXT = {
  userId: '11111111-1111-4111-8111-111111111111',
  customerId: 'customer',
  chartId: 'chart',
  mode: 'vedic',
  language: 'vi',
  timezone: 'Asia/Ho_Chi_Minh',
  sourceRevision: null,
};

function monthResult(from: string, to: string) {
  const day = personalizedCalendarFixture().days[0];
  const days = [];
  for (
    let cursor = Date.parse(from);
    cursor <= Date.parse(to);
    cursor += 86_400_000
  ) {
    days.push({ ...day, date: new Date(cursor).toISOString().slice(0, 10) });
  }
  return { days };
}

function matches(value, filter) {
  if (filter && typeof filter === 'object' && !(filter instanceof Date)) {
    return Object.entries(filter).every(([op, limit]) => {
      if (op === '$lte') return value != null && value <= limit;
      if (op === '$gt') return value > limit;
      if (op === '$ne') return value != limit;
      return true;
    });
  }
  return value == filter;
}

function matchesQuery(row, query) {
  return Object.entries(query).every(([key, value]) =>
    key === '$or'
      ? value.some((part) => matchesQuery(row, part))
      : matches(row[key], value),
  );
}

function setup() {
  const rows = new Map();
  const user = {
    id: CONTEXT.userId,
    timezone: CONTEXT.timezone,
    deletionState: 'active',
    notificationPlanLeaseToken: null,
  };
  const birth = {
    ownerUserId: CONTEXT.userId,
    chartId: CONTEXT.chartId,
    customerId: CONTEXT.customerId,
    chartResultExpiresAt: null,
  };
  const connection = {
    execute: jest.fn(async (sql) =>
      sql.includes('pg_try_advisory') ? [{ locked: true }] : [],
    ),
  };
  const em = {
    findOne: jest.fn(async (entity, query, options = {}) => {
      if (entity === User) return user;
      if (entity === BirthData) return birth;
      const matching = [...rows.values()].filter((row) =>
        matchesQuery(row, query),
      );
      const orders = Object.entries(options.orderBy ?? {});
      matching.sort((a, b) => {
        for (const [field, order] of orders) {
          const difference =
            a[field] < b[field] ? -1 : a[field] > b[field] ? 1 : 0;
          if (difference) return order === 'DESC' ? -difference : difference;
        }
        return 0;
      });
      return matching[0] ?? null;
    }),
    upsert: jest.fn(async (_entity, value) => {
      if (!rows.has(value.cacheKey))
        rows.set(value.cacheKey, { id: `cache-${rows.size}`, ...value });
      return rows.get(value.cacheKey);
    }),
    nativeUpdate: jest.fn(async (entity, query, patch) => {
      if (entity === User) return 1;
      const matched = [...rows.values()].filter((row) =>
        matchesQuery(row, query),
      );
      matched.forEach((row) => Object.assign(row, patch));
      return matched.length;
    }),
    remove: jest.fn((row) => rows.delete(row.cacheKey)),
    flush: jest.fn().mockResolvedValue(undefined),
    execute: jest.fn(async (sql, params) => {
      if (sql.includes('notification_plan_wakeup_at')) {
        if (user.notificationPlanLeaseToken == null) {
          user.notificationNextPlanAt = params[0];
          user.notificationPlanWakeupAt = null;
        } else user.notificationPlanWakeupAt = params[1];
      }
      return [];
    }),
    getConnection: () => connection,
    getTransactionContext: () => ({}),
  };
  em.fork = () => em;
  em.transactional = (callback) => callback(em);
  const vedic = {
    personalizedCalendar: jest.fn(async (input) =>
      monthResult(input.from, input.to),
    ),
  };
  const identity = {
    getOrHeal: jest.fn().mockResolvedValue({
      customerId: CONTEXT.customerId,
      chartId: CONTEXT.chartId,
    }),
  };
  const logger = { warn: jest.fn() };
  const config = { notifications: { calendarRefreshIntervalSeconds: 15 } };
  return {
    rows,
    user,
    birth,
    em,
    connection,
    vedic,
    identity,
    logger,
    config,
    cache: new CalendarMonthCacheService(em, vedic, identity, logger, config),
  };
}

describe('CalendarMonthCacheService', () => {
  beforeEach(() => {
    jest.useFakeTimers();
    jest.setSystemTime(NOW);
  });
  afterEach(() => jest.useRealTimers());

  it('queues a complete month once without computing it and preserves an existing retry', async () => {
    const { cache, rows, vedic, em } = setup();
    expect(await cache.queueMonth(CONTEXT, '2026-10')).toBeNull();
    const row = [...rows.values()][0];
    row.nextAttemptAt = new Date(NOW.getTime() + 60_000);
    row.attempts = 1;
    expect(await cache.queueMonth(CONTEXT, '2026-10')).toBeNull();
    expect(em.upsert).toHaveBeenCalledTimes(1);
    expect(vedic.personalizedCalendar).not.toHaveBeenCalled();
    expect(row.request.input).toEqual({
      customerId: 'customer',
      chartId: 'chart',
      from: '2026-10-01',
      to: '2026-10-31',
      mode: 'vedic',
      language: 'vi',
      currentTimezone: CONTEXT.timezone,
    });
    expect(row.nextAttemptAt).toEqual(new Date(NOW.getTime() + 60_000));
  });

  it('keys snapshots by owner, chart revision, timezone, mode, locale and month', async () => {
    const { cache, rows } = setup();
    for (const patch of [
      {},
      { userId: 'other' },
      { chartId: 'other' },
      { customerId: 'other' },
      { sourceRevision: NOW.toISOString() },
      { timezone: 'UTC' },
      { mode: 'western' },
      { language: 'en' },
    ]) {
      await cache.queueMonth({ ...CONTEXT, ...patch }, '2026-10');
    }
    await cache.queueMonth(CONTEXT, '2026-11');
    expect(rows.size).toBe(9);
  });

  it('uses leap-year month boundaries', async () => {
    const { cache, rows } = setup();
    await cache.queueMonth(CONTEXT, '2028-02');
    expect([...rows.values()][0].request.input.to).toBe('2028-02-29');
  });

  it('promotes next-month work at local rollover without resetting its retry', async () => {
    const { cache, rows } = setup();
    await cache.queueMonth(CONTEXT, '2026-11');
    const row = [...rows.values()][0];
    expect(row.priority).toBe(1);
    const retry = new Date('2026-11-01T03:00:00Z');
    row.nextAttemptAt = retry;
    await cache.queueMonth(
      CONTEXT,
      '2026-11',
      new Date('2026-10-31T17:00:00Z'),
    );
    expect(row.priority).toBe(0);
    expect(row.nextAttemptAt).toBe(retry);
  });

  it('computes then serves the API from DB without Core calls or identity healing', async () => {
    const { cache, rows, vedic, identity, user } = setup();
    const input = { from: '2026-10-05', to: '2026-10-08' };
    const result = await cache.getRange(CONTEXT.userId, input);
    expect(result.days.map((day) => day.date)).toEqual([
      '2026-10-05',
      '2026-10-06',
      '2026-10-07',
      '2026-10-08',
    ]);
    expect(vedic.personalizedCalendar).toHaveBeenCalledTimes(1);
    expect(vedic.personalizedCalendar.mock.calls[0][0]).toEqual(
      expect.objectContaining({
        from: '2026-10-01',
        to: '2026-10-31',
        currentTimezone: CONTEXT.timezone,
        mode: 'vedic',
        language: 'vi',
      }),
    );
    expect(vedic.personalizedCalendar.mock.calls[0][1].deadline).toBe(
      NOW.getTime() + 30_000,
    );
    expect([...rows.values()][0].nextAttemptAt).toBeNull();
    expect(user.notificationNextPlanAt).toEqual(NOW);
    identity.getOrHeal.mockClear();
    vedic.personalizedCalendar.mockClear();
    expect(await cache.getRange(CONTEXT.userId, input)).toEqual(result);
    expect(identity.getOrHeal).not.toHaveBeenCalled();
    expect(vedic.personalizedCalendar).not.toHaveBeenCalled();
  });

  it('combines cached months and filters a 35-day range that spans three months', async () => {
    const { cache, rows, vedic } = setup();
    for (const month of ['2026-09', '2026-10', '2026-11']) {
      await cache.queueMonth(CONTEXT, month);
      const row = [...rows.values()].find((row) => row.request.month === month);
      row.result = monthResult(row.request.input.from, row.request.input.to);
      row.nextAttemptAt = null;
    }
    const result = await cache.getRange(CONTEXT.userId, {
      from: '2026-09-28',
      to: '2026-11-01',
    });
    expect(result.days).toHaveLength(35);
    expect(result.days[0].date).toBe('2026-09-28');
    expect(result.days[34].date).toBe('2026-11-01');
    expect(vedic.personalizedCalendar).not.toHaveBeenCalled();
  });

  it('heals missing owned identifiers once before retrying a cache miss', async () => {
    const { cache, birth, identity, vedic } = setup();
    birth.customerId = undefined;
    identity.getOrHeal.mockImplementation(async () => {
      birth.customerId = CONTEXT.customerId;
      return { customerId: CONTEXT.customerId, chartId: CONTEXT.chartId };
    });
    await expect(
      cache.getRange(CONTEXT.userId, { from: '2026-10-01', to: '2026-10-01' }),
    ).resolves.toMatchObject({ days: [{ date: '2026-10-01' }] });
    expect(identity.getOrHeal).toHaveBeenCalledTimes(1);
    expect(vedic.personalizedCalendar).toHaveBeenCalledTimes(1);
  });

  it('requires an active account before reading cached calendar content', async () => {
    const { cache, user, identity, vedic } = setup();
    user.deletionState = 'deletion_pending';
    await expect(
      cache.getRange(CONTEXT.userId, { from: '2026-10-01', to: '2026-10-01' }),
    ).rejects.toMatchObject({ code: 'AUTH-009' });
    expect(identity.getOrHeal).not.toHaveBeenCalled();
    expect(vedic.personalizedCalendar).not.toHaveBeenCalled();
  });

  it('requeues an expired snapshot and clears only that expired result', async () => {
    const { cache, rows } = setup();
    await cache.queueMonth(CONTEXT, '2026-10');
    const row = [...rows.values()][0];
    row.result = monthResult('2026-10-01', '2026-10-31');
    row.nextAttemptAt = null;
    row.expiresAt = NOW;
    await expect(cache.queueMonth(CONTEXT, '2026-10')).resolves.toBeNull();
    expect(row.result).toBeNull();
    expect(row.nextAttemptAt).toEqual(NOW);
    expect(row.expiresAt.getTime()).toBeGreaterThan(NOW.getTime());
  });

  it('returns immediately when another process holds the global compute lock', async () => {
    const { cache, connection, vedic } = setup();
    await cache.queueMonth(CONTEXT, '2026-10');
    connection.execute.mockResolvedValue([{ locked: false }]);
    expect(await cache.refreshPending()).toBe(0);
    expect(vedic.personalizedCalendar).not.toHaveBeenCalled();
    expect(connection.execute).toHaveBeenCalledWith(
      'select pg_try_advisory_xact_lock(?, ?) as locked',
      expect.any(Array),
      'all',
      expect.anything(),
    );
  });

  it('releases its transaction and database connection before calling Core', async () => {
    const { cache, em, vedic, rows } = setup();
    let activeTransactions = 0;
    em.transactional = async (callback) => {
      activeTransactions++;
      try {
        return await callback(em);
      } finally {
        activeTransactions--;
      }
    };
    await cache.queueMonth(CONTEXT, '2026-10');
    vedic.personalizedCalendar.mockImplementation(async (input) => {
      expect(activeTransactions).toBe(0);
      return monthResult(input.from, input.to);
    });
    await cache.refreshPending(1);
    expect([...rows.values()][0].result).not.toBeNull();
  });

  it('processes current month first, at most one background month per configured interval', async () => {
    const { cache, vedic } = setup();
    for (const month of ['2026-11', '2026-12', '2026-10', '2027-01'])
      await cache.queueMonth(CONTEXT, month);
    expect(await cache.refreshPending(50)).toBe(1);
    expect(await cache.refreshPending(50)).toBe(0);
    jest.setSystemTime(new Date(NOW.getTime() + 15_000));
    expect(await cache.refreshPending(50)).toBe(1);
    jest.setSystemTime(new Date(NOW.getTime() + 30_000));
    expect(await cache.refreshPending(50)).toBe(1);
    expect(
      vedic.personalizedCalendar.mock.calls.map(([input]) => input.from),
    ).toEqual(['2026-10-01', '2026-11-01', '2026-12-01']);
  });

  it('persists exponential per-month backoff and global outage cooldown across service instances', async () => {
    const { cache, rows, em, vedic, identity, logger, config } = setup();
    await cache.queueMonth(CONTEXT, '2026-10');
    await cache.queueMonth(CONTEXT, '2026-11');
    vedic.personalizedCalendar.mockRejectedValue(
      new Error('sensitive partner payload'),
    );
    expect(await cache.refreshPending()).toBe(1);
    const row = [...rows.values()].find(
      (row) => row.request.month === '2026-10',
    );
    expect(row.attempts).toBe(1);
    expect(row.nextAttemptAt).toEqual(new Date(NOW.getTime() + 60_000));
    expect(row.result).toBeNull();
    const restarted = new CalendarMonthCacheService(
      em,
      vedic,
      identity,
      logger,
      config,
    );
    expect(await restarted.refreshPending()).toBe(0);
    expect(vedic.personalizedCalendar).toHaveBeenCalledTimes(1);
    expect(JSON.stringify(logger.warn.mock.calls)).not.toContain('sensitive');
    jest.setSystemTime(new Date(NOW.getTime() + 60_000));
    expect(await restarted.refreshPending(1)).toBe(1);
    expect(row.attempts).toBe(2);
    expect(row.nextAttemptAt).toEqual(new Date(NOW.getTime() + 180_000));
  });

  it('rejects incomplete months rather than caching success', async () => {
    const { cache, rows, vedic } = setup();
    await cache.queueMonth(CONTEXT, '2026-10');
    vedic.personalizedCalendar.mockResolvedValue({ days: [] });
    await cache.refreshPending(1);
    expect([...rows.values()][0].result).toBeNull();
    expect([...rows.values()][0].attempts).toBe(1);
  });

  it.each(['duplicate', 'malformed'])(
    'rejects a %s response date even when the day count matches',
    async (kind) => {
      const { cache, rows, vedic } = setup();
      await cache.queueMonth(CONTEXT, '2026-10');
      const result = monthResult('2026-10-01', '2026-10-31');
      result.days[5].date =
        kind === 'duplicate' ? result.days[4].date : '2026-10-1';
      vedic.personalizedCalendar.mockResolvedValue(result);
      await cache.refreshPending(1);
      expect([...rows.values()][0].result).toBeNull();
      expect([...rows.values()][0].attempts).toBe(1);
    },
  );

  it.each(['account', 'chart'])(
    'drops %s ownership changes before calling Core',
    async (change) => {
      const { cache, user, birth, rows, vedic } = setup();
      await cache.queueMonth(CONTEXT, '2026-10');
      if (change === 'account') user.deletionState = 'deletion_pending';
      else birth.chartId = 'replacement';
      expect(await cache.refreshPending(1)).toBe(1);
      expect(rows.size).toBe(0);
      expect(vedic.personalizedCalendar).not.toHaveBeenCalled();
    },
  );

  it('discards a response when a chart refresh completes during Core IO', async () => {
    const { cache, birth, rows, vedic, em } = setup();
    await cache.queueMonth(CONTEXT, '2026-10');
    vedic.personalizedCalendar.mockImplementation(async (input) => {
      const ownerReads = em.findOne.mock.calls.filter(
        ([entity]) => entity === User,
      );
      expect(ownerReads.every(([, , options]) => !options.lockMode)).toBe(true);
      birth.chartResultExpiresAt = NOW;
      return monthResult(input.from, input.to);
    });
    await cache.refreshPending(1);
    const row = [...rows.values()][0];
    expect(row.result).toBeNull();
    expect(row.nextAttemptAt).toBeNull();
    expect(row.lastAttemptAt).toEqual(NOW);
    expect(
      em.execute.mock.calls.some(([sql]) =>
        sql.includes('notification_plan_wakeup_at'),
      ),
    ).toBe(false);
  });

  it('requeues an inert month after account recovery restores the same source', async () => {
    const { cache, user, rows, vedic } = setup();
    await cache.queueMonth(CONTEXT, '2026-10');
    vedic.personalizedCalendar.mockImplementationOnce(async (input) => {
      user.deletionState = 'deletion_pending';
      return monthResult(input.from, input.to);
    });
    await cache.refreshPending(1);
    const row = [...rows.values()][0];
    expect(row.result).toBeNull();
    expect(row.nextAttemptAt).toBeNull();
    const lastAttempt = row.lastAttemptAt;

    user.deletionState = 'active';
    jest.setSystemTime(new Date(NOW.getTime() + 15_000));
    await cache.queueMonth(CONTEXT, '2026-10');

    expect(row.nextAttemptAt).toEqual(new Date(NOW.getTime() + 15_000));
    expect(row.lastAttemptAt).toBe(lastAttempt);
    expect(await cache.refreshPending(1)).toBe(1);
    expect(await cache.queueMonth(CONTEXT, '2026-10')).toEqual(
      monthResult('2026-10-01', '2026-10-31'),
    );
    expect(vedic.personalizedCalendar).toHaveBeenCalledTimes(2);
  });

  it.each([
    ['2026-10-31', '2026-10-01'],
    ['2026-10-01', '2026-11-05'],
    ['2026-02-30', '2026-03-01'],
    ['2026-10-01T00:00:00Z', '2026-10-02'],
  ])('rejects invalid or oversized API ranges %s..%s', async (from, to) => {
    const { cache, vedic, identity } = setup();
    await expect(
      cache.getRange(CONTEXT.userId, { from, to }),
    ).rejects.toMatchObject({ code: 'VAL-001' });
    expect(vedic.personalizedCalendar).not.toHaveBeenCalled();
    expect(identity.getOrHeal).not.toHaveBeenCalled();
  });

  it('returns the standard temporary failure during a persisted retry window', async () => {
    const { cache, vedic } = setup();
    vedic.personalizedCalendar.mockRejectedValue(new Error('unavailable'));
    await expect(
      cache.getRange(CONTEXT.userId, { from: '2026-10-01', to: '2026-10-31' }),
    ).rejects.toMatchObject({ code: 'AI-001', status: 503 });
    await expect(
      cache.getRange(CONTEXT.userId, { from: '2026-10-01', to: '2026-10-31' }),
    ).rejects.toBeInstanceOf(AppException);
    expect(vedic.personalizedCalendar).toHaveBeenCalledTimes(1);
  });

  it('bounds cleanup to one indexed page', async () => {
    const { cache, em } = setup();
    await cache.cleanup(NOW);
    expect(em.execute).toHaveBeenCalledWith(
      expect.stringContaining('limit 1000'),
      [NOW, NOW],
    );
  });

  it('preserves foreground priority when the planner also requests the same month', async () => {
    const { cache, rows, vedic } = setup();
    await cache.queueMonth(CONTEXT, '2026-10');
    await cache.queueMonth(CONTEXT, '2026-11', NOW, true);
    await cache.queueMonth(CONTEXT, '2026-11');
    expect(
      [...rows.values()].find((row) => row.request.month === '2026-11')
        .priority,
    ).toBe(-1);
    await cache.refreshPending();
    expect(vedic.personalizedCalendar.mock.calls[0][0].from).toBe('2026-11-01');
  });

  it('wakes the planner durably when a calendar becomes ready during its active lease', async () => {
    const { cache, user } = setup();
    user.notificationPlanLeaseToken = 'planning';
    user.notificationNextPlanAt = new Date(NOW.getTime() + 600_000);
    await cache.queueMonth(CONTEXT, '2026-10');
    await cache.refreshPending(1);
    expect(user.notificationNextPlanAt).toEqual(
      new Date(NOW.getTime() + 600_000),
    );
    expect(user.notificationPlanWakeupAt).toEqual(NOW);
  });

  it('prevents another replica from computing while the persisted lease is active', async () => {
    const { cache, rows, em, vedic, identity, logger, config } = setup();
    await cache.queueMonth(CONTEXT, '2026-10');
    await cache.queueMonth(CONTEXT, '2026-11');
    let release;
    vedic.personalizedCalendar.mockImplementationOnce(
      (input) =>
        new Promise((resolve) => {
          release = () => resolve(monthResult(input.from, input.to));
        }),
    );
    const first = cache.refreshPending(1);
    while (!release) await Promise.resolve();
    const other = new CalendarMonthCacheService(
      em,
      vedic,
      identity,
      logger,
      config,
    );
    jest.setSystemTime(new Date(NOW.getTime() + 20_000));
    expect(await other.refreshPending(1)).toBe(0);
    expect(vedic.personalizedCalendar).toHaveBeenCalledTimes(1);
    expect([...rows.values()][0].refreshLeaseToken).toBeTruthy();
    release();
    await first;
    expect([...rows.values()][0].refreshLeaseToken).toBeNull();
  });
});
