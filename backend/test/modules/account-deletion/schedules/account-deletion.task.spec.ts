// @ts-nocheck
import { jest } from '@jest/globals';
import { AccountDeletionTask } from '@/modules/account-deletion/schedules/account-deletion.task';
import { DeletionRequestState } from '@/modules/account-deletion/enums';

describe('AccountDeletionTask', () => {
  it('dispatches only due pending requests and commits the outbox with their state', async () => {
    const now = new Date('2026-11-19T10:00:00Z');
    const request = {
      id: 'request-1',
      userId: 'user-1',
      state: DeletionRequestState.PENDING,
      restoreUntil: now,
    };
    const tx = {
      find: jest.fn(async () => [request]),
      flush: jest.fn(async () => {}),
    };
    const em = {
      fork: jest.fn(() => ({ transactional: jest.fn(async (cb) => cb(tx)) })),
    };
    const outbox = { enqueue: jest.fn() };
    const task = new AccountDeletionTask(em, outbox, {
      accountDeletion: { purgeEnabled: true },
    });
    await task.dispatchDue(now);
    expect(tx.find).toHaveBeenCalledWith(
      expect.anything(),
      {
        state: DeletionRequestState.PENDING,
        restoreUntil: { $lte: now },
      },
      expect.objectContaining({ limit: 100 }),
    );
    expect(outbox.enqueue).toHaveBeenCalledWith(tx, 'account-purge', {
      deletionRequestId: 'request-1',
    });
    expect(request.state).toBe(DeletionRequestState.PURGING);
    expect(tx.flush).toHaveBeenCalled();
  });

  it('does not start final deletion when the purge operational gate is disabled', async () => {
    const em = { fork: jest.fn() };
    const task = new AccountDeletionTask(
      em,
      { enqueue: jest.fn() },
      { accountDeletion: { purgeEnabled: false } },
    );
    await task.dispatchDue();
    expect(em.fork).not.toHaveBeenCalled();
  });
});
