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

  it('retains webhook_events as the dedup log (cleanup is a deliberate no-op)', async () => {
    execute.mockResolvedValue({ affectedRows: 5 });

    await expect(task.handleCleanup()).resolves.toBeUndefined();

    // webhook_events enforces UNIQUE (provider, event_id) and must NOT be purged;
    // cleanupWebhookEvents is intentionally a no-op, so no DELETE is issued.
    const deleteWebhookCall = execute.mock.calls.find(
      ([sql]) =>
        typeof sql === 'string' &&
        sql.toLowerCase().includes('delete') &&
        sql.toLowerCase().includes('webhook_events'),
    );
    expect(deleteWebhookCall).toBeUndefined();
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
