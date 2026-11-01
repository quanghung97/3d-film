// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { QuotaCleanupTask } from '@common/quota/schedules/quota-cleanup.task';
import { mockPinoLoggers } from '../../../config/logger-stub';

describe('QuotaCleanupTask', () => {
  let task: QuotaCleanupTask;
  let execute: jest.Mock;

  beforeEach(async () => {
    execute = jest.fn();

    // forked EM handed to the tick: it calls em.getConnection().execute().
    const forkedEm = { getConnection: () => ({ execute }) };
    const em = { fork: () => forkedEm };

    const moduleRef = await Test.createTestingModule({
      providers: [
        QuotaCleanupTask,
        { provide: EntityManager, useValue: em },
        ...mockPinoLoggers('QuotaCleanupTask'),
      ],
    }).compile();

    task = moduleRef.get(QuotaCleanupTask);
  });

  it('issues a single bounded DELETE keyed on the bucket segment of the key', async () => {
    execute.mockResolvedValue({ affectedRows: 3 });

    await task.handleCleanup();

    expect(execute).toHaveBeenCalledTimes(1);
    const [sql, params, mode] = execute.mock.calls[0];
    expect(sql).toContain('DELETE FROM quota_counters');
    expect(sql).toContain("split_part(key, ':', 4)");
    expect(mode).toBe('run');

    // Three scalar cutoffs: daily (YYYYMMDD, 8 chars), monthly (YYYYMM, 6
    // chars), and the non-production `dev{epoch/300}` bucket.
    expect(params).toHaveLength(3);
    expect(params[0]).toMatch(/^\d{8}$/);
    expect(params[1]).toMatch(/^\d{6}$/);
    expect(typeof params[2]).toBe('number');
  });

  it(
    'also sweeps the shortened dev buckets, whose 10-char width matches ' +
      'neither the daily nor the monthly rule',
    async () => {
      execute.mockResolvedValue({ affectedRows: 0 });

      await task.handleCleanup();

      const [sql, params] = execute.mock.calls[0];
      expect(sql).toContain("LIKE 'dev%'");

      // One hour back, in 5-minute bucket units — minutes-long buckets are
      // certainly dead by then.
      const nowBucket = Math.floor(Date.now() / 1000 / 300);
      expect(params[2]).toBe(nowBucket - 12);
    },
  );

  it('explicitly excludes lifetime buckets regardless of collation or bucket width', async () => {
    execute.mockResolvedValue({ affectedRows: 0 });

    await task.handleCleanup();

    expect(execute.mock.calls[0][0]).toContain("split_part(key, ':', 4) <> 'lifetime'");
  });

  it('logs the number of rows deleted when rows were cleaned up', async () => {
    execute.mockResolvedValue({ affectedRows: 7 });

    await task.handleCleanup();

    const logger = (task as any).logger;
    expect(logger.info).toHaveBeenCalledWith(
      'Cleaned up 7 expired quota counter(s)',
    );
  });

  it('does not log when nothing was deleted', async () => {
    execute.mockResolvedValue({ affectedRows: 0 });

    await task.handleCleanup();

    const logger = (task as any).logger;
    expect(logger.info).not.toHaveBeenCalled();
  });
});
