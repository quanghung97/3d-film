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

    const [sql, params, mode] = execute.mock.calls[0];
    expect(sql).toContain('DELETE FROM "stream_events"');
    expect(sql).toContain('"completed_at" < ?');
    expect(sql).toContain('"failed_at" < ?');
    expect(sql).not.toContain('"created_at" < ?');
    expect(params).toEqual([
      'completed',
      expect.any(Date),
      'failed',
      expect.any(Date),
    ]);
    expect(mode).toBe('run');
  });
});
