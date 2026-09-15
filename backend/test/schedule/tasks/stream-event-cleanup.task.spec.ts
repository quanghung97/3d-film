// @ts-nocheck
import { jest } from '@jest/globals';

import { StreamEventCleanupTask } from '@/modules/conversation/schedules/stream-event-cleanup.task';

describe('StreamEventCleanupTask', () => {
  it('deletes only retention-expired terminal stream events', async () => {
    const execute = jest.fn().mockResolvedValue({ affectedRows: 2 });
    const em = {
      fork: jest.fn(),
      getConnection: () => ({ execute }),
    };
    em.fork.mockReturnValue(em);
    const task = new StreamEventCleanupTask(undefined, em as never);

    await task.tick();

    expect(execute).toHaveBeenCalledWith(
      expect.stringContaining('DELETE FROM "stream_events"'),
      [expect.any(Date), 'completed', 'failed'],
      'run',
    );
  });
});
