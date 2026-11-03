// @ts-nocheck
import { jest } from '@jest/globals';
import { NotFoundException } from '@nestjs/common';

import { ConversationService } from '@/modules/conversation/services/conversation.service';
import { Conversation } from '@/modules/conversation/entities/conversation.entity';
import { Message } from '@/modules/conversation/entities/message.entity';
import { StreamEvent } from '@/modules/conversation/entities/stream-event.entity';
import { MessageReport } from '@/modules/conversation/entities/message-report.entity';
import {
  MessageRole,
  MessageStatus,
  ConversationMode,
  ConversationPersonaId,
  MessageQuotaState,
  StreamEventKind,
} from '@/modules/conversation/enums';
import { User } from '@/modules/users/entities/user.entity';
import { EncryptedType } from '@/common/database/encrypted.type';

const ENCRYPTION_KEY = '0'.repeat(64);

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
  conversationMode: ConversationMode.WESTERN,
  conversationPersonaId: ConversationPersonaId.DIGITAL_SOULMATE,
} as User;

const TRANSIT = {
  eventId: 'evt-mars-leo-20261005',
  title: 'Mars enters Leo',
  planet: 'Mars',
  occursAt: '2026-10-05T03:12:00Z',
  description: 'Mars brings **drive** to your creative house.',
};
const QUOTE = 'Mars brings drive to your creative house.';

describe('ConversationService realtime conversations', () => {
  const originalEncryptionKey = process.env.ENCRYPTION_KEY;
  let em: any;
  let quota: any;
  let jobs: any;
  let service: ConversationService;

  beforeEach(() => {
    jest.clearAllMocks();
    process.env.ENCRYPTION_KEY = ENCRYPTION_KEY;
    em = makeEm();
    em.fork.mockReturnValue(em);
    quota = {
      reserve: jest
        .fn()
        .mockResolvedValue('quota:u1:conversation-daily:20260915'),
      refund: jest.fn().mockResolvedValue(undefined),
    };
    jobs = { dispatch: jest.fn().mockResolvedValue(undefined) };
    service = new ConversationService(em, quota, jobs);
  });

  afterAll(() => {
    if (originalEncryptionKey === undefined) {
      delete process.env.ENCRYPTION_KEY;
    } else {
      process.env.ENCRYPTION_KEY = originalEncryptionKey;
    }
  });

  it('creates a conversation, reserves one quota slot in the transaction, and queues a durable assistant message', async () => {
    em.tx.findOne.mockImplementation((entity: unknown) =>
      entity === User ? Promise.resolve(USER) : Promise.resolve(null),
    );

    const result = await service.createConversation(USER.id, {
      clientMessageId: '11111111-1111-4111-8111-111111111112',
      message: 'What should I focus on next?',
      mode: ConversationMode.VEDIC,
      readingVoice: 'warm_friend',
      readingLength: 'deep',
      language: 'en',
      currentLatitude: 10.8231,
      currentLongitude: 106.6297,
    });

    expect(quota.reserve).toHaveBeenCalledWith(
      { userId: USER.id },
      'conversation-daily',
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
      Conversation,
      expect.objectContaining({
        userId: USER.id,
        mode: ConversationMode.VEDIC,
        personaId: ConversationPersonaId.WARM_FRIEND,
      }),
      expect.any(Object),
    );
    expect(em.tx.create).toHaveBeenCalledWith(
      Message,
      expect.objectContaining({
        role: MessageRole.USER,
        status: MessageStatus.COMPLETED,
        quotaState: MessageQuotaState.RESERVED,
      }),
      expect.any(Object),
    );
    expect(em.tx.create).toHaveBeenCalledWith(
      Message,
      expect.objectContaining({
        role: MessageRole.ASSISTANT,
        status: MessageStatus.QUEUED,
        latestEventSequence: 1,
      }),
      expect.any(Object),
    );
    expect(em.tx.create).toHaveBeenCalledWith(
      StreamEvent,
      expect.objectContaining({
        kind: StreamEventKind.STATUS,
        sequence: 1,
        payload: { status: MessageStatus.QUEUED },
      }),
      expect.any(Object),
    );
    expect(jobs.dispatch).toHaveBeenCalledWith(
      'conversation-generate-reply',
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
      status: MessageStatus.QUEUED,
      latestEventSequence: 1,
    };
    em.tx.findOne.mockImplementation((entity: unknown, where: any) => {
      if (entity === Conversation) return Promise.resolve(conversation);
      if (entity === Message && where.clientMessageId) {
        return Promise.resolve(userMessage);
      }
      if (entity === Message && where.replyToMessageId) {
        return Promise.resolve(assistant);
      }
      return Promise.resolve(null);
    });

    const result = await service.createConversation(USER.id, {
      clientMessageId: conversation.initialClientMessageId,
      message: 'same logical request',
      mode: ConversationMode.WESTERN,
      language: 'en',
      currentLatitude: 0,
      currentLongitude: 0,
    });

    expect(result).toEqual({
      conversationId: conversation.id,
      userMessageId: userMessage.id,
      assistantMessageId: assistant.id,
      generationStatus: MessageStatus.QUEUED,
      latestEventSequence: 1,
    });
    expect(quota.reserve).not.toHaveBeenCalled();
    expect(jobs.dispatch).not.toHaveBeenCalled();
  });

  it('stores the transit on the conversation and the quote on the first user message only', async () => {
    em.tx.findOne.mockImplementation((entity: unknown) =>
      entity === User ? Promise.resolve(USER) : Promise.resolve(null),
    );

    await service.createConversation(USER.id, {
      clientMessageId: '11111111-1111-4111-8111-111111111115',
      message: 'What does this mean for me?',
      mode: ConversationMode.WESTERN,
      readingVoice: 'warm_friend',
      language: 'en',
      transit: TRANSIT,
      quote: QUOTE,
    });

    expect(em.tx.create).toHaveBeenCalledWith(
      Conversation,
      expect.objectContaining({ transitContext: TRANSIT }),
      expect.any(Object),
    );
    const messages = em.tx.create.mock.calls
      .filter(([entity]) => entity === Message)
      .map(([, data]) => data);
    expect(
      messages.find((message) => message.role === MessageRole.USER),
    ).toMatchObject({
      ordinal: 1,
      content: 'What does this mean for me?',
      quote: QUOTE,
    });
    expect(
      messages.find((message) => message.role === MessageRole.ASSISTANT).quote,
    ).toBeUndefined();
  });

  it('ignores a new transit and quote on a duplicate first-message id and returns the original result', async () => {
    const conversation = {
      id: '22222222-2222-4222-8222-222222222222',
      userId: USER.id,
      initialClientMessageId: '11111111-1111-4111-8111-111111111112',
      transitContext: TRANSIT,
    };
    const userMessage = {
      id: 'u-message',
      conversationId: conversation.id,
      quote: QUOTE,
    };
    const assistant = {
      id: 'a-message',
      status: MessageStatus.GENERATING,
      latestEventSequence: 2,
    };
    em.tx.findOne.mockImplementation((entity: unknown, where: any) => {
      if (entity === Conversation) return Promise.resolve(conversation);
      if (entity === Message && where.clientMessageId) {
        return Promise.resolve(userMessage);
      }
      if (entity === Message && where.replyToMessageId) {
        return Promise.resolve(assistant);
      }
      return Promise.resolve(null);
    });

    const result = await service.createConversation(USER.id, {
      clientMessageId: conversation.initialClientMessageId,
      message: 'same logical request',
      mode: ConversationMode.WESTERN,
      readingVoice: 'warm_friend',
      language: 'en',
      transit: { ...TRANSIT, title: 'A different headline' },
      quote: 'A different passage',
    });

    expect(result).toEqual({
      conversationId: conversation.id,
      userMessageId: userMessage.id,
      assistantMessageId: assistant.id,
      generationStatus: MessageStatus.GENERATING,
      latestEventSequence: 2,
    });
    expect(em.tx.create).not.toHaveBeenCalled();
    expect(em.tx.flush).not.toHaveBeenCalled();
    expect(conversation.transitContext).toEqual(TRANSIT);
    expect(userMessage.quote).toBe(QUOTE);
  });

  it('rejects a distinct follow-up while an assistant generation is active', async () => {
    const conversation = {
      id: '33333333-3333-4333-8333-333333333333',
      userId: USER.id,
      nextOrdinal: 3,
    };
    em.tx.findOne.mockImplementation((entity: unknown, where: any) => {
      if (entity === Conversation) return Promise.resolve(conversation);
      if (entity === User) return Promise.resolve(USER);
      if (entity === Message && where.clientMessageId)
        return Promise.resolve(null);
      if (entity === Message && where.status) {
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
      if (entity === Conversation) return Promise.resolve(conversation);
      if (entity === User) return Promise.resolve(USER);
      if (entity === Message && where.clientMessageId)
        return Promise.resolve(null);
      if (entity === Message && where.role) return Promise.resolve(null);
      return Promise.resolve(null);
    });

    const result = await service.sendMessage(USER.id, conversation.id, {
      clientMessageId: '33333333-3333-4333-8333-333333333334',
      message: 'Can you tell me more?',
    });

    expect(quota.reserve).toHaveBeenCalledWith(
      { userId: USER.id },
      'conversation-daily',
      em.tx,
      expect.any(Date),
      'UTC',
    );
    expect(em.tx.create).toHaveBeenCalledWith(
      Message,
      expect.objectContaining({ ordinal: 3, role: MessageRole.USER }),
      expect.any(Object),
    );
    expect(em.tx.create).toHaveBeenCalledWith(
      Message,
      expect.objectContaining({ ordinal: 4, role: MessageRole.ASSISTANT }),
      expect.any(Object),
    );
    expect(conversation.nextOrdinal).toBe(5);
    expect(jobs.dispatch).toHaveBeenCalledWith(
      'conversation-generate-reply',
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
        mode: ConversationMode.WESTERN,
        language: 'en',
        currentLatitude: 0,
        currentLongitude: 0,
      }),
    ).resolves.toMatchObject({ generationStatus: MessageStatus.QUEUED });
  });

  it('maps one latest message per cursor-paginated conversation without an N+1 query', async () => {
    const encrypted = new EncryptedType();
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
        userContent: encrypted.convertToDatabaseValue('First question'),
        assistantContent: encrypted.convertToDatabaseValue('Complete reply'),
        assistantStatus: MessageStatus.COMPLETED,
        assistantCompletedAt: new Date('2026-09-15T00:00:00.000Z'),
      },
    ]);

    const result = await service.listConversations(USER.id, { limit: 20 });

    expect(result.data).toEqual([
      expect.objectContaining({
        id: conversation.id,
        latestMessagePreview: 'Complete reply',
        latestGenerationStatus: MessageStatus.COMPLETED,
        hasUnreadReply: true,
      }),
    ]);
    expect(em.getConnection().execute).toHaveBeenCalledTimes(1);
  });

  it('decrypts raw SQL latest-message projections before building previews', async () => {
    const encrypted = new EncryptedType();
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
        userContent: encrypted.convertToDatabaseValue('First question'),
        assistantContent: encrypted.convertToDatabaseValue('Secret reply'),
        assistantStatus: MessageStatus.COMPLETED,
        assistantCompletedAt: new Date('2026-09-15T00:00:00.000Z'),
      },
    ]);

    const result = await service.listConversations(USER.id, { limit: 20 });

    expect(result.data[0].latestMessagePreview).toBe('Secret reply');
  });

  it('previews the question while its reply is still being generated', async () => {
    const encrypted = new EncryptedType();
    const conversation = {
      id: 'conversation-1',
      title: 'First question',
      lastReadAt: null,
      lastMessageAt: new Date('2026-09-15T00:00:00.000Z'),
      createdAt: new Date('2026-09-15T00:00:00.000Z'),
    };
    em.findByCursor.mockResolvedValue({
      items: [conversation],
      totalCount: undefined,
      startCursor: 'start',
      endCursor: 'end',
      hasNextPage: false,
      hasPrevPage: false,
    });
    // An in-flight generation has no assistant content yet, so the row must
    // fall back to the question rather than showing an empty preview.
    em.getConnection().execute.mockResolvedValue([
      {
        conversationId: conversation.id,
        userContent: encrypted.convertToDatabaseValue(
          'What should I focus on today?',
        ),
        assistantContent: encrypted.convertToDatabaseValue(''),
        assistantStatus: MessageStatus.GENERATING,
        assistantCompletedAt: null,
      },
    ]);

    const result = await service.listConversations(USER.id, { limit: 20 });

    expect(result.data).toEqual([
      expect.objectContaining({
        id: conversation.id,
        latestMessagePreview: 'What should I focus on today?',
        latestGenerationStatus: MessageStatus.GENERATING,
        hasUnreadReply: false,
      }),
    ]);
  });

  it('orders the list by latest activity rather than creation time', async () => {
    em.findByCursor.mockResolvedValue({
      items: [],
      totalCount: undefined,
      startCursor: null,
      endCursor: null,
      hasNextPage: false,
      hasPrevPage: false,
    });
    em.getConnection().execute.mockResolvedValue([]);

    await service.listConversations(USER.id, { limit: 20 });

    // The filter and the covering index are both on lastMessageAt, so a
    // conversation that just received a reply has to surface at the top.
    expect(em.findByCursor).toHaveBeenCalledWith(
      Conversation,
      expect.objectContaining({
        orderBy: { lastMessageAt: 'DESC', id: 'DESC' },
      }),
    );
  });

  it('returns a chronological message page for an owned conversation detail', async () => {
    const conversation = {
      id: 'conversation-1',
      userId: USER.id,
      mode: ConversationMode.WESTERN,
      personaId: ConversationPersonaId.DIGITAL_SOULMATE,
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
          role: MessageRole.ASSISTANT,
          content: 'Reply',
          status: MessageStatus.COMPLETED,
          latestEventSequence: 3,
          createdAt: new Date(),
        },
        {
          id: 'user',
          role: MessageRole.USER,
          content: 'Question',
          status: MessageStatus.COMPLETED,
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
      after: 'older-page-cursor',
    });

    expect(result.messages.data.map((message) => message.id)).toEqual([
      'user',
      'assistant',
    ]);
    expect(em.findByCursor).toHaveBeenCalledWith(
      Message,
      expect.objectContaining({
        first: 20,
        after: 'older-page-cursor',
        // A failed assistant generation is persisted for SSE replay, audit and
        // the quota refund, but never rendered as history.
        where: {
          conversationId: conversation.id,
          $or: [
            { role: { $ne: MessageRole.ASSISTANT } },
            { status: { $ne: MessageStatus.FAILED } },
          ],
        },
      }),
    );
  });

  it('omits a failed assistant generation from the detail transcript', async () => {
    const conversation = {
      id: 'conversation-1',
      userId: USER.id,
      mode: ConversationMode.WESTERN,
      personaId: ConversationPersonaId.DIGITAL_SOULMATE,
      language: 'en',
      currentLatitude: null,
      currentLongitude: null,
      title: 'Question',
      lastMessageAt: new Date(),
      createdAt: new Date(),
    };
    em.findOne.mockResolvedValue(conversation);
    // Apply the service's own where clause to a mixed row set, so a filter that
    // stops excluding failed assistants fails here rather than passing silently.
    const rows = [
      {
        id: 'assistant-failed',
        role: MessageRole.ASSISTANT,
        content: '',
        status: MessageStatus.FAILED,
        failureCode: 'AI-001',
        latestEventSequence: 3,
        createdAt: new Date(),
      },
      {
        id: 'user',
        role: MessageRole.USER,
        content: 'Question',
        status: MessageStatus.COMPLETED,
        latestEventSequence: 0,
        createdAt: new Date(),
      },
    ];
    em.findByCursor.mockImplementation((_entity: unknown, options: any) =>
      Promise.resolve({
        items: rows.filter((row) =>
          options.where.$or.some((clause: any) =>
            clause.role
              ? row.role !== clause.role.$ne
              : row.status !== clause.status.$ne,
          ),
        ),
        totalCount: undefined,
        startCursor: 'newest',
        endCursor: 'oldest',
        hasNextPage: false,
        hasPrevPage: false,
      }),
    );

    const result = await service.getConversation(USER.id, conversation.id, {
      limit: 20,
    });

    expect(result.messages.data.map((message) => message.id)).toEqual(['user']);
  });

  it('loads two detail pages with the prior end cursor without gaps or overlap', async () => {
    const conversation = {
      id: 'conversation-1',
      userId: USER.id,
      mode: ConversationMode.WESTERN,
      personaId: ConversationPersonaId.DIGITAL_SOULMATE,
      language: 'en',
      currentLatitude: null,
      currentLongitude: null,
      title: 'Question',
      lastMessageAt: new Date(),
      createdAt: new Date(),
    };
    em.findOne.mockResolvedValue(conversation);
    em.findByCursor.mockImplementation((_entity: unknown, options: any) =>
      Promise.resolve(
        options.after
          ? {
              items: [
                {
                  id: 'message-1',
                  role: MessageRole.USER,
                  content: 'First question',
                  status: MessageStatus.COMPLETED,
                  latestEventSequence: 0,
                  createdAt: new Date(),
                },
              ],
              startCursor: 'cursor-message-1',
              endCursor: 'cursor-message-1',
              hasNextPage: false,
              hasPrevPage: true,
            }
          : {
              items: [
                {
                  id: 'message-3',
                  role: MessageRole.USER,
                  content: 'Latest question',
                  status: MessageStatus.COMPLETED,
                  latestEventSequence: 0,
                  createdAt: new Date(),
                },
                {
                  id: 'message-2',
                  role: MessageRole.ASSISTANT,
                  content: 'Latest answer',
                  status: MessageStatus.COMPLETED,
                  latestEventSequence: 3,
                  createdAt: new Date(),
                },
              ],
              startCursor: 'cursor-message-3',
              endCursor: 'cursor-message-2',
              hasNextPage: true,
              hasPrevPage: false,
            },
      ),
    );

    const firstPage = await service.getConversation(USER.id, conversation.id, {
      limit: 2,
    });
    const secondPage = await service.getConversation(USER.id, conversation.id, {
      limit: 2,
      after: firstPage.messages.meta.endCursor,
    });

    expect(firstPage.messages.data.map((message) => message.id)).toEqual([
      'message-2',
      'message-3',
    ]);
    expect(secondPage.messages.data.map((message) => message.id)).toEqual([
      'message-1',
    ]);
    expect(
      new Set([
        ...firstPage.messages.data.map((message) => message.id),
        ...secondPage.messages.data.map((message) => message.id),
      ]).size,
    ).toBe(3);
    expect(em.findByCursor.mock.calls[1][1]).toMatchObject({
      after: 'cursor-message-2',
    });
  });

  function detailConversation(overrides: object = {}) {
    return {
      id: 'conversation-1',
      userId: USER.id,
      mode: ConversationMode.WESTERN,
      personaId: ConversationPersonaId.DIGITAL_SOULMATE,
      language: 'en',
      currentLatitude: null,
      currentLongitude: null,
      title: 'Question',
      lastMessageAt: new Date(),
      createdAt: new Date(),
      ...overrides,
    };
  }

  function detailPage(userOverrides: object = {}) {
    return {
      items: [
        {
          id: 'assistant',
          role: MessageRole.ASSISTANT,
          content: 'Reply',
          status: MessageStatus.COMPLETED,
          latestEventSequence: 3,
          createdAt: new Date(),
        },
        {
          id: 'user',
          role: MessageRole.USER,
          content: 'What does this mean for me?',
          status: MessageStatus.COMPLETED,
          latestEventSequence: 0,
          createdAt: new Date(),
          ...userOverrides,
        },
      ],
      totalCount: undefined,
      startCursor: 'newest',
      endCursor: 'oldest',
      hasNextPage: false,
      hasPrevPage: false,
    };
  }

  it('returns the transit snapshot and the quote of the user message in the detail', async () => {
    em.findOne.mockResolvedValue(
      detailConversation({ transitContext: TRANSIT }),
    );
    em.findByCursor.mockResolvedValue(detailPage({ quote: QUOTE }));

    const result = await service.getConversation(USER.id, 'conversation-1', {
      limit: 20,
    });

    expect(result.transit).toEqual(TRANSIT);
    expect(
      result.messages.data.map(({ id, quote }) => ({ id, quote })),
    ).toEqual([
      { id: 'user', quote: QUOTE },
      { id: 'assistant', quote: null },
    ]);
  });

  it('echoes the upcoming-transit card context stored on the snapshot', async () => {
    const transit = {
      ...TRANSIT,
      astroNote: 'Mars transits your 5th house during your Mars period.',
      entryAt: '2026-10-05T03:12:00.000Z',
      exitAt: '2026-11-20T08:00:00.000Z',
    };
    em.findOne.mockResolvedValue(
      detailConversation({ transitContext: transit }),
    );
    em.findByCursor.mockResolvedValue(detailPage({ quote: null }));

    const result = await service.getConversation(USER.id, 'conversation-1', {
      limit: 20,
    });

    expect(result.transit).toEqual(transit);
  });

  it('returns null transit and quotes for a conversation not started from a transit', async () => {
    em.findOne.mockResolvedValue(detailConversation({ transitContext: null }));
    em.findByCursor.mockResolvedValue(detailPage({ quote: null }));

    const result = await service.getConversation(USER.id, 'conversation-1', {
      limit: 20,
    });

    expect(result.transit).toBeNull();
    expect(result.messages.data.map((message) => message.quote)).toEqual([
      null,
      null,
    ]);
  });

  it('creates a conversation without location when no fresh coordinates exist', async () => {
    em.tx.findOne.mockImplementation((entity: unknown) =>
      entity === User ? Promise.resolve(USER) : Promise.resolve(null),
    );

    await service.createConversation(USER.id, {
      clientMessageId: '11111111-1111-4111-8111-111111111114',
      message: 'No location should not block chat',
      mode: ConversationMode.WESTERN,
      language: 'en',
    });

    expect(em.tx.create).toHaveBeenCalledWith(
      Conversation,
      expect.objectContaining({
        currentLatitude: null,
        currentLongitude: null,
      }),
      expect.any(Object),
    );
  });

  it('marks only an owned conversation as read', async () => {
    const conversation = { id: 'c1', userId: USER.id };
    em.findOne.mockResolvedValue(conversation);

    await service.markRead(USER.id, conversation.id);

    expect(conversation.lastReadAt).toBeInstanceOf(Date);
  });

  describe('scoped read acknowledgement', () => {
    const completedAt = new Date('2026-10-01T10:00:00.000Z');
    const assistant = {
      id: 'a1',
      conversationId: 'c1',
      role: MessageRole.ASSISTANT,
      status: MessageStatus.COMPLETED,
      completedAt,
    };

    function arrange(message: any, updated = 1) {
      em.nativeUpdate = jest.fn().mockResolvedValue(updated);
      em.findOne.mockImplementation(async (Entity: unknown) =>
        Entity === Conversation ? { id: 'c1', userId: USER.id } : message,
      );
    }

    it('advances the marker to the persisted completedAt atomically and monotonically', async () => {
      arrange(assistant);

      await service.markRead(USER.id, 'c1', 'a1');

      expect(em.findOne).toHaveBeenCalledWith(Message, {
        id: 'a1',
        conversationId: 'c1',
        role: MessageRole.ASSISTANT,
      });
      expect(em.nativeUpdate).toHaveBeenCalledWith(
        Conversation,
        {
          id: 'c1',
          userId: USER.id,
          $or: [{ lastReadAt: null }, { lastReadAt: { $lt: completedAt } }],
        },
        { lastReadAt: completedAt },
      );
      expect(em.flush).not.toHaveBeenCalled();
    });

    it('treats a duplicate or out-of-order older ack as a no-op success', async () => {
      arrange(assistant, 0);

      await expect(
        service.markRead(USER.id, 'c1', 'a1'),
      ).resolves.toBeUndefined();
    });

    it('never sets the marker to the wall clock, preserving a newer unread completion', async () => {
      arrange(assistant);

      await service.markRead(USER.id, 'c1', 'a1');

      const [, , data] = em.nativeUpdate.mock.calls[0];
      expect(data.lastReadAt).toBe(completedAt);
    });

    it('rejects a non-owned conversation without updating', async () => {
      arrange(assistant);
      em.findOne.mockResolvedValue(null);

      await expect(
        service.markRead(USER.id, 'c1', 'a1'),
      ).rejects.toBeInstanceOf(NotFoundException);
      expect(em.nativeUpdate).not.toHaveBeenCalled();
    });

    it('rejects a missing, user-role, or other-conversation message as not found', async () => {
      arrange(null);

      await expect(
        service.markRead(USER.id, 'c1', 'a1'),
      ).rejects.toBeInstanceOf(NotFoundException);
      expect(em.nativeUpdate).not.toHaveBeenCalled();
    });

    it.each([
      MessageStatus.QUEUED,
      MessageStatus.GENERATING,
      MessageStatus.FAILED,
    ])('rejects a %s assistant message with RES-002', async (status) => {
      arrange({ ...assistant, status, completedAt: undefined });

      await expect(service.markRead(USER.id, 'c1', 'a1')).rejects.toMatchObject(
        { code: 'RES-002', status: 409 },
      );
      expect(em.nativeUpdate).not.toHaveBeenCalled();
    });

    it('rejects a completed row lacking completedAt', async () => {
      arrange({ ...assistant, completedAt: undefined });

      await expect(service.markRead(USER.id, 'c1', 'a1')).rejects.toMatchObject(
        { code: 'RES-002', status: 409 },
      );
    });
  });

  it('rejects reporting a missing assistant message', async () => {
    em.tx.findOne.mockResolvedValue(null);
    await expect(
      service.report(USER.id, 'missing', { reason: 'not relevant' }),
    ).rejects.toMatchObject({
      status: 404,
      message: 'Conversation message not found',
    });
    expect(em.tx.create).not.toHaveBeenCalled();
    expect(em.tx.persist).not.toHaveBeenCalled();
    expect(em.tx.flush).not.toHaveBeenCalled();
  });

  it.each([
    MessageStatus.QUEUED,
    MessageStatus.GENERATING,
    MessageStatus.COMPLETED,
    MessageStatus.FAILED,
  ])('hides a foreign %s assistant message when reporting', async (status) => {
    em.tx.findOne.mockImplementation((entity: unknown) =>
      Promise.resolve(
        entity === Message
          ? {
              id: 'foreign-assistant',
              conversationId: 'foreign-conversation',
              role: MessageRole.ASSISTANT,
              status,
            }
          : null,
      ),
    );

    await expect(
      service.report(USER.id, 'foreign-assistant', { reason: 'not relevant' }),
    ).rejects.toMatchObject({
      status: 404,
      message: 'Conversation message not found',
    });
    expect(em.tx.findOne).toHaveBeenCalledWith(Conversation, {
      id: 'foreign-conversation',
      userId: USER.id,
    });
    expect(em.tx.create).not.toHaveBeenCalled();
    expect(em.tx.persist).not.toHaveBeenCalled();
    expect(em.tx.flush).not.toHaveBeenCalled();
  });

  it.each([MessageStatus.QUEUED, MessageStatus.GENERATING])(
    'rejects reporting an owned %s assistant message with RES-002',
    async (status) => {
      em.tx.findOne.mockImplementation((entity: unknown) =>
        Promise.resolve(
          entity === Message
            ? {
                id: 'assistant-1',
                conversationId: 'conversation-1',
                role: MessageRole.ASSISTANT,
                status,
              }
            : { id: 'conversation-1', userId: USER.id },
        ),
      );

      await expect(
        service.report(USER.id, 'assistant-1', { reason: 'not relevant' }),
      ).rejects.toMatchObject({ code: 'RES-002', status: 409 });
      expect(em.tx.create).not.toHaveBeenCalled();
      expect(em.tx.persist).not.toHaveBeenCalled();
      expect(em.tx.flush).not.toHaveBeenCalled();
    },
  );

  it.each([MessageStatus.COMPLETED, MessageStatus.FAILED])(
    'creates an owner-scoped report for a %s assistant message',
    async (status) => {
      const assistant = {
        id: 'assistant-1',
        conversationId: 'conversation-1',
        role: MessageRole.ASSISTANT,
        status,
      };
      em.tx.findOne.mockImplementation((entity: unknown) => {
        if (entity === Message) return Promise.resolve(assistant);
        if (entity === Conversation) {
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
    },
  );

  it('requeues a failed assistant message and re-reserves its refunded quota', async () => {
    const assistant = {
      id: 'assistant-1',
      conversationId: 'conversation-1',
      role: MessageRole.ASSISTANT,
      status: MessageStatus.FAILED,
      failureCode: 'AI-001',
      failedAt: new Date(),
      attemptCount: 3,
      leaseUntil: new Date(),
      replyToMessageId: 'user-1',
      latestEventSequence: 3,
    };
    const userMessage = {
      id: 'user-1',
      conversationId: 'conversation-1',
      role: MessageRole.USER,
      status: MessageStatus.COMPLETED,
      quotaState: MessageQuotaState.REFUNDED,
      quotaKey: 'quota:u1:conversation-daily:20260916',
      createdAt: new Date(),
    };
    em.tx.findOne.mockImplementation((entity: unknown, where: any) => {
      if (entity === Message) {
        return Promise.resolve(
          where?.replyToMessageId ? assistant : userMessage,
        );
      }
      if (entity === Conversation) {
        return Promise.resolve({ id: 'conversation-1', userId: USER.id });
      }
      if (entity === User) return Promise.resolve(USER);
      return Promise.resolve(null);
    });

    // Keyed by the user message: the failed assistant is hidden from detail,
    // so its id is not available to the client.
    const result = await service.retryGeneration(
      USER.id,
      'conversation-1',
      userMessage.id,
    );

    expect(assistant.status).toBe(MessageStatus.QUEUED);
    expect(assistant.failureCode).toBeUndefined();
    expect(assistant.failedAt).toBeUndefined();
    expect(assistant.leaseUntil).toBeUndefined();
    expect(assistant.attemptCount).toBe(0);
    expect(assistant.nextDispatchAt).toBeInstanceOf(Date);
    // The failure already refunded the reservation, so a retry must take a new
    // slot — otherwise a second failure would refund a slot never reserved.
    expect(quota.reserve).toHaveBeenCalledWith(
      { userId: USER.id },
      'conversation-daily',
      em.tx,
      expect.any(Date),
      'UTC',
    );
    expect(userMessage.quotaState).toBe(MessageQuotaState.RESERVED);
    expect(jobs.dispatch).toHaveBeenCalled();
    expect(result).toMatchObject({
      conversationId: 'conversation-1',
      userMessageId: 'user-1',
      assistantMessageId: assistant.id,
      generationStatus: MessageStatus.QUEUED,
    });
  });

  it('keeps the event sequence watermark so a retry appends rather than collides', async () => {
    // stream_events has a UNIQUE (assistant_message_id, sequence); resetting the
    // watermark would collide and would silently drop replayed client events.
    const assistant = {
      id: 'assistant-1',
      conversationId: 'conversation-1',
      role: MessageRole.ASSISTANT,
      status: MessageStatus.FAILED,
      replyToMessageId: 'user-1',
      attemptCount: 1,
      latestEventSequence: 3,
    };
    em.tx.findOne.mockImplementation((entity: unknown, where: any) => {
      if (entity === Message) {
        return Promise.resolve(
          where?.replyToMessageId
            ? assistant
            : {
                id: 'user-1',
                quotaState: MessageQuotaState.REFUNDED,
                createdAt: new Date(),
              },
        );
      }
      if (entity === Conversation) {
        return Promise.resolve({ id: 'conversation-1', userId: USER.id });
      }
      if (entity === User) return Promise.resolve(USER);
      return Promise.resolve(null);
    });

    const result = await service.retryGeneration(
      USER.id,
      'conversation-1',
      'user-1',
    );

    expect(assistant.latestEventSequence).toBe(3);
    expect(result.latestEventSequence).toBe(3);
  });

  it('clears the failed partial reply on retry while keeping ids and the event watermark', async () => {
    const assistant = {
      id: 'assistant-1',
      conversationId: 'conversation-1',
      role: MessageRole.ASSISTANT,
      status: MessageStatus.FAILED,
      replyToMessageId: 'user-1',
      content: 'failed partial',
      attemptCount: 1,
      latestEventSequence: 7,
    };
    em.tx.findOne.mockImplementation((entity: unknown, where: any) => {
      if (entity === Message) {
        return Promise.resolve(
          where?.replyToMessageId
            ? assistant
            : { id: 'user-1', quotaState: MessageQuotaState.CONSUMED },
        );
      }
      if (entity === Conversation) {
        return Promise.resolve({ id: 'conversation-1', userId: USER.id });
      }
      if (entity === User) return Promise.resolve(USER);
      return Promise.resolve(null);
    });

    const result = await service.retryGeneration(
      USER.id,
      'conversation-1',
      'user-1',
    );

    expect(assistant.content).toBe('');
    expect(assistant.id).toBe('assistant-1');
    expect(assistant.latestEventSequence).toBe(7);
    expect(result.assistantMessageId).toBe('assistant-1');
    expect(result.latestEventSequence).toBe(7);
  });

  it.each([1, 3])(
    'resets the Core session only for first-turn retry (ordinal %s)',
    async (ordinal) => {
      const conversation = {
        id: 'conversation-1',
        userId: USER.id,
        engineSessionId: 'old-engine-session',
        currentLatitude: 21.0285,
        currentLongitude: 105.8542,
      };
      const userMessage = {
        id: 'user-1',
        ordinal,
        quotaState: MessageQuotaState.CONSUMED,
      };
      const assistant = {
        id: 'assistant-1',
        status: MessageStatus.FAILED,
        latestEventSequence: 7,
      };
      em.tx.findOne.mockImplementation((entity: unknown, where: any) => {
        if (entity === Message)
          return Promise.resolve(
            where?.replyToMessageId ? assistant : userMessage,
          );
        if (entity === Conversation) return Promise.resolve(conversation);
        if (entity === User) return Promise.resolve(USER);
        return Promise.resolve(null);
      });

      await service.retryGeneration(USER.id, conversation.id, userMessage.id);

      expect(conversation.engineSessionId).toBe(
        ordinal === 1 ? undefined : 'old-engine-session',
      );
      expect(conversation.currentLatitude).toBe(21.0285);
      expect(conversation.currentLongitude).toBe(105.8542);
      expect(assistant.latestEventSequence).toBe(7);
    },
  );

  it('rejects retrying a turn whose assistant reply is not failed', async () => {
    em.tx.findOne.mockImplementation((entity: unknown, where: any) => {
      if (entity === Message) {
        return Promise.resolve(
          where?.replyToMessageId
            ? {
                id: 'assistant-1',
                conversationId: 'conversation-1',
                role: MessageRole.ASSISTANT,
                status: MessageStatus.COMPLETED,
              }
            : { id: 'user-1', conversationId: 'conversation-1' },
        );
      }
      if (entity === Conversation) {
        return Promise.resolve({ id: 'conversation-1', userId: USER.id });
      }
      return Promise.resolve(null);
    });

    await expect(
      service.retryGeneration(USER.id, 'conversation-1', 'user-1'),
    ).rejects.toMatchObject({ code: 'RES-002', status: 409 });
    expect(jobs.dispatch).not.toHaveBeenCalled();
  });

  it('rejects retrying a missing or non-owned user message', async () => {
    em.tx.findOne.mockResolvedValue(null);

    await expect(
      service.retryGeneration(USER.id, 'conversation-1', 'missing'),
    ).rejects.toBeInstanceOf(NotFoundException);
    expect(jobs.dispatch).not.toHaveBeenCalled();
  });
});
