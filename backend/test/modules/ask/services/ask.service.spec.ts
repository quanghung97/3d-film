// @ts-nocheck
import { jest } from '@jest/globals';
import { NotFoundException } from '@nestjs/common';

import { AskService } from '@/modules/ask/services/ask.service';
import { AskConversation } from '@/modules/ask/entities/ask-conversation.entity';
import { AskMessage } from '@/modules/ask/entities/ask-message.entity';
import { AskStreamEvent } from '@/modules/ask/entities/ask-stream-event.entity';
import { AskReport } from '@/modules/ask/entities/ask-report.entity';
import {
  AskMessageRole,
  AskMessageStatus,
  AskMode,
  AskPersonaId,
  AskQuotaState,
  AskStreamEventKind,
} from '@/modules/ask/enums';
import { User } from '@/modules/users/entities/user.entity';

function makeEm(overrides: Record<string, jest.Mock> = {}) {
  const tx = {
    findOne: jest.fn().mockResolvedValue(null),
    find: jest.fn().mockResolvedValue([]),
    create: jest.fn().mockImplementation((_Entity: unknown, data: any) => data),
    persist: jest.fn(),
    flush: jest.fn().mockResolvedValue(undefined),
    getConnection: jest.fn().mockReturnValue({ execute: jest.fn() }),
    getTransactionContext: jest.fn().mockReturnValue({}),
  };
  return {
    tx,
    transactional: jest.fn(async (work) => work(tx)),
    findOne: jest.fn().mockResolvedValue(null),
    find: jest.fn().mockResolvedValue([]),
    create: jest.fn(),
    flush: jest.fn().mockResolvedValue(undefined),
    findByCursor: jest.fn().mockResolvedValue({
      items: [],
      totalCount: undefined,
      startCursor: null,
      endCursor: null,
      hasNextPage: false,
      hasPrevPage: false,
    }),
    getConnection: jest
      .fn()
      .mockReturnValue({ execute: jest.fn().mockResolvedValue([]) }),
    fork: jest.fn(),
    ...overrides,
  };
}

const USER = {
  id: '11111111-1111-4111-8111-111111111111',
  timezone: 'UTC',
  askMode: AskMode.WESTERN,
  askPersonaId: AskPersonaId.DIGITAL_SOULMATE,
} as User;

describe('AskService realtime conversations', () => {
  let em: any;
  let quota: any;
  let jobs: any;
  let service: AskService;

  beforeEach(() => {
    jest.clearAllMocks();
    em = makeEm();
    em.fork.mockReturnValue(em);
    quota = {
      reserve: jest.fn().mockResolvedValue('quota:u1:ask-daily:20260915'),
      refund: jest.fn().mockResolvedValue(undefined),
    };
    jobs = { dispatch: jest.fn().mockResolvedValue(undefined) };
    service = new AskService(em, quota, jobs);
  });

  it('creates a conversation, reserves one quota slot in the transaction, and queues a durable assistant message', async () => {
    em.tx.findOne.mockImplementation((entity: unknown) =>
      entity === User ? Promise.resolve(USER) : Promise.resolve(null),
    );

    const result = await service.createConversation(USER.id, {
      clientMessageId: '11111111-1111-4111-8111-111111111112',
      message: 'What should I focus on next?',
      language: 'en',
      currentLatitude: 10.8231,
      currentLongitude: 106.6297,
    });

    expect(quota.reserve).toHaveBeenCalledWith(
      { userId: USER.id },
      'ask-daily',
      em.tx,
      expect.any(Date),
      'UTC',
    );
    expect(em.tx.getConnection().execute).toHaveBeenCalledWith(
      'select pg_advisory_xact_lock(?, ?)',
      [expect.any(Number), expect.any(Number)],
      'all',
      expect.anything(),
    );
    expect(em.tx.create).toHaveBeenCalledWith(
      AskConversation,
      expect.objectContaining({
        userId: USER.id,
        mode: AskMode.WESTERN,
        personaId: AskPersonaId.DIGITAL_SOULMATE,
      }),
      expect.any(Object),
    );
    expect(em.tx.create).toHaveBeenCalledWith(
      AskMessage,
      expect.objectContaining({
        role: AskMessageRole.USER,
        status: AskMessageStatus.COMPLETED,
        quotaState: AskQuotaState.RESERVED,
      }),
      expect.any(Object),
    );
    expect(em.tx.create).toHaveBeenCalledWith(
      AskMessage,
      expect.objectContaining({
        role: AskMessageRole.ASSISTANT,
        status: AskMessageStatus.QUEUED,
        latestEventSequence: 1,
      }),
      expect.any(Object),
    );
    expect(em.tx.create).toHaveBeenCalledWith(
      AskStreamEvent,
      expect.objectContaining({
        kind: AskStreamEventKind.STATUS,
        sequence: 1,
        payload: { status: AskMessageStatus.QUEUED },
      }),
      expect.any(Object),
    );
    expect(jobs.dispatch).toHaveBeenCalledWith(
      'ask-generate-reply',
      { assistantMessageId: result.assistantMessageId },
      { lane: 'low' },
    );
  });

  it('returns the original accepted result for a duplicate first-message id without reserving quota again', async () => {
    const conversation = {
      id: '22222222-2222-4222-8222-222222222222',
      userId: USER.id,
      initialClientMessageId: '11111111-1111-4111-8111-111111111112',
    };
    const userMessage = { id: 'u-message', conversationId: conversation.id };
    const assistant = {
      id: 'a-message',
      status: AskMessageStatus.QUEUED,
      latestEventSequence: 1,
    };
    em.tx.findOne.mockImplementation((entity: unknown, where: any) => {
      if (entity === AskConversation) return Promise.resolve(conversation);
      if (entity === AskMessage && where.clientMessageId) {
        return Promise.resolve(userMessage);
      }
      if (entity === AskMessage && where.replyToMessageId) {
        return Promise.resolve(assistant);
      }
      return Promise.resolve(null);
    });

    const result = await service.createConversation(USER.id, {
      clientMessageId: conversation.initialClientMessageId,
      message: 'same logical request',
      language: 'en',
      currentLatitude: 0,
      currentLongitude: 0,
    });

    expect(result).toEqual({
      conversationId: conversation.id,
      userMessageId: userMessage.id,
      assistantMessageId: assistant.id,
      generationStatus: AskMessageStatus.QUEUED,
      latestEventSequence: 1,
    });
    expect(quota.reserve).not.toHaveBeenCalled();
    expect(jobs.dispatch).not.toHaveBeenCalled();
  });

  it('rejects a distinct follow-up while an assistant generation is active', async () => {
    const conversation = {
      id: '33333333-3333-4333-8333-333333333333',
      userId: USER.id,
      nextOrdinal: 3,
    };
    em.tx.findOne.mockImplementation((entity: unknown, where: any) => {
      if (entity === AskConversation) return Promise.resolve(conversation);
      if (entity === User) return Promise.resolve(USER);
      if (entity === AskMessage && where.clientMessageId)
        return Promise.resolve(null);
      if (entity === AskMessage && where.status) {
        return Promise.resolve({ id: 'active-assistant' });
      }
      return Promise.resolve(null);
    });

    await expect(
      service.sendMessage(USER.id, conversation.id, {
        clientMessageId: '33333333-3333-4333-8333-333333333334',
        message: 'Can you tell me more?',
      }),
    ).rejects.toMatchObject({ code: 'RES-002', status: 409 });
    expect(quota.reserve).not.toHaveBeenCalled();
  });

  it('creates a follow-up pair with the next conversation ordinals', async () => {
    const conversation = {
      id: '33333333-3333-4333-8333-333333333333',
      userId: USER.id,
      nextOrdinal: 3,
    };
    em.tx.findOne.mockImplementation((entity: unknown, where: any) => {
      if (entity === AskConversation) return Promise.resolve(conversation);
      if (entity === User) return Promise.resolve(USER);
      if (entity === AskMessage && where.clientMessageId)
        return Promise.resolve(null);
      if (entity === AskMessage && where.role) return Promise.resolve(null);
      return Promise.resolve(null);
    });

    const result = await service.sendMessage(USER.id, conversation.id, {
      clientMessageId: '33333333-3333-4333-8333-333333333334',
      message: 'Can you tell me more?',
    });

    expect(quota.reserve).toHaveBeenCalledWith(
      { userId: USER.id },
      'ask-daily',
      em.tx,
      expect.any(Date),
      'UTC',
    );
    expect(em.tx.create).toHaveBeenCalledWith(
      AskMessage,
      expect.objectContaining({ ordinal: 3, role: AskMessageRole.USER }),
      expect.any(Object),
    );
    expect(em.tx.create).toHaveBeenCalledWith(
      AskMessage,
      expect.objectContaining({ ordinal: 4, role: AskMessageRole.ASSISTANT }),
      expect.any(Object),
    );
    expect(conversation.nextOrdinal).toBe(5);
    expect(jobs.dispatch).toHaveBeenCalledWith(
      'ask-generate-reply',
      { assistantMessageId: result.assistantMessageId },
      { lane: 'low' },
    );
  });

  it('keeps accepted work queued when immediate SQS dispatch fails', async () => {
    jobs.dispatch.mockRejectedValue(new Error('SQS unavailable'));
    em.tx.findOne.mockImplementation((entity: unknown) =>
      entity === User ? Promise.resolve(USER) : Promise.resolve(null),
    );

    await expect(
      service.createConversation(USER.id, {
        clientMessageId: '11111111-1111-4111-8111-111111111113',
        message: 'Queue me even if SQS is unavailable',
        language: 'en',
        currentLatitude: 0,
        currentLongitude: 0,
      }),
    ).resolves.toMatchObject({ generationStatus: AskMessageStatus.QUEUED });
  });

  it('maps one latest message per cursor-paginated conversation without an N+1 query', async () => {
    const conversation = {
      id: 'conversation-1',
      title: 'First question',
      lastReadAt: null,
      lastMessageAt: new Date('2026-09-15T00:00:00.000Z'),
      createdAt: new Date('2026-09-14T00:00:00.000Z'),
    };
    em.findByCursor.mockResolvedValue({
      items: [conversation],
      totalCount: undefined,
      startCursor: 'start',
      endCursor: 'end',
      hasNextPage: false,
      hasPrevPage: false,
    });
    em.getConnection().execute.mockResolvedValue([
      {
        conversationId: conversation.id,
        content: 'Complete reply',
        role: AskMessageRole.ASSISTANT,
        status: AskMessageStatus.COMPLETED,
        completedAt: new Date('2026-09-15T00:00:00.000Z'),
      },
    ]);

    const result = await service.listConversations(USER.id, { limit: 20 });

    expect(result.data).toEqual([
      expect.objectContaining({
        id: conversation.id,
        latestMessagePreview: 'Complete reply',
        hasUnreadReply: true,
      }),
    ]);
    expect(em.getConnection().execute).toHaveBeenCalledTimes(1);
  });

  it('returns a chronological message page for an owned conversation detail', async () => {
    const conversation = {
      id: 'conversation-1',
      userId: USER.id,
      mode: AskMode.WESTERN,
      personaId: AskPersonaId.DIGITAL_SOULMATE,
      language: 'en',
      currentLatitude: 0,
      currentLongitude: 0,
      title: 'Question',
      lastMessageAt: new Date(),
      createdAt: new Date(),
    };
    em.findOne.mockResolvedValue(conversation);
    em.findByCursor.mockResolvedValue({
      items: [
        {
          id: 'assistant',
          role: AskMessageRole.ASSISTANT,
          content: 'Reply',
          status: AskMessageStatus.COMPLETED,
          latestEventSequence: 3,
          createdAt: new Date(),
        },
        {
          id: 'user',
          role: AskMessageRole.USER,
          content: 'Question',
          status: AskMessageStatus.COMPLETED,
          latestEventSequence: 0,
          createdAt: new Date(),
        },
      ],
      totalCount: undefined,
      startCursor: 'newest',
      endCursor: 'oldest',
      hasNextPage: false,
      hasPrevPage: false,
    });

    const result = await service.getConversation(USER.id, conversation.id, {
      limit: 20,
    });

    expect(result.messages.data.map((message) => message.id)).toEqual([
      'user',
      'assistant',
    ]);
  });

  it('marks only an owned conversation as read', async () => {
    const conversation = { id: 'c1', userId: USER.id };
    em.findOne.mockResolvedValue(conversation);

    await service.markRead(USER.id, conversation.id);

    expect(conversation.lastReadAt).toBeInstanceOf(Date);
  });

  it('rejects reporting a missing or non-owned assistant message', async () => {
    em.findOne.mockResolvedValue(null);
    await expect(
      service.report(USER.id, 'missing', { reason: 'not relevant' }),
    ).rejects.toBeInstanceOf(NotFoundException);
    expect(em.tx.create).not.toHaveBeenCalled();
  });

  it('rejects reporting an assistant message that is still queued or generating', async () => {
    em.tx.findOne.mockResolvedValue({
      id: 'assistant-1',
      conversationId: 'conversation-1',
      role: AskMessageRole.ASSISTANT,
      status: AskMessageStatus.GENERATING,
    });

    await expect(
      service.report(USER.id, 'assistant-1', { reason: 'not relevant' }),
    ).rejects.toMatchObject({ code: 'RES-002', status: 409 });
    expect(em.tx.create).not.toHaveBeenCalled();
  });

  it('creates an owner-scoped report for a completed assistant message', async () => {
    const assistant = {
      id: 'assistant-1',
      conversationId: 'conversation-1',
      role: AskMessageRole.ASSISTANT,
      status: AskMessageStatus.COMPLETED,
    };
    em.tx.findOne.mockImplementation((entity: unknown) => {
      if (entity === AskMessage) return Promise.resolve(assistant);
      if (entity === AskConversation) {
        return Promise.resolve({
          id: assistant.conversationId,
          userId: USER.id,
        });
      }
      return Promise.resolve(null);
    });
    em.tx.create.mockImplementation((_Entity: unknown, data: any) => ({
      id: 'report-1',
      createdAt: new Date(),
      ...data,
    }));

    const result = await service.report(USER.id, assistant.id, {
      reason: 'not relevant',
    });

    expect(result).toMatchObject({
      id: 'report-1',
      assistantMessageId: assistant.id,
      reason: 'not relevant',
    });
  });
});
