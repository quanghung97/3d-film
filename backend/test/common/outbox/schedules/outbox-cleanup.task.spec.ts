// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { OutboxCleanupTask } from '@common/outbox/schedules/outbox-cleanup.task';
import { OutboxStatus } from '@common/outbox/enums';
import { mockPinoLoggers } from '../../../config/logger-stub';

describe('OutboxCleanupTask', () => {
  let task: OutboxCleanupTask;
  let execute: jest.Mock;

  beforeEach(async () => {
    execute = jest.fn().mockResolvedValue({ affectedRows: 0 });

    // forked EM handed to the cleanup sub-tasks: they call em.getConnection().execute().
    const forkedEm = { getConnection: () => ({ execute }) };
    const em = { fork: () => forkedEm };

    const moduleRef = await Test.createTestingModule({
      providers: [
        OutboxCleanupTask,
        { provide: EntityManager, useValue: em },
        ...mockPinoLoggers('OutboxCleanupTask'),
      ],
    }).compile();

    task = moduleRef.get(OutboxCleanupTask);
  });

  it('deletes terminal (SENT/FAILED) outbox_messages older than the retention window', async () => {
    execute.mockResolvedValue({ affectedRows: 4 });

    await task.handleCleanup();

    const call = execute.mock.calls.find(([sql]) =>
      sql.includes('outbox_messages'),
    );
    expect(call).toBeDefined();
    const [sql, params, mode] = call;
    expect(sql).toContain('DELETE FROM');
    expect(sql).toContain('status');
    expect(mode).toBe('run');
    expect(params).toEqual(
      expect.arrayContaining([OutboxStatus.SENT, OutboxStatus.FAILED]),
    );
  });

  it('never targets PENDING/SENDING outbox rows (still live work)', async () => {
    await task.handleCleanup();

    const call = execute.mock.calls.find(([sql]) =>
      sql.includes('outbox_messages'),
    );
    const [, params] = call;
    expect(params).not.toContain(OutboxStatus.PENDING);
    expect(params).not.toContain(OutboxStatus.SENDING);
  });

  it('deletes worker_failed_jobs rows that have already been retried, older than the retention window', async () => {
    execute.mockResolvedValue({ affectedRows: 2 });

    await task.handleCleanup();

    const call = execute.mock.calls.find(([sql]) =>
      sql.includes('worker_failed_jobs'),
    );
    expect(call).toBeDefined();
    const [sql, , mode] = call;
    expect(sql).toContain('retried_at');
    expect(sql).toContain('IS NOT NULL');
    expect(mode).toBe('run');
  });

  it('logs the number of rows deleted per table', async () => {
    execute.mockImplementation(async (sql: string) => {
      if (sql.includes('outbox_messages')) return { affectedRows: 3 };
      return { affectedRows: 5 };
    });

    await task.handleCleanup();

    const logger = (task as any).logger;
    expect(logger.info).toHaveBeenCalledWith(expect.stringContaining('3'));
    expect(logger.info).toHaveBeenCalledWith(expect.stringContaining('5'));
  });

  it('does not log when nothing was deleted from either table', async () => {
    execute.mockResolvedValue({ affectedRows: 0 });

    await task.handleCleanup();

    const logger = (task as any).logger;
    expect(logger.info).not.toHaveBeenCalled();
  });
});
