// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { WebhookCleanupTask } from '@/schedule/tasks/webhook-cleanup.task';
import { mockPinoLoggers } from '../../config/logger-stub';

describe('WebhookCleanupTask', () => {
  let task: WebhookCleanupTask;
  let execute: jest.Mock;
  let transactional: jest.Mock;

  beforeEach(async () => {
    execute = jest.fn();

    // tx handed to the transactional callback: cleanup uses tx.getConnection().execute(),
    // the lock probe also uses tx.getConnection().execute().
    const tx = {
      getConnection: () => ({ execute }),
      getTransactionContext: () => undefined,
    };
    transactional = jest.fn((cb: (tx: typeof tx) => Promise<void>) => cb(tx));

    const em = { transactional };

    const moduleRef = await Test.createTestingModule({
      providers: [
        WebhookCleanupTask,
        { provide: EntityManager, useValue: em },
        ...mockPinoLoggers('WebhookCleanupTask'),
      ],
    }).compile();

    task = moduleRef.get(WebhookCleanupTask);
  });

  it('deletes old webhook events and logs count', async () => {
    // First call = lock probe (locked: true), subsequent = delete queries
    execute
      .mockResolvedValueOnce([{ locked: true }])
      .mockResolvedValue([{ affectedRows: 5 }]);

    await expect(task.handleCleanup()).resolves.toBeUndefined();

    // First call was the lock probe; second call should be a DELETE
    const sql = execute.mock.calls[1][0] as string;
    expect(sql.toLowerCase()).toContain('delete');
    expect(sql.toLowerCase()).toContain('webhook_events');
  });

  it('handles empty result gracefully', async () => {
    execute
      .mockResolvedValueOnce([{ locked: true }])
      .mockResolvedValue([]);

    await expect(task.handleCleanup()).resolves.toBeUndefined();
  });

  it('handles execute errors gracefully', async () => {
    execute
      .mockResolvedValueOnce([{ locked: true }])
      .mockRejectedValue(new Error('DB error'));

    await expect(task.handleCleanup()).resolves.toBeUndefined();
  });

  it('skips cleanup when lock is held by another pod', async () => {
    execute.mockResolvedValue([{ locked: false }]);

    await task.handleCleanup();

    // Lock busy => no cleanup queries (execute called only once for the lock probe)
    expect(execute).toHaveBeenCalledTimes(1);
  });

  it('gracefully handles lock acquisition failure', async () => {
    execute.mockRejectedValue(new Error('Connection error'));

    await expect(task.handleCleanup()).resolves.toBeUndefined();
    expect(execute).toHaveBeenCalledTimes(1);
  });
});
