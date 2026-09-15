// @ts-nocheck
import { jest } from '@jest/globals';

import { AskGenerationDispatchTask } from '@/modules/ask/schedules/ask-generation-dispatch.task';
import { AskMessage } from '@/modules/ask/entities/ask-message.entity';

describe('AskGenerationDispatchTask', () => {
  it('does not dispatch when there are no due queued generations', async () => {
    const tx = {
      getConnection: () => ({
        execute: jest.fn().mockResolvedValue([{ locked: true }]),
      }),
      getTransactionContext: jest.fn(),
      find: jest.fn().mockResolvedValue([]),
      flush: jest.fn(),
    };
    const em = {
      fork: jest.fn(),
      transactional: jest.fn(async (work) => work(tx)),
    };
    em.fork.mockReturnValue(em);
    const jobs = { dispatch: jest.fn() };
    const task = new AskGenerationDispatchTask(
      undefined,
      em as never,
      jobs as never,
    );

    await task.tick();

    expect(tx.find).toHaveBeenCalledWith(
      AskMessage,
      expect.any(Object),
      expect.any(Object),
    );
    expect(jobs.dispatch).not.toHaveBeenCalled();
  });

  it('records exponential retry state on the persisted dispatchAttempts field', async () => {
    const row = {
      id: 'assistant-1',
      dispatchAttempts: 1,
      nextDispatchAt: new Date(0),
    };
    const tx = {
      getConnection: () => ({
        execute: jest.fn().mockResolvedValue([{ locked: true }]),
      }),
      getTransactionContext: jest.fn(),
      find: jest.fn().mockResolvedValue([row]),
      findOne: jest.fn().mockResolvedValue(row),
      flush: jest.fn().mockResolvedValue(undefined),
    };
    const em = {
      fork: jest.fn(),
      transactional: jest.fn(async (work) => work(tx)),
    };
    em.fork.mockReturnValue(em);
    const jobs = {
      dispatch: jest.fn().mockRejectedValue(new Error('SQS down')),
    };
    const task = new AskGenerationDispatchTask(
      undefined,
      em as never,
      jobs as never,
    );

    await task.tick();

    expect(jobs.dispatch).toHaveBeenCalledWith(
      'ask-generate-reply',
      { assistantMessageId: row.id },
      { lane: 'low' },
    );
    expect(row.dispatchAttempts).toBe(2);
    expect(row.nextDispatchAt).toBeInstanceOf(Date);
    expect(row.lastDispatchError).toBe('SQS down');
  });

  it('clears the repair lease after a successful SQS dispatch', async () => {
    const row = {
      id: 'assistant-1',
      dispatchAttempts: 0,
      nextDispatchAt: new Date(0),
      lastDispatchError: 'old error',
    };
    const tx = {
      getConnection: () => ({
        execute: jest.fn().mockResolvedValue([{ locked: true }]),
      }),
      getTransactionContext: jest.fn(),
      find: jest.fn().mockResolvedValue([row]),
      findOne: jest.fn().mockResolvedValue(row),
      flush: jest.fn().mockResolvedValue(undefined),
    };
    const em = {
      fork: jest.fn(),
      transactional: jest.fn(async (work) => work(tx)),
    };
    em.fork.mockReturnValue(em);
    const jobs = { dispatch: jest.fn().mockResolvedValue(undefined) };
    const task = new AskGenerationDispatchTask(
      undefined,
      em as never,
      jobs as never,
    );

    await task.tick();

    expect(row.nextDispatchAt).toBeNull();
    expect(row.lastDispatchError).toBeNull();
  });
});
