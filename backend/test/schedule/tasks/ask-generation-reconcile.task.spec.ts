// @ts-nocheck
import { jest } from '@jest/globals';

import { AskGenerationReconcileTask } from '@/modules/ask/schedules/ask-generation-reconcile.task';
import { AskMessage } from '@/modules/ask/entities/ask-message.entity';
import { AskMessageRole, AskMessageStatus } from '@/modules/ask/enums';

describe('AskGenerationReconcileTask', () => {
  it('reconciles each bounded expired assistant lease', async () => {
    const em = {
      fork: jest.fn(),
      find: jest.fn().mockResolvedValue([{ id: 'a1' }, { id: 'a2' }]),
    };
    em.fork.mockReturnValue(em);
    const generation = {
      reconcileExpired: jest
        .fn()
        .mockResolvedValueOnce('requeued')
        .mockResolvedValueOnce('failed'),
    };
    const task = new AskGenerationReconcileTask(
      undefined,
      em as never,
      generation as never,
    );

    await task.tick();

    expect(em.find).toHaveBeenCalledWith(
      AskMessage,
      expect.objectContaining({
        role: AskMessageRole.ASSISTANT,
        status: AskMessageStatus.GENERATING,
        leaseUntil: { $lt: expect.any(Date) },
      }),
      expect.any(Object),
    );
    expect(generation.reconcileExpired).toHaveBeenCalledWith('a1');
    expect(generation.reconcileExpired).toHaveBeenCalledWith('a2');
  });
});
