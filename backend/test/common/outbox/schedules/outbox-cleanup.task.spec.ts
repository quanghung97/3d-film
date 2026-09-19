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

  it('strips narrative previews from historical failed-job payloads', async () => {
    // The source leak is fixed (P0-8: payloads carry identifiers only), but
    // rows written BEFORE that still hold a verbatim excerpt of AI narrative
    // about the user and a named third party — in an unencrypted jsonb column
    // on a table that only deletes rows once they have been retried. A
    // never-retried row would keep that content indefinitely, so per-user purge
    // alone does not clear it.
    await task.handleCleanup();

    const statements = execute.mock.calls.map((call) => String(call[0]));
    const strip = statements.find((sql) => sql.includes("'preview'"));

    expect(strip).toBeDefined();
    expect(strip).toMatch(/UPDATE\s+"worker_failed_jobs"/i);
    // Removes only the preview key; the rest of the payload is evidence an
    // operator still needs to diagnose the failure.
    expect(strip).toMatch(/#-/);
  });
});
