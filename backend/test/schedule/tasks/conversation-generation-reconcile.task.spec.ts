// @ts-nocheck
import { jest } from '@jest/globals';

import { ConversationGenerationReconcileTask } from '@/modules/conversation/schedules/conversation-generation-reconcile.task';
import { Message } from '@/modules/conversation/entities/message.entity';
import { MessageRole, MessageStatus } from '@/modules/conversation/enums';

describe('ConversationGenerationReconcileTask', () => {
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
    const task = new ConversationGenerationReconcileTask(
      undefined,
      em as never,
      generation as never,
    );

    await task.tick();

    expect(em.find).toHaveBeenCalledWith(
      Message,
      expect.objectContaining({
        role: MessageRole.ASSISTANT,
        status: MessageStatus.GENERATING,
        leaseUntil: { $lt: expect.any(Date) },
      }),
      expect.any(Object),
    );
    expect(generation.reconcileExpired).toHaveBeenCalledWith('a1');
    expect(generation.reconcileExpired).toHaveBeenCalledWith('a2');
  });
});
