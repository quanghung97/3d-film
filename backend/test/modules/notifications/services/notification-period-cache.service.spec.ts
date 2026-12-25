// @ts-nocheck
import { jest } from '@jest/globals';
import { NotificationPeriodCacheService } from '@/modules/notifications/services/notification-period-cache.service';

const input = {
  antarPlanet: 'Saturn',
  antarStartDate: '2026-01-01',
  antarEndDate: '2028-01-01',
  mode: 'vedic',
};
const result = {
  pratyantardasas: [
    { planet: 'Ketu', startDate: '2026-10-18', endDate: '2026-11-01' },
  ],
};

function setup() {
  const rows = new Map();
  const em = {
    fork: jest.fn(),
    findOne: jest.fn(async (_entity, where) => {
      const row = rows.get(where.cacheKey);
      return row && row.expiresAt > where.expiresAt.$gt ? row : null;
    }),
    upsert: jest.fn(async (_entity, row) => {
      rows.set(row.cacheKey, row);
    }),
    execute: jest.fn().mockResolvedValue([]),
  };
  em.fork.mockReturnValue(em);
  const vedic = { computePratyantardasha: jest.fn().mockResolvedValue(result) };
  return {
    rows,
    em,
    vedic,
    service: new NotificationPeriodCacheService(em, vedic),
  };
}

describe('NotificationPeriodCacheService', () => {
  it('reuses a database result across worker service instances', async () => {
    const ctx = setup();
    expect(await ctx.service.computePratyantardasha(input)).toEqual(result);
    const second = new NotificationPeriodCacheService(ctx.em, ctx.vedic);
    expect(await second.computePratyantardasha(input)).toEqual(result);
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledTimes(1);
  });

  it('refreshes an expired value', async () => {
    const ctx = setup();
    await ctx.service.computePratyantardasha(input);
    for (const row of ctx.rows.values()) row.expiresAt = new Date(0);
    await ctx.service.computePratyantardasha(input);
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledTimes(2);
    expect([...ctx.rows.values()][0].expiresAt.getTime()).toBeGreaterThan(
      Date.now() + 6 * 86_400_000,
    );
  });

  it.each([
    { mode: 'western' },
    { antarPlanet: 'Mars' },
    { antarStartDate: '2026-02-01' },
    { antarEndDate: '2029-01-01' },
  ])('keys the complete Core input (%j)', async (change) => {
    const ctx = setup();
    await ctx.service.computePratyantardasha(input);
    await ctx.service.computePratyantardasha({ ...input, ...change });
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledTimes(2);
    expect(ctx.rows.size).toBe(2);
  });

  it('uses identical normalized inputs for lookup and Core', async () => {
    const ctx = setup();
    await ctx.service.computePratyantardasha({
      ...input,
      mode: undefined,
      antarPlanet: ' Saturn ',
    });
    await ctx.service.computePratyantardasha(input);
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledTimes(1);
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledWith(
      input,
      expect.any(AbortSignal),
    );
  });

  it('coalesces in-flight calls in one process', async () => {
    const ctx = setup();
    let finish;
    ctx.vedic.computePratyantardasha.mockImplementationOnce(
      () =>
        new Promise((resolve) => {
          finish = resolve;
        }),
    );
    const first = ctx.service.computePratyantardasha(input);
    const second = ctx.service.computePratyantardasha(input);
    await Promise.resolve();
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledTimes(1);
    finish(result);
    expect(await Promise.all([first, second])).toEqual([result, result]);
  });

  it('does not cache a Core failure or retain its rejected in-flight promise', async () => {
    const ctx = setup();
    ctx.vedic.computePratyantardasha.mockRejectedValueOnce(
      new Error('Core unavailable'),
    );
    await expect(ctx.service.computePratyantardasha(input)).rejects.toThrow(
      'Core unavailable',
    );
    expect(ctx.em.upsert).not.toHaveBeenCalled();
    await expect(ctx.service.computePratyantardasha(input)).resolves.toEqual(
      result,
    );
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledTimes(2);
  });

  it('removes expired values in bounded pages', async () => {
    const ctx = setup();
    ctx.em.execute
      .mockResolvedValueOnce([{ id: 'expired' }])
      .mockResolvedValueOnce([]);
    await ctx.service.cleanup();
    expect(ctx.em.execute).toHaveBeenCalledTimes(2);
  });
});
