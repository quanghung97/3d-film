// @ts-nocheck
import { jest } from '@jest/globals';

import { ConversationGenerateReplyJob } from '@/worker/jobs/handlers/conversation-generate-reply.job';

describe('ConversationGenerateReplyJob', () => {
  it('passes the worker cancellation signal into generation', async () => {
    const generation = { generate: jest.fn().mockResolvedValue(undefined) };
    const job = new ConversationGenerateReplyJob(
      generation as never,
      undefined,
    );
    const controller = new AbortController();
    await job.handle(
      { assistantMessageId: 'assistant-1' },
      { signal: controller.signal },
    );
    expect(generation.generate).toHaveBeenCalledWith(
      'assistant-1',
      controller.signal,
    );
  });
  it('delegates a durable assistant-message command to generation', async () => {
    const generation = { generate: jest.fn().mockResolvedValue(undefined) };
    const job = new ConversationGenerateReplyJob(
      generation as never,
      undefined,
    );

    await job.handle({ assistantMessageId: 'assistant-1' });

    expect(generation.generate).toHaveBeenCalledWith('assistant-1', undefined);
  });

  it('ignores a malformed command without invoking generation', async () => {
    const generation = { generate: jest.fn() };
    const job = new ConversationGenerateReplyJob(
      generation as never,
      undefined,
    );

    await job.handle({} as never);

    expect(generation.generate).not.toHaveBeenCalled();
  });
});
