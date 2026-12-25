// @ts-nocheck
import { jest } from '@jest/globals';
import { ScheduledNotificationPlannerTask } from '@/modules/notifications/schedules/scheduled-notification-planner.task';

const now = new Date('2026-10-14T00:00:00Z');
describe('ScheduledNotificationPlannerTask', () => {
  let planning, cache, logger, upcomingCache, task;
  beforeEach(() => {
    planning = { dispatchDue: jest.fn().mockResolvedValue(0) };
    cache = { cleanup: jest.fn().mockResolvedValue(undefined) };
    logger = { warn: jest.fn() };
    upcomingCache = { cleanup: jest.fn().mockResolvedValue(undefined) };
    task = new ScheduledNotificationPlannerTask(
      planning,
      cache,
      logger,
      upcomingCache,
    );
  });

  it('dispatches due planning work without loading charts or calling Core', async () => {
    await task.tick(now);
    expect(planning.dispatchDue).toHaveBeenCalledWith(now);
  });

  it('refills available planning capacity every 15 seconds', () => {
    expect(
      Reflect.getMetadata(
        'SCHEDULE_CRON_OPTIONS',
        ScheduledNotificationPlannerTask.prototype.tick,
      )?.cronTime,
    ).toBe('*/15 * * * * *');
  });

  it('uses the current time on a real cron invocation', async () => {
    await task.tick();
    expect(planning.dispatchDue).toHaveBeenCalledWith(expect.any(Date));
  });

  it('skips an overlapping tick and allows a later tick', async () => {
    let finish;
    planning.dispatchDue.mockImplementationOnce(
      () =>
        new Promise((resolve) => {
          finish = resolve;
        }),
    );
    const first = task.tick(now);
    await task.tick(now);
    expect(planning.dispatchDue).toHaveBeenCalledTimes(1);
    finish(1);
    await first;
    await task.tick(now);
    expect(planning.dispatchDue).toHaveBeenCalledTimes(2);
  });

  it('releases the local guard after a failed dispatch', async () => {
    planning.dispatchDue.mockRejectedValueOnce(new Error('DB unavailable'));
    await task.tick(now);
    await task.tick(now);
    expect(planning.dispatchDue).toHaveBeenCalledTimes(2);
    expect(logger.warn).toHaveBeenCalled();
  });

  it('runs the bounded period cache cleanup', async () => {
    await task.cleanupSourceCaches();
    expect(cache.cleanup).toHaveBeenCalledTimes(1);
    expect(upcomingCache.cleanup).toHaveBeenCalledTimes(1);
  });
});
