// @ts-nocheck
import { jest } from '@jest/globals';
import { NotificationUpcomingCacheService } from '@/modules/notifications/services/notification-upcoming-cache.service';
import { NotificationUpcomingCache } from '@/modules/notifications/entities/notification-upcoming-cache.entity';
import { User } from '@/modules/users/entities/user.entity';

const user = {
  id: 'u1',
  notificationPlanVersion: 4,
  timezone: 'UTC',
  language: 'en',
  conversationMode: 'western',
};
const birth = { chartId: 'chart-1', customerId: 'customer-1' };
const cards = [
  {
    id: 'event-1',
    timing: 'future',
    narrativeWindow: { startAtUtc: '2026-10-18T02:00:00Z' },
    title: 'Mars enters Leo',
    chatQuestions: ['Why?'],
    milestones: {},
  },
];
function setup() {
  const rows = new Map();
  const em = {
    fork: jest.fn(),
    transactional: jest.fn(async (work) => work(em)),
    findOne: jest.fn(async (entity, where) => {
      if (entity === User) return { ...user, deletionState: 'active' };
      const row = rows.get(where.cacheKey);
      return row && row.expiresAt > where.expiresAt.$gt ? row : null;
    }),
    upsert: jest.fn(async (_entity, row) => {
      rows.set(row.cacheKey, row);
    }),
    execute: jest.fn().mockResolvedValue([]),
  };
  em.fork.mockReturnValue(em);
  const upcoming = { getForPlanning: jest.fn().mockResolvedValue(cards) };
  return {
    rows,
    em,
    upcoming,
    service: new NotificationUpcomingCacheService(em, upcoming),
  };
}
describe('NotificationUpcomingCacheService', () => {
  it('reuses complete saved snapshots across workers on the next daily plan', async () => {
    const ctx = setup();
    expect(await ctx.service.getForPlanning(user, birth)).toEqual(cards);
    const other = new NotificationUpcomingCacheService(ctx.em, ctx.upcoming);
    expect(await other.getForPlanning(user, birth)).toEqual(cards);
    expect(ctx.upcoming.getForPlanning).toHaveBeenCalledTimes(1);
    expect([...ctx.rows.values()][0].userId).toBe(user.id);
    expect([...ctx.rows.values()][0].expiresAt.getTime()).toBeGreaterThan(
      Date.now() + 47 * 60 * 60_000,
    );
  });

  it.each([
    { notificationPlanVersion: 5 },
    { timezone: 'Asia/Ho_Chi_Minh' },
    { language: 'vi' },
    { conversationMode: 'vedic' },
    { id: 'u2' },
  ])('does not reuse a different source context (%j)', async (change) => {
    const ctx = setup();
    await ctx.service.getForPlanning(user, birth);
    await ctx.service.getForPlanning({ ...user, ...change }, birth);
    expect(ctx.upcoming.getForPlanning).toHaveBeenCalledTimes(2);
  });

  it.each([{ chartId: 'chart-2' }, { customerId: 'customer-2' }])(
    'keys partner identifiers (%j)',
    async (change) => {
      const ctx = setup();
      await ctx.service.getForPlanning(user, birth);
      await ctx.service.getForPlanning(user, { ...birth, ...change });
      expect(ctx.upcoming.getForPlanning).toHaveBeenCalledTimes(2);
    },
  );

  it('refreshes expired snapshots and stores no partial/failed refresh', async () => {
    const ctx = setup();
    await ctx.service.getForPlanning(user, birth);
    for (const row of ctx.rows.values()) row.expiresAt = new Date(0);
    ctx.upcoming.getForPlanning.mockRejectedValueOnce(
      new Error('continuation failed'),
    );
    await expect(ctx.service.getForPlanning(user, birth)).rejects.toThrow(
      'continuation failed',
    );
    expect(ctx.em.upsert).toHaveBeenCalledTimes(1);
    expect([...ctx.rows.values()][0].cards).toEqual(cards);
    await expect(ctx.service.getForPlanning(user, birth)).resolves.toEqual(
      cards,
    );
    expect(ctx.upcoming.getForPlanning).toHaveBeenCalledTimes(3);
  });

  it('stores a successful empty result to avoid repeated Core reads', async () => {
    const ctx = setup();
    ctx.upcoming.getForPlanning.mockResolvedValue([]);
    await ctx.service.getForPlanning(user, birth);
    await ctx.service.getForPlanning(user, birth);
    expect(ctx.upcoming.getForPlanning).toHaveBeenCalledTimes(1);
    expect([...ctx.rows.values()][0].cards).toEqual([]);
  });

  it('reuses normalized defaults instead of creating another cache entry', async () => {
    const ctx = setup();
    ctx.em.findOne.mockImplementation(async (entity, where) => {
      if (entity === User)
        return {
          id: user.id,
          notificationPlanVersion: 0,
          deletionState: 'active',
        };
      return ctx.rows.get(where.cacheKey) ?? null;
    });
    await ctx.service.getForPlanning({ id: user.id }, birth);
    await ctx.service.getForPlanning(
      { ...user, notificationPlanVersion: 0 },
      birth,
    );
    expect(ctx.upcoming.getForPlanning).toHaveBeenCalledTimes(1);
  });

  it.each([
    null,
    { ...user, notificationPlanVersion: 5, deletionState: 'active' },
    { ...user, deletionState: 'purging' },
  ])(
    'does not cache after the account or source changes (%j)',
    async (current) => {
      const ctx = setup();
      ctx.em.findOne.mockImplementation(async (entity) =>
        entity === User ? current : null,
      );
      await ctx.service.getForPlanning(user, birth);
      expect(ctx.em.upsert).not.toHaveBeenCalled();
    },
  );

  it('coalesces equal in-flight requests without keeping a rejected promise', async () => {
    const ctx = setup();
    ctx.upcoming.getForPlanning.mockRejectedValueOnce(new Error('Core down'));
    const first = ctx.service.getForPlanning(user, birth);
    const second = ctx.service.getForPlanning(user, birth);
    const failures = await Promise.allSettled([first, second]);
    expect(failures.every((r) => r.status === 'rejected')).toBe(true);
    expect(ctx.upcoming.getForPlanning).toHaveBeenCalledTimes(1);
    await ctx.service.getForPlanning(user, birth);
    expect(ctx.upcoming.getForPlanning).toHaveBeenCalledTimes(2);
  });

  it('does not read or cache an unavailable chart', async () => {
    const ctx = setup();
    expect(await ctx.service.getForPlanning(user, {})).toEqual([]);
    expect(ctx.upcoming.getForPlanning).not.toHaveBeenCalled();
    expect(ctx.em.upsert).not.toHaveBeenCalled();
  });

  it('cleans up expired snapshots in bounded pages', async () => {
    const ctx = setup();
    ctx.em.execute
      .mockResolvedValueOnce([{ id: 'expired' }])
      .mockResolvedValueOnce([]);
    await ctx.service.cleanup();
    expect(ctx.em.execute).toHaveBeenCalledTimes(2);
  });
});
