// @ts-nocheck
import { jest } from '@jest/globals';
import { RequestContext } from '@mikro-orm/core';
import { EngagementPushTask } from '@/modules/notifications/schedules/engagement-push.task';

const TUESDAY = new Date('2026-06-30T07:00:00Z');
const THURSDAY = new Date('2026-07-02T02:00:00Z');
const MONDAY = new Date('2026-06-29T02:00:00Z');
const user = { id: 'u1', timezone: 'Asia/Ho_Chi_Minh', language: 'vi' };
function setup(users = [user]) {
  const tx = {
    execute: jest.fn(async (_sql, params) => [{ user_id: params[0] }]),
  };
  const em = {
    fork: jest.fn(),
    find: jest.fn().mockResolvedValueOnce(users).mockResolvedValue([]),
    transactional: jest.fn((fn) => fn(tx)),
  };
  em.fork.mockReturnValue(em);
  const notifications = {
    recordIntent: jest.fn().mockResolvedValue('n1'),
    dispatchPending: jest.fn().mockResolvedValue(undefined),
    sendBatchToUsers: jest.fn(),
  };
  const entitlement = { getTier: jest.fn().mockResolvedValue('free') };
  const transit = {
    getEvents: jest.fn().mockResolvedValue({ events: [{ id: 'e1' }] }),
  };
  const catalog = {
    getVedicTips: jest.fn().mockResolvedValue([
      { id: 'tip-1', text: 'First' },
      { id: 'tip-2', text: 'Second' },
    ]),
  };
  const logger = { warn: jest.fn(), error: jest.fn() };
  return {
    em,
    tx,
    notifications,
    entitlement,
    transit,
    catalog,
    logger,
    task: new EngagementPushTask(
      logger,
      em,
      notifications,
      entitlement,
      transit,
      catalog,
    ),
  };
}
describe('EngagementPushTask durable weekly schedule', () => {
  beforeEach(() =>
    jest
      .spyOn(RequestContext, 'create')
      .mockImplementation((_em, run) => run()),
  );
  afterEach(() => jest.restoreAllMocks());
  it('records Tuesday upsell in the dedup transaction then dispatches', async () => {
    const ctx = setup();
    await ctx.task.tick(TUESDAY);
    expect(ctx.notifications.recordIntent).toHaveBeenCalledWith(
      ctx.tx,
      'u1',
      expect.objectContaining({
        dedupKey: 'weekly:pro-upsell:2026-06-30',
        dueAt: TUESDAY,
        payload: expect.objectContaining({
          type: 'pro-upsell',
          data: expect.objectContaining({
            action: { version: 1, type: 'paywall' },
          }),
        }),
      }),
    );
    expect(ctx.tx.execute).toHaveBeenCalledWith(
      expect.stringContaining('INSERT INTO reminder_sends'),
      ['u1', 'pro-upsell', '2026-06-30'],
      'all',
    );
    expect(ctx.notifications.dispatchPending).toHaveBeenCalledTimes(1);
    expect(ctx.notifications.sendBatchToUsers).not.toHaveBeenCalled();
  });
  it.each(['pro', 'missing', 'error'])(
    'does not reserve a slot for %s entitlement',
    async (tier) => {
      const ctx = setup();
      if (tier === 'error')
        ctx.entitlement.getTier.mockRejectedValue(new Error('payment down'));
      else ctx.entitlement.getTier.mockResolvedValue(tier);
      await ctx.task.tick(TUESDAY);
      expect(ctx.notifications.recordIntent).not.toHaveBeenCalled();
      expect(ctx.tx.execute).not.toHaveBeenCalled();
    },
  );
  it('respects existing dedup records', async () => {
    const ctx = setup();
    ctx.tx.execute.mockResolvedValue([]);
    await ctx.task.tick(TUESDAY);
    expect(ctx.notifications.recordIntent).not.toHaveBeenCalled();
  });
  it('shares one localized catalog and rotates deterministically each week', async () => {
    const ctx = setup([user, { ...user, id: 'u2' }]);
    await ctx.task.tick(THURSDAY);
    expect(ctx.catalog.getVedicTips).toHaveBeenCalledTimes(1);
    const first = ctx.notifications.recordIntent.mock.calls[0][2];
    expect(first.payload.data.action).toEqual({ version: 1, type: 'home' });
    expect(
      ctx.notifications.recordIntent.mock.calls[1][2].payload.args.tip,
    ).toBe(first.payload.args.tip);
    expect(first.expiresAt.toISOString()).toBe('2026-07-02T17:00:00.000Z');
    ctx.em.find.mockReset().mockResolvedValueOnce([user]).mockResolvedValue([]);
    await ctx.task.tick(new Date('2026-07-09T02:00:00Z'));
    expect(
      ctx.notifications.recordIntent.mock.calls[2][2].payload.args.tip,
    ).not.toBe(first.payload.args.tip);
  });
  it('catalog failure leaves the slot available later that Thursday', async () => {
    const ctx = setup();
    ctx.catalog.getVedicTips.mockRejectedValueOnce(new Error('Core down'));
    await ctx.task.tick(THURSDAY);
    expect(ctx.tx.execute).not.toHaveBeenCalled();
    ctx.em.find.mockReset().mockResolvedValueOnce([user]).mockResolvedValue([]);
    await ctx.task.tick(new Date('2026-07-02T03:00:00Z'));
    expect(ctx.notifications.recordIntent).toHaveBeenCalledTimes(1);
  });
  it('never sends before local time or after the scheduled day', async () => {
    for (const instant of [
      '2026-07-02T01:59:00Z',
      '2026-07-03T02:00:00Z',
      '2026-06-29T07:00:00Z',
    ]) {
      const ctx = setup();
      await ctx.task.tick(new Date(instant));
      expect(ctx.notifications.recordIntent).not.toHaveBeenCalled();
    }
  });
  it('retains the career audience gate and Home action', async () => {
    const ctx = setup();
    await ctx.task.tick(MONDAY);
    expect(ctx.notifications.recordIntent).toHaveBeenCalledWith(
      ctx.tx,
      'u1',
      expect.objectContaining({
        payload: expect.objectContaining({
          type: 'career-update',
          data: expect.objectContaining({
            action: { version: 1, type: 'home' },
          }),
        }),
      }),
    );
    const empty = setup();
    empty.transit.getEvents.mockResolvedValue({ events: [] });
    await empty.task.tick(MONDAY);
    expect(empty.tx.execute).not.toHaveBeenCalled();
  });
  it('does not dispatch when recording the notification rolls back', async () => {
    const ctx = setup();
    ctx.notifications.recordIntent.mockRejectedValue(
      new Error('insert failed'),
    );
    await ctx.task.tick(TUESDAY);
    expect(ctx.notifications.dispatchPending).not.toHaveBeenCalled();
  });
  it('uses keyset pages and RequestContext', async () => {
    const ctx = setup();
    await ctx.task.tick(TUESDAY);
    expect(RequestContext.create).toHaveBeenCalled();
    expect(ctx.em.find.mock.calls[1][1]).toEqual({ id: { $gt: 'u1' } });
  });
});
