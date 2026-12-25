// @ts-nocheck
import { jest } from '@jest/globals';
import { NotificationPlanningService } from '@/modules/notifications/services/notification-planning.service';

const command = { userId: 'u1', version: 4, leaseToken: 'lease-1' };
const now = new Date('2026-10-14T00:00:00Z');
function setup() {
  const em = {
    fork: jest.fn(),
    execute: jest.fn(async (sql) =>
      sql.includes('count(*)') ? [{ count: '0' }] : [],
    ),
    findOne: jest.fn().mockResolvedValue({ chartId: 'chart-1' }),
    getConnection: () => ({
      execute: jest.fn().mockResolvedValue([{ locked: true }]),
    }),
    getTransactionContext: () => ({}),
    transactional: (callback) => callback(em),
  };
  em.fork.mockReturnValue(em);
  const jobs = {
    dispatch: jest.fn().mockResolvedValue(undefined),
    getBacklog: jest.fn().mockResolvedValue(0),
  };
  const planner = { planUser: jest.fn().mockResolvedValue(true) };
  const logger = { warn: jest.fn() };
  const config = { notifications: { planMaxPerTick: 10 } };
  return {
    em,
    jobs,
    planner,
    logger,
    config,
    service: new NotificationPlanningService(em, jobs, planner, logger, config),
  };
}

describe('NotificationPlanningService', () => {
  afterEach(() => jest.useRealTimers());

  it('claims due work against the current clock when invoked without an explicit cutoff', async () => {
    jest.useFakeTimers().setSystemTime(now);
    const ctx = setup();
    expect(await ctx.service.dispatchDue()).toBe(0);
    expect(ctx.em.execute.mock.calls[1][1][0]).toEqual(now);
    expect(ctx.jobs.dispatch).not.toHaveBeenCalled();
  });

  it('queues identifiers on the normal lane and never plans inside the scheduler', async () => {
    const ctx = setup();
    ctx.em.execute
      .mockResolvedValueOnce([{ count: '0' }])
      .mockResolvedValueOnce([command]);
    expect(await ctx.service.dispatchDue(now)).toBe(1);
    expect(ctx.jobs.dispatch).toHaveBeenCalledWith(
      'notification-plan',
      command,
      { lane: 'normal' },
    );
    expect(ctx.jobs.getBacklog).toHaveBeenCalledWith('normal');
    expect(ctx.em.findOne).not.toHaveBeenCalled();
    expect(ctx.planner.planUser).not.toHaveBeenCalled();
  });

  it('bounds a dispatch tick even when the due backlog stays full', async () => {
    const ctx = setup();
    const users = Array.from({ length: 100 }, (_, i) => ({
      ...command,
      userId: `u${i}`,
    }));
    ctx.em.execute.mockImplementation(async (sql, params) =>
      sql.includes('count(*)') ? [{ count: '0' }] : users.slice(0, params[2]),
    );
    expect(await ctx.service.dispatchDue(now)).toBe(10);
    expect(ctx.jobs.dispatch).toHaveBeenCalledTimes(10);
    expect(ctx.em.execute).toHaveBeenCalledTimes(2);
  });

  it('stops publishing when the shared lane has reached its backlog limit', async () => {
    const ctx = setup();
    ctx.jobs.getBacklog.mockResolvedValue(20);
    expect(await ctx.service.dispatchDue(now)).toBe(0);
    expect(ctx.em.execute).not.toHaveBeenCalled();
    expect(ctx.jobs.dispatch).not.toHaveBeenCalled();
  });

  it('fills only the remaining capacity on normal when other jobs are queued', async () => {
    const ctx = setup();
    ctx.jobs.getBacklog.mockResolvedValue(18);
    ctx.em.execute
      .mockResolvedValueOnce([{ count: '0' }])
      .mockResolvedValueOnce([command, { ...command, userId: 'u2' }]);
    expect(await ctx.service.dispatchDue(now)).toBe(2);
    expect(ctx.em.execute.mock.calls[1][1][2]).toBe(2);
    expect(ctx.jobs.dispatch).toHaveBeenCalledTimes(2);
  });

  it('admits only the available outstanding lease capacity', async () => {
    const ctx = setup();
    ctx.em.execute
      .mockResolvedValueOnce([{ count: '9' }])
      .mockResolvedValueOnce([command]);
    expect(await ctx.service.dispatchDue(now)).toBe(1);
    expect(ctx.em.execute.mock.calls[1][1][2]).toBe(1);
  });

  it('refills finished planning slots on later ticks without accumulating leases', async () => {
    const ctx = setup();
    let active = 0;
    let nextId = 0;
    ctx.em.execute.mockImplementation(async (sql, params) => {
      if (sql.includes('count(*)')) return [{ count: String(active) }];
      const limit = params[2];
      active += limit;
      return Array.from({ length: limit }, () => ({
        ...command,
        userId: `u${nextId++}`,
      }));
    });

    expect(await ctx.service.dispatchDue(now)).toBe(10);
    expect(
      await ctx.service.dispatchDue(new Date(now.getTime() + 15_000)),
    ).toBe(0);
    active -= 4;
    expect(
      await ctx.service.dispatchDue(new Date(now.getTime() + 30_000)),
    ).toBe(4);
    expect(active).toBe(10);
    expect(ctx.jobs.dispatch).toHaveBeenCalledTimes(14);
  });

  it('reschedules a failed publication and continues the other users', async () => {
    jest.useFakeTimers().setSystemTime(now);
    const ctx = setup();
    ctx.em.execute
      .mockResolvedValueOnce([{ count: '0' }])
      .mockResolvedValueOnce([command, { ...command, userId: 'u2' }]);
    ctx.jobs.dispatch.mockRejectedValueOnce(new Error('SQS unavailable'));
    expect(await ctx.service.dispatchDue(now)).toBe(1);
    expect(ctx.em.execute.mock.calls[2][1][0]).toEqual(
      new Date(now.getTime() + 5 * 60_000),
    );
    expect(ctx.logger.warn).toHaveBeenCalled();
  });

  it('does nothing for a duplicate, expired or superseded command', async () => {
    const ctx = setup();
    await ctx.service.plan(command);
    expect(ctx.planner.planUser).not.toHaveBeenCalled();
    expect(ctx.em.findOne).not.toHaveBeenCalled();
  });

  it.each([
    [true, true, 24 * 60 * 60_000],
    [false, true, 5 * 60_000],
    [true, false, null],
  ])(
    'completes=%s / chart=%s persists the appropriate next time',
    async (complete, hasChart, delay) => {
      jest.useFakeTimers().setSystemTime(now);
      const ctx = setup();
      const user = {
        id: command.userId,
        notificationPlanVersion: command.version,
      };
      ctx.em.execute.mockResolvedValueOnce([user]);
      const birth = hasChart ? { chartId: 'chart-1' } : null;
      ctx.em.findOne.mockResolvedValue(birth);
      ctx.planner.planUser.mockResolvedValue(complete);
      await ctx.service.plan(command);
      expect(ctx.planner.planUser).toHaveBeenCalledWith(
        user,
        birth,
        now,
        command,
        undefined,
      );
      expect(ctx.em.execute.mock.calls[1][1]).toEqual([
        delay === null ? null : new Date(now.getTime() + delay),
        command.userId,
        command.version,
        command.leaseToken,
      ]);
    },
  );

  it('schedules a retry after an unexpected planner failure', async () => {
    jest.useFakeTimers().setSystemTime(now);
    const ctx = setup();
    ctx.em.execute.mockResolvedValueOnce([{ id: command.userId }]);
    ctx.planner.planUser.mockRejectedValueOnce(new Error('DB read failed'));
    await ctx.service.plan(command);
    expect(ctx.em.execute.mock.calls[1][1][0]).toEqual(
      new Date(now.getTime() + 5 * 60_000),
    );
    expect(ctx.logger.warn).toHaveBeenCalled();
  });

  it('defers a plan waiting for a calendar without repeatedly retrying every five minutes', async () => {
    jest.useFakeTimers().setSystemTime(now);
    const ctx = setup();
    ctx.em.execute.mockResolvedValueOnce([{ id: command.userId }]);
    ctx.planner.planUser.mockResolvedValue('waiting-calendar');
    await ctx.service.plan(command);
    expect(ctx.em.execute.mock.calls[1][1][0]).toEqual(
      new Date(now.getTime() + 60 * 60_000),
    );
  });

  it('releases the planning lease for retry when a worker timeout aborts its planner', async () => {
    jest.useFakeTimers().setSystemTime(now);
    const ctx = setup();
    const controller = new AbortController();
    ctx.em.execute.mockResolvedValueOnce([{ id: command.userId }]);
    ctx.planner.planUser.mockImplementation(
      async (_user, _birth, _now, _command, signal) => {
        expect(signal).toBe(controller.signal);
        controller.abort(new Error('worker deadline'));
        signal.throwIfAborted();
      },
    );
    await expect(ctx.service.plan(command, controller.signal)).rejects.toThrow(
      'worker deadline',
    );
    expect(ctx.em.execute.mock.calls[1][1][0]).toEqual(
      new Date(now.getTime() + 5 * 60_000),
    );
  });
});
