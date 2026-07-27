// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { WebhookEventCleanupTask } from '@/modules/payment/tasks/webhook-event-cleanup.task';

describe('WebhookEventCleanupTask', () => {
  let task: WebhookEventCleanupTask;
  let execute: jest.Mock;

  beforeEach(async () => {
    execute = jest.fn();

    const em = {
      getConnection: jest.fn().mockReturnValue({ execute }),
    };

    const moduleRef = await Test.createTestingModule({
      providers: [
        WebhookEventCleanupTask,
        { provide: EntityManager, useValue: em },
      ],
    }).compile();

    task = moduleRef.get(WebhookEventCleanupTask);
  });

  it('deletes old webhook events and logs count', async () => {
    execute.mockResolvedValue([{ affectedRows: 5 }]);

    await expect(task.handleCleanup()).resolves.toBeUndefined();

    expect(execute).toHaveBeenCalled();
    // The SQL should be a DELETE statement
    const sql = execute.mock.calls[0][0] as string;
    expect(sql.toLowerCase()).toContain('delete');
    expect(sql.toLowerCase()).toContain('webhook_events');
  });

  it('handles empty result gracefully', async () => {
    execute.mockResolvedValue([]);

    await expect(task.handleCleanup()).resolves.toBeUndefined();
  });

  it('handles execute errors gracefully', async () => {
    execute.mockRejectedValue(new Error('DB error'));

    await expect(task.handleCleanup()).resolves.toBeUndefined();
  });
});
