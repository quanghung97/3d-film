// @ts-nocheck
import { jest } from '@jest/globals';
import { CalendarCacheRefreshTask } from '@/modules/notifications/schedules/calendar-cache-refresh.task';

describe('CalendarCacheRefreshTask', () => {
  const setup = () => {
    const calendar = {
      refreshPending: jest.fn().mockResolvedValue(0),
      cleanup: jest.fn().mockResolvedValue(undefined),
    };
    const logger = { warn: jest.fn() };
    const config = { notifications: { calendarRefreshIntervalSeconds: 30 } };
    return {
      calendar,
      logger,
      task: new CalendarCacheRefreshTask(calendar, logger, config),
    };
  };

  it('processes one month at the configured interval', async () => {
    const { calendar, task } = setup();
    const now = new Date('2026-12-25T00:00:00Z');
    await task.tick(now);
    await task.tick(new Date(now.getTime() + 15_000));
    expect(calendar.refreshPending).toHaveBeenCalledTimes(1);
    expect(calendar.refreshPending).toHaveBeenCalledWith(1);
    await task.tick(new Date(now.getTime() + 30_000));
    expect(calendar.refreshPending).toHaveBeenCalledTimes(2);
  });

  it('skips overlapping ticks and recovers its guard after failure', async () => {
    const { calendar, logger, task } = setup();
    let fail;
    calendar.refreshPending.mockImplementationOnce(
      () =>
        new Promise((_, reject) => {
          fail = reject;
        }),
    );
    const now = Date.now();
    const first = task.tick(new Date(now));
    await task.tick(new Date(now + 30_000));
    expect(calendar.refreshPending).toHaveBeenCalledTimes(1);
    fail(new Error('temporary database error'));
    await first;
    expect(logger.warn).toHaveBeenCalledTimes(1);
    await task.tick(new Date(now + 30_000));
    expect(calendar.refreshPending).toHaveBeenCalledTimes(2);
  });

  it('cleans expired months through the bounded cache cleanup', async () => {
    const { calendar, task } = setup();
    await task.cleanup();
    expect(calendar.cleanup).toHaveBeenCalledTimes(1);
  });
});
