// @ts-nocheck
import { jest } from '@jest/globals';
import { NotificationPlanningService } from '@/modules/notifications/services/notification-planning.service';

const command = { userId: 'u1', version: 4, leaseToken: 'lease-1' };
const now = new Date('2026-10-14T00:00:00Z');
function setup() {
  const em = {
    fork: jest.fn(),
    execute: jest.fn().mockResolvedValue([]),
    findOne: jest.fn().mockResolvedValue({ chartId: 'chart-1' }),
  };
  em.fork.mockReturnValue(em);
  const jobs = { dispatch: jest.fn().mockResolvedValue(undefined) };
  const planner = { planUser: jest.fn().mockResolvedValue(true) };
  const logger = { warn: jest.fn() };
  return {
    em,
    jobs,
    planner,
    logger,
    service: new NotificationPlanningService(em, jobs, planner, logger),
  };
}

describe('NotificationPlanningService', () => {
  afterEach(() => jest.useRealTimers());

  it('claims due work against the current clock when invoked without an explicit cutoff', async () => {
    jest.useFakeTimers().setSystemTime(now);
    const ctx = setup();
    expect(await ctx.service.dispatchDue()).toBe(0);
    expect(ctx.em.execute.mock.calls[0][1][0]).toEqual(now);
    expect(ctx.jobs.dispatch).not.toHaveBeenCalled();
  });

  it('queues identifiers on the low lane and never plans inside the scheduler', async () => {
    const ctx = setup();
    ctx.em.execute.mockResolvedValueOnce([command]);
    expect(await ctx.service.dispatchDue(now)).toBe(1);
    expect(ctx.jobs.dispatch).toHaveBeenCalledWith(
      'notification-plan',
      command,
      { lane: 'low' },
    );
    expect(ctx.em.findOne).not.toHaveBeenCalled();
    expect(ctx.planner.planUser).not.toHaveBeenCalled();
  });

  it('bounds a dispatch tick even when the due backlog stays full', async () => {
    const ctx = setup();
    ctx.em.execute.mockResolvedValue(
      Array.from({ length: 100 }, (_, i) => ({ ...command, userId: `u${i}` })),
    );
    expect(await ctx.service.dispatchDue(now)).toBe(1000);
    expect(ctx.jobs.dispatch).toHaveBeenCalledTimes(1000);
    expect(ctx.em.execute).toHaveBeenCalledTimes(10);
  });

  it('reschedules a failed publication and continues the other users', async () => {
    jest.useFakeTimers().setSystemTime(now);
    const ctx = setup();
    ctx.em.execute.mockResolvedValueOnce([
      command,
      { ...command, userId: 'u2' },
    ]);
    ctx.jobs.dispatch.mockRejectedValueOnce(new Error('SQS unavailable'));
    expect(await ctx.service.dispatchDue(now)).toBe(1);
    expect(ctx.em.execute.mock.calls[1][1][0]).toEqual(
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
});
