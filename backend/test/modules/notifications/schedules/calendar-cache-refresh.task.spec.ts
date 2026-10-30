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
    return {
      calendar,
      logger,
      task: new CalendarCacheRefreshTask(calendar, logger),
    };
  };

  it('processes a bounded sequential batch of three', async () => {
    const { calendar, task } = setup();
    await task.tick();
    expect(calendar.refreshPending).toHaveBeenCalledWith(3);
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
    const first = task.tick();
    await task.tick();
    expect(calendar.refreshPending).toHaveBeenCalledTimes(1);
    fail(new Error('temporary database error'));
    await first;
    expect(logger.warn).toHaveBeenCalledTimes(1);
    await task.tick();
    expect(calendar.refreshPending).toHaveBeenCalledTimes(2);
  });

  it('cleans expired months through the bounded cache cleanup', async () => {
    const { calendar, task } = setup();
    await task.cleanup();
    expect(calendar.cleanup).toHaveBeenCalledTimes(1);
  });
});
