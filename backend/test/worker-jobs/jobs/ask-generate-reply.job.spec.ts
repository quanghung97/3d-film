// @ts-nocheck
import { jest } from '@jest/globals';

import { AskGenerateReplyJob } from '@/worker/jobs/handlers/ask-generate-reply.job';

describe('AskGenerateReplyJob', () => {
  it('delegates a durable assistant-message command to generation', async () => {
    const generation = { generate: jest.fn().mockResolvedValue(undefined) };
    const job = new AskGenerateReplyJob(generation as never, undefined);

    await job.handle({ assistantMessageId: 'assistant-1' });

    expect(generation.generate).toHaveBeenCalledWith('assistant-1');
  });

  it('ignores a malformed command without invoking generation', async () => {
    const generation = { generate: jest.fn() };
    const job = new AskGenerateReplyJob(generation as never, undefined);

    await job.handle({} as never);

    expect(generation.generate).not.toHaveBeenCalled();
  });
});
