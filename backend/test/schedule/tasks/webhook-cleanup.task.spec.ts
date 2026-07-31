// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { WebhookCleanupTask } from '@/modules/payment/schedules/webhook-cleanup.task';
import { mockPinoLoggers } from '../../config/logger-stub';

describe('WebhookCleanupTask', () => {
  let task: WebhookCleanupTask;
  let execute: jest.Mock;

  beforeEach(async () => {
    execute = jest.fn();

    // forked EM handed to the cleanup sub-tasks: they call em.getConnection().execute().
    const forkedEm = { getConnection: () => ({ execute }) };
    const em = { fork: () => forkedEm };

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
    execute.mockResolvedValue({ affectedRows: 5 });

    await expect(task.handleCleanup()).resolves.toBeUndefined();

    // At least one call should be a DELETE against webhook_events, run in 'run' mode
    // so affectedRows reflects the real deleted count (not RETURNING rows).
    const deleteWebhookCall = execute.mock.calls.find(
      ([sql]) =>
        typeof sql === 'string' &&
        sql.toLowerCase().includes('delete') &&
        sql.toLowerCase().includes('webhook_events'),
    );
    expect(deleteWebhookCall).toBeDefined();
    expect(deleteWebhookCall?.[2]).toBe('run');
  });

  it('handles empty result gracefully', async () => {
    execute.mockResolvedValue({ affectedRows: 0 });

    await expect(task.handleCleanup()).resolves.toBeUndefined();
  });

  it('handles execute errors gracefully', async () => {
    execute.mockRejectedValue(new Error('DB error'));

    await expect(task.handleCleanup()).resolves.toBeUndefined();
  });
});
