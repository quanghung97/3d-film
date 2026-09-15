// @ts-nocheck
import { jest } from '@jest/globals';

import { AskStreamEventCleanupTask } from '@/modules/ask/schedules/ask-stream-event-cleanup.task';

describe('AskStreamEventCleanupTask', () => {
  it('deletes only retention-expired terminal stream events', async () => {
    const execute = jest.fn().mockResolvedValue({ affectedRows: 2 });
    const em = {
      fork: jest.fn(),
      getConnection: () => ({ execute }),
    };
    em.fork.mockReturnValue(em);
    const task = new AskStreamEventCleanupTask(undefined, em as never);

    await task.tick();

    expect(execute).toHaveBeenCalledWith(
      expect.stringContaining('DELETE FROM "ask_stream_events"'),
      [expect.any(Date), 'completed', 'failed'],
      'run',
    );
  });
});
