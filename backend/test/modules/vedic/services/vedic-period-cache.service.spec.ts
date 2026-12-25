// @ts-nocheck
import { createHash } from 'node:crypto';
import { jest } from '@jest/globals';
import { LockMode } from '@mikro-orm/postgresql';
import { VedicPeriodCacheService } from '@/modules/vedic/services/vedic-period-cache.service';
import { NotificationPeriodCache } from '@/modules/notifications/entities/notification-period-cache.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { User } from '@/modules/users/entities/user.entity';
import { Language } from '@common/enums';

const INPUT = {
  chartId: 'chart-1',
  antarPlanet: 'North Node',
  antarStartDate: '2026-01-01',
  antarEndDate: '2028-01-01',
  mode: 'western',
};
const CONTEXT = {
  userId: 'user-1',
  language: Language.VI,
  accountLanguage: Language.VI,
  chartResultExpiresAt: new Date('2026-11-01T00:00:00.000Z'),
};
const CORE_RESULT = {
  pratyantardasas: [
    {
      planet: 'South Node',
      startDate: '2026-10-18',
      endDate: '2026-11-01',
      meaning: {
        en: 'Use your natal strengths.',
        vi: 'Phát huy thế mạnh lá số.',
      },
    },
  ],
};

const RESULT = {
  pratyantardasas: CORE_RESULT.pratyantardasas.map((period) => ({
    ...period,
    meaning: { vi: period.meaning.vi },
  })),
};
const EN_RESULT = {
  pratyantardasas: CORE_RESULT.pratyantardasas.map((period) => ({
    ...period,
    meaning: { en: period.meaning.en },
  })),
};

function setup() {
  const rows = new Map();
  const users = new Map([
    [CONTEXT.userId, { deletionState: 'active', language: Language.VI }],
  ]);
  const births = new Map([[CONTEXT.userId, { ...INPUT, ...CONTEXT }]]);
  const em = {
    fork: jest.fn(),
    transactional: jest.fn(async (work) => work(em)),
    findOne: jest.fn(async (entity, where) => {
      if (entity === User) return users.get(where.id) ?? null;
      if (entity === BirthData) return births.get(where.ownerUserId) ?? null;
      const row = rows.get(where.cacheKey);
      return row &&
        row.userId === where.userId &&
        row.language === where.language &&
        row.expiresAt > where.expiresAt.$gt
        ? row
        : null;
    }),
    upsert: jest.fn(async (_entity, row) => {
      rows.set(row.cacheKey, row);
    }),
    nativeDelete: jest.fn(async (_entity, where) => {
      for (const [key, row] of rows) {
        if (
          row.userId === where.userId &&
          row.language !== where.$or[0].language.$ne
        )
          rows.delete(key);
      }
    }),
    execute: jest.fn().mockResolvedValue([]),
  };
  em.fork.mockReturnValue(em);
  const vedic = {
    computePratyantardasha: jest.fn().mockResolvedValue(CORE_RESULT),
  };
  return {
    rows,
    users,
    births,
    em,
    vedic,
    service: new VedicPeriodCacheService(em, vedic),
  };
}

async function flushMicrotasks() {
  for (let i = 0; i < 5; i++) await Promise.resolve();
}

describe('VedicPeriodCacheService personalized periods', () => {
  it('bypasses unexpired v3 personalized rows and reuses the validated contract cache across locale replacement', async () => {
    const ctx = setup();
    const legacyKey = createHash('sha256')
      .update(
        JSON.stringify({
          version: 3,
          userId: CONTEXT.userId,
          sourceSnapshot: CONTEXT.chartResultExpiresAt.getTime(),
          antarPlanet: INPUT.antarPlanet,
          antarStartDate: INPUT.antarStartDate,
          antarEndDate: INPUT.antarEndDate,
          chartId: INPUT.chartId,
          mode: INPUT.mode,
        }),
      )
      .digest('hex');
    ctx.rows.set(legacyKey, {
      cacheKey: legacyKey,
      userId: CONTEXT.userId,
      language: Language.VI,
      result: {
        pratyantardasas: [
          {
            ...RESULT.pratyantardasas[0],
            meaning: { vi: 'Old meaning before parent-window verification' },
          },
        ],
      },
      expiresAt: new Date(Date.now() + 7 * 86_400_000),
    });

    expect(await ctx.service.computePratyantardasha(INPUT, CONTEXT)).toEqual(
      RESULT,
    );
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledTimes(1);
    const savedKey = ctx.em.upsert.mock.calls[0][1].cacheKey;
    expect(savedKey).not.toBe(legacyKey);
    const second = new VedicPeriodCacheService(ctx.em, ctx.vedic);
    expect(await second.computePratyantardasha(INPUT, CONTEXT)).toEqual(RESULT);
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledTimes(1);

    const english = { ...CONTEXT, language: Language.EN };
    expect(await second.computePratyantardasha(INPUT, english)).toEqual(
      EN_RESULT,
    );
    expect(await second.computePratyantardasha(INPUT, english)).toEqual(
      EN_RESULT,
    );
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledTimes(2);
    expect([...ctx.rows.values()]).toEqual([
      expect.objectContaining({
        cacheKey: savedKey,
        language: Language.EN,
        result: EN_RESULT,
      }),
    ]);
  });

  it('saves only the account locale and reuses a fresh DB entry across instances', async () => {
    const ctx = setup();
    expect(await ctx.service.computePratyantardasha(INPUT, CONTEXT)).toEqual(
      RESULT,
    );
    const second = new VedicPeriodCacheService(ctx.em, ctx.vedic);
    expect(await second.computePratyantardasha(INPUT, CONTEXT)).toEqual(RESULT);
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledTimes(1);
    expect([...ctx.rows.values()][0]).toEqual(
      expect.objectContaining({
        userId: CONTEXT.userId,
        language: Language.VI,
        result: RESULT,
        expiresAt: expect.any(Date),
      }),
    );
    expect(ctx.em.findOne).toHaveBeenCalledWith(
      NotificationPeriodCache,
      expect.objectContaining({
        userId: CONTEXT.userId,
        language: Language.VI,
        expiresAt: { $gt: expect.any(Date) },
      }),
      { fields: ['result'] },
    );
    expect(ctx.em.transactional).toHaveBeenCalledTimes(1);
    expect([...ctx.rows.values()][0].expiresAt.getTime()).toBeGreaterThan(
      Date.now() + 6 * 86_400_000,
    );
  });

  it('refreshes expired data synchronously and serves the saved refresh next time', async () => {
    const ctx = setup();
    await ctx.service.computePratyantardasha(INPUT, CONTEXT);
    const row = [...ctx.rows.values()][0];
    row.expiresAt = new Date(0);
    const refreshed = {
      pratyantardasas: [{ ...RESULT.pratyantardasas[0], planet: 'Mars' }],
    };
    ctx.vedic.computePratyantardasha.mockResolvedValue(refreshed);
    expect(await ctx.service.computePratyantardasha(INPUT, CONTEXT)).toEqual(
      refreshed,
    );
    expect(await ctx.service.computePratyantardasha(INPUT, CONTEXT)).toEqual(
      refreshed,
    );
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledTimes(2);
    expect(ctx.em.upsert).toHaveBeenCalledTimes(2);
  });

  it.each([
    ['chart', { chartId: 'chart-2' }, {}],
    ['owner', {}, { userId: 'user-2' }],
    ['mode', { mode: 'vedic' }, {}],
    ['inferred mode', { mode: undefined }, {}],
    ['parent', { antarPlanet: 'Mars' }, {}],
    ['start', { antarStartDate: '2026-02-01' }, {}],
    ['end', { antarEndDate: '2029-01-01' }, {}],
    [
      'snapshot',
      {},
      { chartResultExpiresAt: new Date('2026-11-02T00:00:00Z') },
    ],
  ])('separates %s context', async (_label, inputChange, contextChange) => {
    const ctx = setup();
    await ctx.service.computePratyantardasha(INPUT, CONTEXT);
    const nextInput = { ...INPUT, ...inputChange };
    const nextContext = { ...CONTEXT, ...contextChange };
    ctx.users.set(nextContext.userId, {
      deletionState: 'active',
      language: Language.VI,
    });
    ctx.births.set(nextContext.userId, { ...nextInput, ...nextContext });
    await ctx.service.computePratyantardasha(nextInput, nextContext);
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledTimes(2);
    expect(ctx.rows.size).toBe(2);
  });

  it('preserves an omitted owned mode for Core chart inference', async () => {
    const ctx = setup();
    const { mode, ...input } = INPUT;
    await ctx.service.computePratyantardasha(input, CONTEXT);
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledWith(
      input,
      expect.any(AbortSignal),
    );
    expect(
      ctx.vedic.computePratyantardasha.mock.calls[0][0],
    ).not.toHaveProperty('mode');
  });

  it('accepts a missing legacy snapshot stamp and rechecks it before caching', async () => {
    const ctx = setup();
    const context = {
      userId: CONTEXT.userId,
      language: Language.VI,
      accountLanguage: Language.VI,
    };
    ctx.births.set(context.userId, { chartId: INPUT.chartId });
    await ctx.service.computePratyantardasha(INPUT, context);
    await ctx.service.computePratyantardasha(INPUT, context);
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledTimes(1);
  });

  it('refuses chart-specific inputs without an explicit owner', async () => {
    const ctx = setup();
    await expect(
      ctx.service.computePratyantardasha(INPUT),
    ).rejects.toMatchObject({ code: 'RES-002' });
    expect(ctx.vedic.computePratyantardasha).not.toHaveBeenCalled();
    expect(ctx.em.upsert).not.toHaveBeenCalled();
  });

  it('isolates anonymous rows and applies the legacy vedic default without a chart', async () => {
    const ctx = setup();
    const { chartId, mode, ...input } = INPUT;
    expect(await ctx.service.computePratyantardasha(input)).toEqual(
      CORE_RESULT,
    );
    await ctx.service.computePratyantardasha(input);
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledTimes(1);
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledWith(
      {
        ...input,
        mode: 'vedic',
      },
      expect.any(AbortSignal),
    );
    expect([...ctx.rows.values()][0].userId).toBeNull();
    expect([...ctx.rows.values()][0].language).toBeNull();
    expect(ctx.em.transactional).not.toHaveBeenCalled();
  });

  it('refetches on language switches and replaces prior-locale rows without growing the account cache', async () => {
    const ctx = setup();
    await ctx.service.computePratyantardasha(INPUT, CONTEXT);
    const originalKey = [...ctx.rows.keys()][0];
    ctx.rows.set('old-window', {
      ...ctx.rows.get(originalKey),
      cacheKey: 'old-window',
    });
    ctx.rows.set('legacy-owned', {
      ...ctx.rows.get(originalKey),
      cacheKey: 'legacy-owned',
      language: null,
      result: CORE_RESULT,
    });
    ctx.rows.set('another-account', {
      ...ctx.rows.get(originalKey),
      cacheKey: 'another-account',
      userId: 'user-2',
    });
    ctx.users.set(CONTEXT.userId, {
      deletionState: 'active',
      language: Language.EN,
    });
    const english = {
      ...CONTEXT,
      language: Language.EN,
      accountLanguage: Language.EN,
    };
    expect(await ctx.service.computePratyantardasha(INPUT, english)).toEqual(
      EN_RESULT,
    );
    expect(await ctx.service.computePratyantardasha(INPUT, english)).toEqual(
      EN_RESULT,
    );
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledTimes(2);
    expect(
      [...ctx.rows.values()].filter((row) => row.userId === CONTEXT.userId),
    ).toEqual([
      expect.objectContaining({
        cacheKey: originalKey,
        language: Language.EN,
        result: EN_RESULT,
      }),
    ]);
    expect(ctx.rows.has('another-account')).toBe(true);
    ctx.users.set(CONTEXT.userId, {
      deletionState: 'active',
      language: Language.VI,
    });
    expect(await ctx.service.computePratyantardasha(INPUT, CONTEXT)).toEqual(
      RESULT,
    );
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledTimes(3);
    expect(
      [...ctx.rows.values()].filter((row) => row.userId === CONTEXT.userId),
    ).toEqual([
      expect.objectContaining({
        cacheKey: originalKey,
        language: Language.VI,
        result: RESULT,
      }),
    ]);
  });

  it('preserves the previous locale when Core fails during a language switch', async () => {
    const ctx = setup();
    await ctx.service.computePratyantardasha(INPUT, CONTEXT);
    const saved = [...ctx.rows.values()][0];
    ctx.users.set(CONTEXT.userId, {
      deletionState: 'active',
      language: Language.EN,
    });
    ctx.vedic.computePratyantardasha.mockRejectedValueOnce(
      new Error('Core unavailable'),
    );
    await expect(
      ctx.service.computePratyantardasha(INPUT, {
        ...CONTEXT,
        language: Language.EN,
        accountLanguage: Language.EN,
      }),
    ).rejects.toThrow('Core unavailable');
    expect([...ctx.rows.values()]).toEqual([saved]);
    expect(ctx.em.nativeDelete).toHaveBeenCalledTimes(1);
  });

  it('separates in-flight locales and rejects an old language response after a switch', async () => {
    const ctx = setup();
    let finish;
    ctx.vedic.computePratyantardasha.mockImplementationOnce(
      () =>
        new Promise((resolve) => {
          finish = resolve;
        }),
    );
    const first = ctx.service.computePratyantardasha(INPUT, CONTEXT);
    const oldLanguageRejected = expect(first).rejects.toMatchObject({
      code: 'RES-002',
    });
    await flushMicrotasks();
    ctx.users.set(CONTEXT.userId, {
      deletionState: 'active',
      language: Language.EN,
    });
    const second = ctx.service.computePratyantardasha(INPUT, {
      ...CONTEXT,
      language: Language.EN,
      accountLanguage: Language.EN,
    });
    await flushMicrotasks();
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledTimes(2);
    expect(await second).toEqual(EN_RESULT);
    finish(CORE_RESULT);
    await oldLanguageRejected;
    expect([...ctx.rows.values()]).toEqual([
      expect.objectContaining({ language: Language.EN, result: EN_RESULT }),
    ]);
    expect(ctx.em.upsert).toHaveBeenCalledTimes(1);
  });

  it('does not coalesce different requested locales while the account language is unchanged', async () => {
    const ctx = setup();
    let finish;
    ctx.vedic.computePratyantardasha.mockImplementationOnce(
      () =>
        new Promise((resolve) => {
          finish = resolve;
        }),
    );
    const vietnamese = ctx.service.computePratyantardasha(INPUT, CONTEXT);
    await flushMicrotasks();
    const english = ctx.service.computePratyantardasha(INPUT, {
      ...CONTEXT,
      language: Language.EN,
    });
    await flushMicrotasks();
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledTimes(2);
    expect(await english).toEqual(EN_RESULT);
    finish(CORE_RESULT);
    expect(await vietnamese).toEqual(RESULT);
    expect([...ctx.rows.values()]).toEqual([
      expect.objectContaining({ language: Language.VI, result: RESULT }),
    ]);
    expect(ctx.users.get(CONTEXT.userId).language).toBe(Language.VI);
  });

  it('does not overwrite or extend expired data after upstream failure, and retries later', async () => {
    const ctx = setup();
    await ctx.service.computePratyantardasha(INPUT, CONTEXT);
    const row = [...ctx.rows.values()][0];
    row.expiresAt = new Date(0);
    ctx.vedic.computePratyantardasha.mockRejectedValueOnce(
      new Error('Core unavailable'),
    );
    await expect(
      ctx.service.computePratyantardasha(INPUT, CONTEXT),
    ).rejects.toThrow('Core unavailable');
    expect(ctx.em.upsert).toHaveBeenCalledTimes(1);
    expect([...ctx.rows.values()][0]).toEqual(row);
    expect(row.expiresAt).toEqual(new Date(0));
    await ctx.service.computePratyantardasha(INPUT, CONTEXT);
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledTimes(3);
  });

  it('coalesces concurrent misses for the same owner and snapshot', async () => {
    const ctx = setup();
    let finish;
    ctx.vedic.computePratyantardasha.mockImplementationOnce(
      () =>
        new Promise((resolve) => {
          finish = resolve;
        }),
    );
    const first = ctx.service.computePratyantardasha(INPUT, CONTEXT);
    const second = ctx.service.computePratyantardasha(INPUT, CONTEXT);
    await flushMicrotasks();
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledTimes(1);
    expect(ctx.em.transactional).not.toHaveBeenCalled();
    finish(CORE_RESULT);
    expect(await Promise.all([first, second])).toEqual([RESULT, RESULT]);
    expect(ctx.em.upsert).toHaveBeenCalledTimes(1);
  });

  it.each(['missing', 'deletion_pending', 'purging'])(
    'prevents a late Core response from writing after account state becomes %s',
    async (state) => {
      const ctx = setup();
      let finish;
      ctx.vedic.computePratyantardasha.mockImplementationOnce(
        () =>
          new Promise((resolve) => {
            finish = resolve;
          }),
      );
      const request = ctx.service.computePratyantardasha(INPUT, CONTEXT);
      const rejected = expect(request).rejects.toMatchObject({
        code: 'AUTH-009',
      });
      await flushMicrotasks();
      if (state === 'missing') ctx.users.delete(CONTEXT.userId);
      else ctx.users.set(CONTEXT.userId, { deletionState: state });
      finish(CORE_RESULT);
      await rejected;
      expect(ctx.em.upsert).not.toHaveBeenCalled();
      expect(ctx.em.findOne).toHaveBeenCalledWith(
        User,
        { id: CONTEXT.userId },
        {
          fields: ['id', 'deletionState', 'language'],
          lockMode: LockMode.PESSIMISTIC_WRITE,
          refresh: true,
        },
      );
    },
  );

  it.each([
    null,
    { chartId: 'chart-2', chartResultExpiresAt: CONTEXT.chartResultExpiresAt },
    {
      chartId: INPUT.chartId,
      chartResultExpiresAt: new Date('2026-11-02T00:00:00Z'),
    },
  ])(
    'prevents a late response from writing under changed or missing birth data: %j',
    async (birth) => {
      const ctx = setup();
      let finish;
      ctx.vedic.computePratyantardasha.mockImplementationOnce(
        () =>
          new Promise((resolve) => {
            finish = resolve;
          }),
      );
      const request = ctx.service.computePratyantardasha(INPUT, CONTEXT);
      const rejected = expect(request).rejects.toMatchObject({
        code: 'RES-002',
      });
      await flushMicrotasks();
      ctx.births.set(CONTEXT.userId, birth);
      finish(CORE_RESULT);
      await rejected;
      expect(ctx.em.upsert).not.toHaveBeenCalled();
      expect(ctx.em.findOne).toHaveBeenCalledWith(
        BirthData,
        { ownerUserId: CONTEXT.userId },
        {
          fields: ['chartId', 'chartResultExpiresAt'],
          refresh: true,
        },
      );
    },
  );
});
