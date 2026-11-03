// @ts-nocheck
import { jest } from '@jest/globals';
import {
  JyotishError,
  JyotishInternalError,
  JyotishSessionNotFoundError,
} from 'public-vedic-sdk';

import { ConversationGenerationService } from '@/modules/conversation/services/conversation-generation.service';
import {
  CONVERSATION_TRANSIT_ASTRO_NOTE_CONTEXT_MAX,
  CONVERSATION_TRANSIT_DESCRIPTION_CONTEXT_MAX,
} from '@/modules/conversation/constants';
import { Conversation } from '@/modules/conversation/entities/conversation.entity';
import { Message } from '@/modules/conversation/entities/message.entity';
import { StreamEvent } from '@/modules/conversation/entities/stream-event.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { JournalEntry } from '@/modules/journal/entities/journal-entry.entity';
import { LifeEvent } from '@/modules/rectification/entities/life-event.entity';
import { User } from '@/modules/users/entities/user.entity';
import {
  MessageRole,
  MessageStatus,
  MessageQuotaState,
  StreamEventKind,
} from '@/modules/conversation/enums';

async function* chatEvents(events) {
  for (const event of events) yield event;
}

const TRANSIT = {
  eventId: 'evt-mars-leo-20261005',
  title: 'Mars enters Leo',
  planet: 'Mars',
  occursAt: '2026-10-05T03:12:00Z',
  description: 'Mars brings **drive** to your creative house.',
};
const QUOTE = 'Mars brings drive to your creative house.';
const ANSWERED = [
  { kind: 'text_delta', event: { content: 'Answer' } },
  { kind: 'done', event: { sessionId: 'engine-1', tokenUsage: {} } },
];

function makeHarness(events) {
  const conversation = {
    id: 'conversation-1',
    userId: 'user-1',
    mode: 'western',
    personaId: 'digital-soulmate',
    language: 'en',
    currentLatitude: 10,
    currentLongitude: 106,
    engineSessionId: undefined,
  };
  const user = {
    id: 'user-1',
    timezone: 'UTC',
    language: 'en',
    journalAiOptin: false,
  };
  const birth = {
    customerId: 'customer-1',
    chartId: 'chart-1',
    latitude: 21.0285,
    longitude: 105.8542,
  };
  const userMessage = {
    id: 'user-message',
    conversationId: conversation.id,
    role: MessageRole.USER,
    content: 'Please help',
    status: MessageStatus.COMPLETED,
    quotaState: MessageQuotaState.RESERVED,
    quotaKey: 'quota:user-1:conversation-daily:20260915',
    createdAt: new Date('2026-09-15T00:00:00.000Z'),
    latestEventSequence: 0,
  };
  const assistant = {
    id: 'assistant-message',
    conversationId: conversation.id,
    role: MessageRole.ASSISTANT,
    replyToMessageId: userMessage.id,
    content: '',
    status: MessageStatus.QUEUED,
    quotaState: undefined,
    attemptCount: 0,
    latestEventSequence: 0,
  };
  const createdEvents = [];
  const em = {
    fork: jest.fn(),
    transactional: jest.fn(async (work) => work(em)),
    findOne: jest.fn(async (entity, where) => {
      if (entity === Message) {
        if (where.id === assistant.id) return assistant;
        if (where.id === userMessage.id) return userMessage;
      }
      if (entity === Conversation && where.id === conversation.id) {
        return conversation;
      }
      if (entity === User && where.id === user.id) return user;
      if (entity === BirthData && where.ownerUserId === user.id) {
        return birth;
      }
      return null;
    }),
    find: jest.fn(async (entity) => {
      if (entity === JournalEntry || entity === LifeEvent) return [];
      if (entity === Message) return [];
      return [];
    }),
    create: jest.fn((entity, data) => {
      if (entity === StreamEvent) createdEvents.push(data);
      return data;
    }),
    persist: jest.fn(),
    flush: jest.fn().mockResolvedValue(undefined),
  };
  em.fork.mockReturnValue(em);
  const vedic = { chat: jest.fn(() => chatEvents(events)) };
  const quota = { refund: jest.fn().mockResolvedValue(undefined) };
  const notifications = {
    recordIntent: jest.fn().mockResolvedValue('notification-1'),
    dispatchPending: jest.fn().mockResolvedValue(undefined),
  };
  return {
    assistant,
    conversation,
    user,
    birth,
    userMessage,
    createdEvents,
    em,
    vedic,
    quota,
    notifications,
  };
}

describe('ConversationGenerationService', () => {
  it('bounds durable writes for a long stream while replay reconstructs the exact answer', async () => {
    const text = 'word '.repeat(2000);
    const harness = makeHarness([
      ...Array.from({ length: 2000 }, () => ({
        kind: 'text_delta',
        event: { content: 'word ' },
      })),
      { kind: 'done', event: {} },
    ]);
    const service = new ConversationGenerationService(
      harness.em,
      harness.vedic,
      harness.quota,
      harness.notifications,
    );
    await service.generate(harness.assistant.id);
    const deltas = harness.createdEvents.filter(
      (event) => event.kind === StreamEventKind.TEXT_DELTA,
    );
    expect(deltas.map((event) => event.content).join('')).toBe(text);
    expect(harness.assistant.content).toBe(text);
    expect(deltas.length).toBeLessThanOrEqual(12);
    expect(harness.em.transactional.mock.calls.length).toBeLessThanOrEqual(14);
    expect(harness.createdEvents.at(-1).kind).toBe(StreamEventKind.DONE);
  });

  it('flushes pending text during a provider pause before the next delta arrives', async () => {
    jest.useFakeTimers();
    try {
      const harness = makeHarness([]);
      let release;
      const paused = new Promise<void>((resolve) => {
        release = resolve;
      });
      harness.vedic.chat.mockImplementation(() =>
        (async function* () {
          yield {
            kind: 'text_delta',
            event: { content: 'visible during pause' },
          };
          await paused;
          yield { kind: 'done', event: {} };
        })(),
      );
      const service = new ConversationGenerationService(
        harness.em,
        harness.vedic,
        harness.quota,
        harness.notifications,
      );
      const running = service.generate(harness.assistant.id);
      await jest.advanceTimersByTimeAsync(150);
      expect(harness.assistant.content).toBe('visible during pause');
      expect(harness.assistant.status).toBe(MessageStatus.GENERATING);
      release();
      await running;
    } finally {
      jest.useRealTimers();
    }
  });

  it('flushes the remaining batch before a thrown provider failure and refunds exactly once', async () => {
    const harness = makeHarness([]);
    const failure = new Error('stream interrupted');
    harness.vedic.chat.mockImplementation(() =>
      (async function* () {
        yield { kind: 'text_delta', event: { content: 'Unflushed tail' } };
        throw failure;
      })(),
    );
    const service = new ConversationGenerationService(
      harness.em,
      harness.vedic,
      harness.quota,
      harness.notifications,
    );
    await service.generate(harness.assistant.id);
    expect(harness.assistant.content).toBe('Unflushed tail');
    expect(harness.createdEvents.map((event) => event.kind)).toEqual([
      StreamEventKind.STATUS,
      StreamEventKind.TEXT_DELTA,
      StreamEventKind.ERROR,
    ]);
    expect(harness.createdEvents.at(-1).payload.partial).toBe(true);
    expect(harness.quota.refund).toHaveBeenCalledTimes(1);
  });

  it('does not publish a buffered tail or complete after losing the attempt fence', async () => {
    const harness = makeHarness([]);
    const returned = jest.fn();
    harness.vedic.chat.mockImplementation(() =>
      (async function* () {
        try {
          yield { kind: 'text_delta', event: { content: 'Old owner tail' } };
          harness.assistant.attemptCount += 1;
          yield { kind: 'done', event: {} };
        } finally {
          returned();
        }
      })(),
    );
    const service = new ConversationGenerationService(
      harness.em,
      harness.vedic,
      harness.quota,
      harness.notifications,
    );
    await service.generate(harness.assistant.id);
    expect(harness.assistant.content).toBe('');
    expect(harness.assistant.status).toBe(MessageStatus.GENERATING);
    expect(harness.createdEvents.map((event) => event.kind)).toEqual([
      StreamEventKind.STATUS,
    ]);
    expect(harness.quota.refund).not.toHaveBeenCalled();
    expect(returned).toHaveBeenCalledTimes(1);
  });

  it('logs the Core error code and message with the failed assistant id', async () => {
    const harness = makeHarness([
      {
        kind: 'error',
        event: { code: 'MODEL_UNAVAILABLE', message: 'provider unavailable' },
      },
    ]);
    const logger = { warn: jest.fn() };
    const service = new ConversationGenerationService(
      harness.em,
      harness.vedic,
      harness.quota,
      harness.notifications,
      logger,
    );

    await service.generate(harness.assistant.id);

    expect(logger.warn).toHaveBeenCalledWith(
      expect.objectContaining({
        assistantMessageId: harness.assistant.id,
        errorType: 'ConversationGenerationFailure',
        errorCode: 'MODEL_UNAVAILABLE',
      }),
      expect.stringContaining('provider unavailable'),
    );
  });

  it('propagates worker cancellation without appending, completing or refunding after abort', async () => {
    const harness = makeHarness([]);
    const controller = new AbortController();
    const aborted = new Error('job deadline');
    const returned = jest.fn();
    harness.vedic.chat.mockImplementation((_request, options) => {
      expect(options.signal).toBe(controller.signal);
      return (async function* () {
        try {
          yield {
            kind: 'text_delta',
            event: { content: 'Buffered before timeout' },
          };
          controller.abort(aborted);
          yield { kind: 'done', event: {} };
        } finally {
          returned();
        }
      })();
    });
    const service = new ConversationGenerationService(
      harness.em,
      harness.vedic,
      harness.quota,
      harness.notifications,
    );
    await expect(
      service.generate(harness.assistant.id, controller.signal),
    ).rejects.toBe(aborted);
    expect(harness.assistant.content).toBe('');
    expect(harness.assistant.status).toBe(MessageStatus.GENERATING);
    expect(harness.quota.refund).not.toHaveBeenCalled();
    expect(returned).toHaveBeenCalledTimes(1);
  });

  it.each([
    { events: [] },
    {
      events: [{ kind: 'text_delta', event: { content: 'Tail without done' } }],
    },
  ])(
    'fails a truncated stream after preserving any buffered text',
    async ({ events }) => {
      const harness = makeHarness(events);
      const service = new ConversationGenerationService(
        harness.em,
        harness.vedic,
        harness.quota,
        harness.notifications,
      );
      await service.generate(harness.assistant.id);
      expect(harness.assistant.status).toBe(MessageStatus.FAILED);
      expect(harness.assistant.content).toBe(
        events.length ? 'Tail without done' : '',
      );
      expect(harness.createdEvents.at(-1).kind).toBe(StreamEventKind.ERROR);
      expect(harness.quota.refund).toHaveBeenCalledTimes(1);
    },
  );

  it('bounds an oversized provider chunk and ignores reasoning between text chunks', async () => {
    const answer = 'a'.repeat(3000) + 'tail';
    const harness = makeHarness([
      { kind: 'text_delta', event: { content: 'a'.repeat(3000) } },
      { kind: 'reasoning_delta', event: { content: 'private' } },
      { kind: 'text_delta', event: { content: '' } },
      { kind: 'text_delta', event: { content: 'tail' } },
      { kind: 'done', event: {} },
    ]);
    const service = new ConversationGenerationService(
      harness.em,
      harness.vedic,
      harness.quota,
      harness.notifications,
    );
    await service.generate(harness.assistant.id);
    const deltas = harness.createdEvents.filter(
      (event) => event.kind === StreamEventKind.TEXT_DELTA,
    );
    expect(deltas.map((event) => event.content).join('')).toBe(answer);
    expect(deltas).toHaveLength(3);
    expect(deltas.every((event) => event.content.length <= 1024)).toBe(true);
  });

  it('rejects an already aborted worker before claiming a message', async () => {
    const harness = makeHarness(ANSWERED);
    const controller = new AbortController();
    controller.abort(new Error('already timed out'));
    const service = new ConversationGenerationService(
      harness.em,
      harness.vedic,
      harness.quota,
      harness.notifications,
    );
    await expect(
      service.generate(harness.assistant.id, controller.signal),
    ).rejects.toThrow('already timed out');
    expect(harness.em.transactional).not.toHaveBeenCalled();
    expect(harness.vedic.chat).not.toHaveBeenCalled();
  });

  it.each(['refundByKey', 'rollbackByKey', 'rollback'])(
    'preserves the %s quota compatibility path when failing a buffered reply',
    async (capability) => {
      const harness = makeHarness([
        { kind: 'text_delta', event: { content: 'Partial' } },
        {
          kind: 'error',
          event: { code: 'UNAVAILABLE', message: 'provider down' },
        },
      ]);
      const quota = {
        [capability]: jest.fn().mockResolvedValue(undefined),
        periodKey: jest.fn().mockReturnValue('fallback-period-key'),
      };
      harness.userMessage.quotaKey = undefined;
      harness.userMessage.createdAt = undefined;
      harness.user.timezone = undefined;
      const service = new ConversationGenerationService(
        harness.em,
        harness.vedic,
        quota,
        harness.notifications,
      );
      await service.generate(harness.assistant.id);
      expect(harness.assistant.content).toBe('Partial');
      expect(harness.assistant.status).toBe(MessageStatus.FAILED);
      expect(quota[capability]).toHaveBeenCalledTimes(1);
      expect(harness.userMessage.quotaState).toBe(MessageQuotaState.REFUNDED);
      await service.generate(harness.assistant.id);
      expect(quota[capability]).toHaveBeenCalledTimes(1);
    },
  );

  it('flushes elapsed batches even while the provider yields immediately available events', async () => {
    jest.useFakeTimers();
    try {
      const harness = makeHarness([]);
      harness.vedic.chat.mockImplementation(() =>
        (async function* () {
          yield { kind: 'text_delta', event: { content: 'First' } };
          jest.setSystemTime(Date.now() + 101);
          yield { kind: 'text_delta', event: { content: 'Second' } };
          expect(harness.assistant.content).toBe('First');
          yield { kind: 'done', event: {} };
        })(),
      );
      const service = new ConversationGenerationService(
        harness.em,
        harness.vedic,
        harness.quota,
        harness.notifications,
      );
      await service.generate(harness.assistant.id);
      expect(
        harness.createdEvents
          .filter((event) => event.kind === StreamEventKind.TEXT_DELTA)
          .map((event) => event.content),
      ).toEqual(['First', 'Second']);
      expect(harness.assistant.status).toBe(MessageStatus.COMPLETED);
    } finally {
      jest.useRealTimers();
    }
  });

  it('keeps Unicode pairs intact across encrypted replay batch boundaries', async () => {
    const answer = 'a'.repeat(1023) + '🌙' + 'tail';
    const harness = makeHarness([
      { kind: 'text_delta', event: { content: answer } },
      { kind: 'done', event: {} },
    ]);
    const service = new ConversationGenerationService(
      harness.em,
      harness.vedic,
      harness.quota,
      harness.notifications,
    );
    await service.generate(harness.assistant.id);
    const deltas = harness.createdEvents.filter(
      (event) => event.kind === StreamEventKind.TEXT_DELTA,
    );
    expect(
      deltas
        .map((event) => Buffer.from(event.content, 'utf8').toString('utf8'))
        .join(''),
    ).toBe(answer);
    expect(harness.assistant.content).toBe(answer);
  });

  it('does not fail or refund a generation requeued by reconciliation while the provider errored', async () => {
    const harness = makeHarness([]);
    harness.vedic.chat.mockImplementation(() =>
      (async function* () {
        yield { kind: 'reasoning_delta', event: { content: 'internal' } };
        harness.assistant.status = MessageStatus.QUEUED;
        throw new Error('old provider error');
      })(),
    );
    const service = new ConversationGenerationService(
      harness.em,
      harness.vedic,
      harness.quota,
      harness.notifications,
    );
    await service.generate(harness.assistant.id);
    expect(harness.assistant.status).toBe(MessageStatus.QUEUED);
    expect(harness.quota.refund).not.toHaveBeenCalled();
    expect(harness.createdEvents.map((event) => event.kind)).toEqual([
      StreamEventKind.STATUS,
    ]);
  });

  it('records an Ask completion intent with the assistant transaction and publishes after commit', async () => {
    const harness = makeHarness(ANSWERED);
    const order = [];
    harness.em.transactional.mockImplementation(async (work) => {
      const result = await work(harness.em);
      order.push('commit');
      return result;
    });
    harness.notifications.recordIntent.mockImplementation(async () => {
      order.push('intent');
      return 'n1';
    });
    harness.notifications.dispatchPending.mockImplementation(async () => {
      order.push('dispatch');
    });
    const service = new ConversationGenerationService(
      harness.em,
      harness.vedic,
      harness.quota,
      harness.notifications,
    );
    await service.generate(harness.assistant.id);
    expect(harness.notifications.recordIntent).toHaveBeenCalledWith(
      harness.em,
      'user-1',
      expect.objectContaining({
        dedupKey: 'ask-answered:assistant-message',
        dueAt: expect.any(Date),
        payload: expect.objectContaining({
          type: 'ask-answered',
          data: {
            action: {
              version: 1,
              type: 'letters',
              conversationId: 'conversation-1',
            },
          },
        }),
      }),
    );
    expect(order.indexOf('dispatch')).toBeGreaterThan(order.indexOf('intent'));
    expect(order[order.indexOf('dispatch') - 1]).toBe('commit');
    expect(harness.notifications.dispatchPending).toHaveBeenCalledWith(['n1']);
    await service.generate(harness.assistant.id);
    expect(harness.notifications.recordIntent).toHaveBeenCalledTimes(1);
  });

  it('keeps a completed Ask and consumed quota when post-commit notification dispatch fails', async () => {
    const harness = makeHarness(ANSWERED);
    harness.notifications.dispatchPending.mockRejectedValue(
      new Error('SQS offline'),
    );
    const service = new ConversationGenerationService(
      harness.em,
      harness.vedic,
      harness.quota,
      harness.notifications,
    );
    await service.generate(harness.assistant.id);
    expect(harness.assistant.status).toBe(MessageStatus.COMPLETED);
    expect(harness.userMessage.quotaState).toBe(MessageQuotaState.CONSUMED);
    expect(harness.quota.refund).not.toHaveBeenCalled();
  });
  it('persists engine session, text deltas, and a terminal done event while consuming quota', async () => {
    const harness = makeHarness([
      { kind: 'session_started', event: { sessionId: 'engine-1' } },
      { kind: 'reasoning_delta', event: { content: 'private reasoning' } },
      { kind: 'text_delta', event: { content: 'Hello' } },
      { kind: 'text_delta', event: { content: ' world' } },
      { kind: 'done', event: { sessionId: 'engine-1', tokenUsage: {} } },
    ]);
    const service = new ConversationGenerationService(
      harness.em as never,
      harness.vedic as never,
      harness.quota as never,
      harness.notifications as never,
      undefined,
    );

    await service.generate(harness.assistant.id);

    expect(harness.vedic.chat).toHaveBeenCalledWith(
      expect.objectContaining({
        customerId: 'customer-1',
        chartId: 'chart-1',
        mode: 'western',
        personaId: 'digital-soulmate',
      }),
    );
    expect(harness.conversation.engineSessionId).toBe('engine-1');
    expect(harness.assistant.content).toBe('Hello world');
    expect(harness.assistant.status).toBe(MessageStatus.COMPLETED);
    expect(harness.userMessage.quotaState).toBe(MessageQuotaState.CONSUMED);
    expect(harness.conversation.lastMessageAt).toBeInstanceOf(Date);
    expect(harness.createdEvents.map((event) => event.kind)).toEqual([
      StreamEventKind.STATUS,
      StreamEventKind.TEXT_DELTA,
      StreamEventKind.DONE,
    ]);
    expect(
      harness.createdEvents
        .filter((event) => event.kind === StreamEventKind.TEXT_DELTA)
        .map((event) => event.content),
    ).toEqual(['Hello world']);
    expect(
      harness.createdEvents
        .filter((event) => event.kind === StreamEventKind.TEXT_DELTA)
        .every((event) => event.payload?.content === undefined),
    ).toBe(true);
    expect(JSON.stringify(harness.createdEvents)).not.toContain(
      'private reasoning',
    );
  });

  it('does not start a first-turn chat without the persisted chart id required by core-vedic', async () => {
    const harness = makeHarness([]);
    const baseFindOne = harness.em.findOne;
    harness.em.findOne = jest.fn(async (entity, where) => {
      if (
        entity === BirthData &&
        where.ownerUserId === harness.conversation.userId
      ) {
        return { customerId: 'customer-1' };
      }
      return baseFindOne(entity, where);
    });
    const service = new ConversationGenerationService(
      harness.em as never,
      harness.vedic as never,
      harness.quota as never,
      harness.notifications as never,
      undefined,
    );

    await service.generate(harness.assistant.id);

    expect(harness.vedic.chat).not.toHaveBeenCalled();
    expect(harness.assistant.status).toBe(MessageStatus.FAILED);
    expect(harness.userMessage.quotaState).toBe(MessageQuotaState.REFUNDED);
  });

  it('retains persisted partial text, emits terminal error, clears engine session, and refunds once on provider error', async () => {
    const harness = makeHarness([
      { kind: 'session_started', event: { sessionId: 'engine-1' } },
      { kind: 'text_delta', event: { content: 'Partial' } },
      {
        kind: 'error',
        event: { code: 'UNAVAILABLE', message: 'provider down' },
      },
    ]);
    const service = new ConversationGenerationService(
      harness.em as never,
      harness.vedic as never,
      harness.quota as never,
      harness.notifications as never,
      undefined,
    );

    await service.generate(harness.assistant.id);

    expect(harness.assistant.content).toBe('Partial');
    expect(harness.assistant.status).toBe(MessageStatus.FAILED);
    expect(harness.assistant.failureCode).toBe('AI-001');
    expect(harness.conversation.engineSessionId).toBeNull();
    expect(harness.userMessage.quotaState).toBe(MessageQuotaState.REFUNDED);
    expect(harness.quota.refund).toHaveBeenCalledWith(
      harness.userMessage.quotaKey,
      harness.em,
    );
    expect(harness.createdEvents.at(-1)).toMatchObject({
      kind: StreamEventKind.ERROR,
      payload: expect.objectContaining({ partial: true, refunded: true }),
    });
  });

  it('fences a late stream attempt after a newer worker has claimed the generation', async () => {
    const harness = makeHarness([]);
    harness.vedic.chat.mockImplementation(async function* () {
      yield { kind: 'session_started', event: { sessionId: 'engine-1' } };
      // Simulate reconciliation + another worker claiming the same row after
      // the first worker was delayed. Late attempt-1 output must be ignored.
      harness.assistant.attemptCount = 2;
      harness.assistant.status = MessageStatus.GENERATING;
      yield { kind: 'text_delta', event: { content: 'stale text' } };
      yield { kind: 'done', event: { sessionId: 'engine-1', tokenUsage: {} } };
    });
    const service = new ConversationGenerationService(
      harness.em as never,
      harness.vedic as never,
      harness.quota as never,
      harness.notifications as never,
      undefined,
    );

    await service.generate(harness.assistant.id);

    expect(harness.assistant.content).toBe('');
    expect(harness.assistant.status).toBe(MessageStatus.GENERATING);
    expect(harness.userMessage.quotaState).toBe(MessageQuotaState.RESERVED);
    expect(harness.createdEvents.map((event) => event.kind)).toEqual([
      StreamEventKind.STATUS,
    ]);
  });

  it('requeues an expired empty generation while its retry budget remains', async () => {
    const harness = makeHarness([]);
    harness.assistant.status = MessageStatus.GENERATING;
    harness.assistant.attemptCount = 1;
    harness.assistant.leaseUntil = new Date(0);
    const service = new ConversationGenerationService(
      harness.em as never,
      harness.vedic as never,
      harness.quota as never,
      harness.notifications as never,
      undefined,
    );

    await expect(service.reconcileExpired(harness.assistant.id)).resolves.toBe(
      'requeued',
    );

    expect(harness.assistant.status).toBe(MessageStatus.QUEUED);
    expect(harness.assistant.nextDispatchAt).toBeInstanceOf(Date);
    expect(harness.assistant.latestEventSequence).toBe(1);
    expect(harness.createdEvents).toEqual([
      expect.objectContaining({
        sequence: 1,
        kind: StreamEventKind.STATUS,
        payload: { status: MessageStatus.QUEUED },
      }),
    ]);
    expect(harness.quota.refund).not.toHaveBeenCalled();
  });

  it('fails and refunds an expired generation that already has partial output', async () => {
    const harness = makeHarness([]);
    harness.assistant.status = MessageStatus.GENERATING;
    harness.assistant.attemptCount = 1;
    harness.assistant.leaseUntil = new Date(0);
    harness.assistant.content = 'partial answer';
    const service = new ConversationGenerationService(
      harness.em as never,
      harness.vedic as never,
      harness.quota as never,
      harness.notifications as never,
      undefined,
    );

    await expect(service.reconcileExpired(harness.assistant.id)).resolves.toBe(
      'failed',
    );

    expect(harness.assistant.status).toBe(MessageStatus.FAILED);
    expect(harness.userMessage.quotaState).toBe(MessageQuotaState.REFUNDED);
    expect(harness.quota.refund).toHaveBeenCalledTimes(1);
  });

  it('terminally fails without refund when the account is missing during finalizeFailure, instead of escaping generate() and causing an SQS redrive', async () => {
    const harness = makeHarness([
      { kind: 'session_started', event: { sessionId: 'engine-1' } },
      { kind: 'text_delta', event: { content: 'Partial' } },
      {
        kind: 'error',
        event: { code: 'UNAVAILABLE', message: 'provider down' },
      },
    ]);
    const baseFindOne = harness.em.findOne;
    harness.em.findOne = jest.fn(async (entity, where) => {
      if (entity === User) return null;
      return baseFindOne(entity, where);
    });
    const service = new ConversationGenerationService(
      harness.em as never,
      harness.vedic as never,
      harness.quota as never,
      harness.notifications as never,
      undefined,
    );

    await expect(
      service.generate(harness.assistant.id),
    ).resolves.toBeUndefined();

    expect(harness.assistant.status).toBe(MessageStatus.FAILED);
    expect(harness.assistant.failureCode).toBe('AI-001');
    expect(harness.userMessage.quotaState).toBe(MessageQuotaState.RESERVED);
    expect(harness.quota.refund).not.toHaveBeenCalled();
  });

  describe('current location', () => {
    function serviceFor(harness) {
      return new ConversationGenerationService(
        harness.em,
        harness.vedic,
        harness.quota,
        harness.notifications,
      );
    }

    it.each([
      ['absent', undefined, undefined],
      ['null', null, null],
      ['partial', 10, null],
      ['non-finite', Number.NaN, 106],
    ])(
      'uses the natal location pair when current coordinates are %s',
      async (_label, latitude, longitude) => {
        const harness = makeHarness(ANSWERED);
        harness.conversation.currentLatitude = latitude;
        harness.conversation.currentLongitude = longitude;
        harness.user.timezone = 'Asia/Ho_Chi_Minh';

        await serviceFor(harness).generate(harness.assistant.id);

        expect(harness.vedic.chat.mock.calls[0][0]).toMatchObject({
          currentLatitude: harness.birth.latitude,
          currentLongitude: harness.birth.longitude,
          currentTimezone: 'Asia/Ho_Chi_Minh',
        });
        expect(harness.assistant.status).toBe(MessageStatus.COMPLETED);
      },
    );

    it.each([
      [10, 106],
      [0, 0],
    ])('keeps current coordinates %s, %s', async (latitude, longitude) => {
      const harness = makeHarness(ANSWERED);
      harness.conversation.currentLatitude = latitude;
      harness.conversation.currentLongitude = longitude;

      await serviceFor(harness).generate(harness.assistant.id);

      expect(harness.vedic.chat.mock.calls[0][0]).toMatchObject({
        currentLatitude: latitude,
        currentLongitude: longitude,
      });
    });

    it.each([
      [null, null],
      [21, undefined],
      [21, Number.POSITIVE_INFINITY],
    ])(
      'fails and refunds before calling Core when neither location pair is valid (%s, %s)',
      async (latitude, longitude) => {
        const harness = makeHarness(ANSWERED);
        harness.conversation.currentLatitude = null;
        harness.conversation.currentLongitude = null;
        harness.birth.latitude = latitude;
        harness.birth.longitude = longitude;

        await serviceFor(harness).generate(harness.assistant.id);

        expect(harness.vedic.chat).not.toHaveBeenCalled();
        expect(harness.assistant.status).toBe(MessageStatus.FAILED);
        expect(harness.assistant.failureCode).toBe('AI-001');
        expect(harness.userMessage.quotaState).toBe(MessageQuotaState.REFUNDED);
        expect(harness.quota.refund).toHaveBeenCalledTimes(1);
        expect(harness.createdEvents.at(-1)).toMatchObject({
          kind: StreamEventKind.ERROR,
          payload: { partial: false, refunded: true },
        });
      },
    );

    it('uses natal coordinates when retrying a persisted conversation with null location', async () => {
      const harness = makeHarness(ANSWERED);
      harness.conversation.currentLatitude = null;
      harness.conversation.currentLongitude = null;
      harness.assistant.status = MessageStatus.GENERATING;
      harness.assistant.attemptCount = 1;
      harness.assistant.leaseUntil = new Date(0);
      const service = serviceFor(harness);

      expect(await service.reconcileExpired(harness.assistant.id)).toBe(
        'requeued',
      );
      await service.generate(harness.assistant.id);

      expect(harness.vedic.chat.mock.calls[0][0]).toMatchObject({
        currentLatitude: harness.birth.latitude,
        currentLongitude: harness.birth.longitude,
      });
      expect(harness.assistant.attemptCount).toBe(2);
      expect(harness.assistant.status).toBe(MessageStatus.COMPLETED);
      expect(harness.quota.refund).not.toHaveBeenCalled();
    });

    it('continues an existing engine session without requiring either location pair', async () => {
      const harness = makeHarness(ANSWERED);
      harness.conversation.engineSessionId = 'engine-1';
      harness.conversation.currentLatitude = null;
      harness.conversation.currentLongitude = null;
      harness.birth.latitude = null;
      harness.birth.longitude = null;

      await serviceFor(harness).generate(harness.assistant.id);

      const request = harness.vedic.chat.mock.calls[0][0];
      expect(request.sessionId).toBe('engine-1');
      expect(request).not.toHaveProperty('currentLatitude');
      expect(request).not.toHaveProperty('currentLongitude');
      expect(
        harness.em.findOne.mock.calls.some(([entity]) => entity === BirthData),
      ).toBe(false);
      expect(harness.assistant.status).toBe(MessageStatus.COMPLETED);
    });
  });

  describe('reading length', () => {
    function serviceFor(harness) {
      return new ConversationGenerationService(
        harness.em as never,
        harness.vedic as never,
        harness.quota as never,
        harness.notifications as never,
        undefined,
      );
    }

    it.each([
      ['brief', 'short'],
      ['balanced', 'medium'],
      ['deep', 'long'],
    ])(
      "sends the user's %s reading length as responseLength %s",
      async (preferred, expected) => {
        const harness = makeHarness(ANSWERED);
        harness.user.preferredInterpretationLength = preferred;

        await serviceFor(harness).generate(harness.assistant.id);

        expect(harness.vedic.chat.mock.calls[0][0].responseLength).toBe(
          expected,
        );
      },
    );

    it('keeps the reading length on a follow-up turn', async () => {
      const harness = makeHarness(ANSWERED);
      harness.conversation.engineSessionId = 'engine-1';
      harness.user.preferredInterpretationLength = 'deep';

      await serviceFor(harness).generate(harness.assistant.id);

      const request = harness.vedic.chat.mock.calls[0][0];
      expect(request.sessionId).toBe('engine-1');
      expect(request.responseLength).toBe('long');
    });

    it('leaves responseLength unset when the user has no preference', async () => {
      const harness = makeHarness(ANSWERED);

      await serviceFor(harness).generate(harness.assistant.id);

      expect(harness.vedic.chat.mock.calls[0][0]).not.toHaveProperty(
        'responseLength',
      );
    });
  });

  describe('transit and quote context', () => {
    function serviceFor(harness) {
      return new ConversationGenerationService(
        harness.em as never,
        harness.vedic as never,
        harness.quota as never,
        harness.notifications as never,
        undefined,
      );
    }

    function sentMessage(harness): string {
      return harness.vedic.chat.mock.calls[0][0].message;
    }

    it('sends the bare question when there is no transit, quote, memory or history', async () => {
      const harness = makeHarness(ANSWERED);

      await serviceFor(harness).generate(harness.assistant.id);

      expect(sentMessage(harness)).toBe('Please help');
    });

    it.each([
      { turn: 'first turn', engineSessionId: undefined },
      { turn: 'follow-up', engineSessionId: 'engine-1' },
    ])(
      'does not load or send journal and life-event memory for an opted-in $turn',
      async ({ engineSessionId }) => {
        const harness = makeHarness(ANSWERED);
        harness.user.journalAiOptin = true;
        harness.conversation.engineSessionId = engineSessionId;
        harness.em.find.mockImplementation(async (entity) => {
          if (entity === JournalEntry)
            return [{ body: 'Private journal body' }];
          if (entity === LifeEvent) {
            return [{ description: 'Private life event' }];
          }
          return [];
        });

        await serviceFor(harness).generate(harness.assistant.id);

        expect(sentMessage(harness)).toBe(harness.userMessage.content);
        expect(
          harness.em.find.mock.calls.filter(
            ([entity]) => entity === JournalEntry || entity === LifeEvent,
          ),
        ).toEqual([]);
      },
    );

    it('sends only the current question and engine session on a follow-up with local history', async () => {
      const harness = makeHarness(ANSWERED);
      harness.conversation.engineSessionId = 'engine-1';
      harness.assistant.ordinal = 4;
      harness.userMessage.ordinal = 3;
      harness.userMessage.content = 'And for my work?';
      harness.em.find.mockImplementation(async (entity) =>
        entity === Message
          ? [
              { role: MessageRole.USER, content: 'Old Q', ordinal: 1 },
              { role: MessageRole.ASSISTANT, content: 'Old A', ordinal: 2 },
            ]
          : [],
      );

      await serviceFor(harness).generate(harness.assistant.id);

      expect(harness.vedic.chat.mock.calls[0][0]).toMatchObject({
        sessionId: 'engine-1',
        message: 'And for my work?',
      });
    });

    it('frames a first turn with the transit, then the quoted passage, then the question', async () => {
      const harness = makeHarness(ANSWERED);
      harness.conversation.transitContext = TRANSIT;
      harness.userMessage.content = 'What does this mean for me?';
      harness.userMessage.quote = QUOTE;

      await serviceFor(harness).generate(harness.assistant.id);

      const message = sentMessage(harness);
      expect(message).toContain('- Title: Mars enters Leo');
      expect(message).toContain('- Planet: Mars');
      expect(message).toContain('- Occurs at: 2026-10-05T03:12:00Z');
      expect(message).toContain(
        '- Reading: Mars brings **drive** to your creative house.',
      );
      expect(message).toContain(`"${QUOTE}"`);
      expect(message.indexOf('- Title:')).toBeLessThan(
        message.indexOf(`"${QUOTE}"`),
      );
      expect(message.endsWith('\n\nWhat does this mean for me?')).toBe(true);
    });

    it('leaves out the window and note lines for a transit without card context', async () => {
      const harness = makeHarness(ANSWERED);
      harness.conversation.transitContext = TRANSIT;

      await serviceFor(harness).generate(harness.assistant.id);

      const message = sentMessage(harness);
      expect(message).not.toContain('- Window:');
      expect(message).not.toContain('- Astrological note:');
    });

    it('adds the window and the astrological note of an upcoming-transit card', async () => {
      const harness = makeHarness(ANSWERED);
      harness.conversation.transitContext = {
        ...TRANSIT,
        astroNote: 'Mars transits your 5th house during your Mars period.',
        entryAt: '2026-10-05T03:12:00.000Z',
        exitAt: '2026-11-20T08:00:00.000Z',
      };

      await serviceFor(harness).generate(harness.assistant.id);

      const message = sentMessage(harness);
      expect(message).toContain(
        '- Window: 2026-10-05T03:12:00.000Z → 2026-11-20T08:00:00.000Z',
      );
      expect(message).toContain(
        '- Astrological note: Mars transits your 5th house during your Mars period.',
      );
    });

    it('keeps the window line when only one side of it is known', async () => {
      const entryOnly = makeHarness(ANSWERED);
      entryOnly.conversation.transitContext = {
        ...TRANSIT,
        entryAt: '2026-10-05T03:12:00.000Z',
      };
      const exitOnly = makeHarness(ANSWERED);
      exitOnly.conversation.transitContext = {
        ...TRANSIT,
        exitAt: '2026-11-20T08:00:00.000Z',
      };

      await serviceFor(entryOnly).generate(entryOnly.assistant.id);
      await serviceFor(exitOnly).generate(exitOnly.assistant.id);

      expect(sentMessage(entryOnly)).toContain(
        '- Window: 2026-10-05T03:12:00.000Z →\n',
      );
      expect(sentMessage(exitOnly)).toContain(
        '- Window: → 2026-11-20T08:00:00.000Z\n',
      );
    });

    it('cuts a long astrological note by code point', async () => {
      const harness = makeHarness(ANSWERED);
      const kept = 'x'.repeat(CONVERSATION_TRANSIT_ASTRO_NOTE_CONTEXT_MAX - 2);
      harness.conversation.transitContext = {
        ...TRANSIT,
        astroNote: `${kept}🔥${'y'.repeat(100)}`,
      };

      await serviceFor(harness).generate(harness.assistant.id);

      const message = sentMessage(harness);
      expect(CONVERSATION_TRANSIT_ASTRO_NOTE_CONTEXT_MAX).toBe(1000);
      expect(message.isWellFormed()).toBe(true);
      expect(message).toContain(`- Astrological note: ${kept}🔥…`);
      expect(message).not.toContain('yy');
    });

    it('keeps the transit on a follow-up without resending earlier questions, answers or quotes', async () => {
      const harness = makeHarness(ANSWERED);
      harness.conversation.engineSessionId = 'engine-1';
      harness.conversation.transitContext = TRANSIT;
      harness.assistant.ordinal = 4;
      harness.userMessage.ordinal = 3;
      harness.userMessage.content = 'And for my work?';
      harness.em.find = jest.fn(async (entity) =>
        entity === Message
          ? [
              {
                role: MessageRole.USER,
                ordinal: 1,
                content: 'What does this mean for me?',
                quote: QUOTE,
              },
              {
                role: MessageRole.ASSISTANT,
                ordinal: 2,
                content: 'It brings energy.',
                quote: null,
              },
            ]
          : [],
      );

      await serviceFor(harness).generate(harness.assistant.id);

      const request = harness.vedic.chat.mock.calls[0][0];
      expect(request.sessionId).toBe('engine-1');
      expect(request.message).toContain('- Title: Mars enters Leo');
      expect(request.message).not.toContain(
        'Earlier completed conversation turns:',
      );
      expect(request.message).not.toContain('What does this mean for me?');
      expect(request.message).not.toContain('It brings energy.');
      expect(request.message).not.toContain(QUOTE);
      expect(request.message.endsWith('\n\nAnd for my work?')).toBe(true);
    });

    it('truncates a long transit reading in the prompt', async () => {
      const harness = makeHarness(ANSWERED);
      harness.conversation.transitContext = {
        ...TRANSIT,
        description: 'x'.repeat(4000),
      };

      await serviceFor(harness).generate(harness.assistant.id);

      const message = sentMessage(harness);
      expect(message).toContain(
        `- Reading: ${'x'.repeat(CONVERSATION_TRANSIT_DESCRIPTION_CONTEXT_MAX - 1)}…`,
      );
      expect(message).not.toContain(
        'x'.repeat(CONVERSATION_TRANSIT_DESCRIPTION_CONTEXT_MAX),
      );
    });

    it('never cuts the reading inside a surrogate pair, which gRPC would encode as invalid UTF-8', async () => {
      const harness = makeHarness(ANSWERED);
      const kept = 'x'.repeat(CONVERSATION_TRANSIT_DESCRIPTION_CONTEXT_MAX - 2);
      harness.conversation.transitContext = {
        ...TRANSIT,
        description: `${kept}🔥${'y'.repeat(100)}`,
      };

      await serviceFor(harness).generate(harness.assistant.id);

      const message = sentMessage(harness);
      expect(message.isWellFormed()).toBe(true);
      expect(message).toContain(`- Reading: ${kept}🔥…`);
    });
  });

  it('terminally fails without refund when the conversation is missing during finalizeFailure, instead of escaping generate() and causing an SQS redrive', async () => {
    const harness = makeHarness([
      { kind: 'session_started', event: { sessionId: 'engine-1' } },
      { kind: 'text_delta', event: { content: 'Partial' } },
      {
        kind: 'error',
        event: { code: 'UNAVAILABLE', message: 'provider down' },
      },
    ]);
    const baseFindOne = harness.em.findOne;
    harness.em.findOne = jest.fn(async (entity, where) => {
      if (entity === Conversation) return null;
      return baseFindOne(entity, where);
    });
    const service = new ConversationGenerationService(
      harness.em as never,
      harness.vedic as never,
      harness.quota as never,
      harness.notifications as never,
      undefined,
    );

    await expect(
      service.generate(harness.assistant.id),
    ).resolves.toBeUndefined();

    expect(harness.assistant.status).toBe(MessageStatus.FAILED);
    expect(harness.assistant.failureCode).toBe('AI-001');
    expect(harness.userMessage.quotaState).toBe(MessageQuotaState.RESERVED);
    expect(harness.quota.refund).not.toHaveBeenCalled();
  });
  describe('stale engine session recovery', () => {
    const NOT_FOUND = {
      kind: 'error',
      event: { code: 'SESSION_NOT_FOUND', message: 'session gone' },
    };
    const FRESH = [
      { kind: 'session_started', event: { sessionId: 'engine-2' } },
      { kind: 'text_delta', event: { content: 'Recovered' } },
      { kind: 'done', event: { sessionId: 'engine-2', tokenUsage: {} } },
    ];

    function staleHarness(...streams) {
      const harness = makeHarness([]);
      harness.conversation.engineSessionId = 'engine-stale';
      harness.conversation.transitContext = TRANSIT;
      harness.userMessage.quote = QUOTE;
      harness.em.find.mockImplementation(async (entity) => {
        if (entity === Message) {
          return [
            { role: MessageRole.USER, content: 'Old Q', ordinal: 1 },
            { role: MessageRole.ASSISTANT, content: 'Old A', ordinal: 2 },
          ];
        }
        return [];
      });
      harness.vedic.chat
        .mockReset()
        .mockImplementation(() => chatEvents(streams.shift() ?? []));
      harness.service = new ConversationGenerationService(
        harness.em as never,
        harness.vedic as never,
        harness.quota as never,
        harness.notifications as never,
        undefined,
      );
      return harness;
    }

    it('clears the stale session and retries once as a first turn in the same claim', async () => {
      const harness = staleHarness([NOT_FOUND], FRESH);

      await harness.service.generate(harness.assistant.id);

      expect(harness.vedic.chat).toHaveBeenCalledTimes(2);
      const [first, second] = harness.vedic.chat.mock.calls.map((c) => c[0]);
      expect(first.sessionId).toBe('engine-stale');
      expect(second.sessionId).toBeUndefined();
      expect(second).toMatchObject({
        customerId: 'customer-1',
        chartId: 'chart-1',
        currentTimezone: 'UTC',
        currentLatitude: 10,
        currentLongitude: 106,
      });
      expect(second.message).toContain('Mars enters Leo');
      expect(second.message).toContain(QUOTE);
      for (const request of [first, second]) {
        expect(request.message).not.toContain(
          'Earlier completed conversation turns:',
        );
        expect(request.message).not.toContain('Old Q');
        expect(request.message).not.toContain('Old A');
        expect(request.message.endsWith('\n\nPlease help')).toBe(true);
      }
      expect(harness.conversation.engineSessionId).toBe('engine-2');
      expect(harness.assistant.content).toBe('Recovered');
      expect(harness.assistant.status).toBe(MessageStatus.COMPLETED);
      expect(harness.assistant.attemptCount).toBe(1);
      expect(harness.assistant.leaseUntil).toBeNull();
      expect(harness.userMessage.quotaState).toBe(MessageQuotaState.CONSUMED);
      expect(harness.quota.refund).not.toHaveBeenCalled();
    });

    it('uses natal coordinates when recovering a stale session with null current location', async () => {
      const harness = staleHarness([NOT_FOUND], FRESH);
      harness.conversation.currentLatitude = null;
      harness.conversation.currentLongitude = null;

      await harness.service.generate(harness.assistant.id);

      expect(harness.vedic.chat).toHaveBeenCalledTimes(2);
      expect(harness.vedic.chat.mock.calls[1][0]).toMatchObject({
        customerId: harness.birth.customerId,
        chartId: harness.birth.chartId,
        currentLatitude: harness.birth.latitude,
        currentLongitude: harness.birth.longitude,
      });
      expect(harness.assistant.status).toBe(MessageStatus.COMPLETED);
      expect(harness.quota.refund).not.toHaveBeenCalled();
    });

    it('retries only once and refunds exactly once when the session error repeats', async () => {
      const harness = staleHarness([NOT_FOUND], [NOT_FOUND], FRESH);

      await harness.service.generate(harness.assistant.id);

      expect(harness.vedic.chat).toHaveBeenCalledTimes(2);
      expect(harness.assistant.status).toBe(MessageStatus.FAILED);
      expect(harness.quota.refund).toHaveBeenCalledTimes(1);
      expect(harness.userMessage.quotaState).toBe(MessageQuotaState.REFUNDED);
    });

    it('does not recover after reply text was streamed', async () => {
      const harness = staleHarness([
        { kind: 'text_delta', event: { content: 'Partial' } },
        NOT_FOUND,
      ]);

      await harness.service.generate(harness.assistant.id);

      expect(harness.vedic.chat).toHaveBeenCalledTimes(1);
      expect(harness.assistant.status).toBe(MessageStatus.FAILED);
      expect(harness.assistant.content).toBe('Partial');
      expect(harness.quota.refund).toHaveBeenCalledTimes(1);
    });

    it('does not recover when content was already persisted before the claim', async () => {
      const harness = staleHarness([NOT_FOUND], FRESH);
      harness.assistant.content = 'old partial';

      await harness.service.generate(harness.assistant.id);

      expect(harness.vedic.chat).toHaveBeenCalledTimes(1);
      expect(harness.assistant.status).toBe(MessageStatus.FAILED);
    });

    it('does not recover from a generic error, a message-only match, or a first-turn error', async () => {
      const generic = staleHarness([
        {
          kind: 'error',
          event: { code: 'UNAVAILABLE', message: 'session not found' },
        },
      ]);
      await generic.service.generate(generic.assistant.id);
      expect(generic.vedic.chat).toHaveBeenCalledTimes(1);
      expect(generic.assistant.status).toBe(MessageStatus.FAILED);

      const firstTurn = staleHarness([NOT_FOUND], FRESH);
      firstTurn.conversation.engineSessionId = null;
      await firstTurn.service.generate(firstTurn.assistant.id);
      expect(firstTurn.vedic.chat).toHaveBeenCalledTimes(1);
      expect(firstTurn.assistant.status).toBe(MessageStatus.FAILED);
      expect(firstTurn.quota.refund).toHaveBeenCalledTimes(1);
    });

    it('stops without clearing the session or retrying when the attempt fence is lost', async () => {
      const harness = staleHarness([NOT_FOUND], FRESH);
      harness.vedic.chat.mockImplementationOnce(async function* () {
        harness.assistant.attemptCount = 2;
        yield NOT_FOUND;
      });

      await harness.service.generate(harness.assistant.id);

      expect(harness.vedic.chat).toHaveBeenCalledTimes(1);
      expect(harness.conversation.engineSessionId).toBe('engine-stale');
      expect(harness.assistant.status).toBe(MessageStatus.GENERATING);
      expect(harness.userMessage.quotaState).toBe(MessageQuotaState.RESERVED);
      expect(harness.quota.refund).not.toHaveBeenCalled();
    });

    it('does not retry, refund, or clobber a newer session id stored during the stream', async () => {
      const harness = staleHarness([
        { kind: 'session_started', event: { sessionId: 'engine-newer' } },
        NOT_FOUND,
      ]);

      await harness.service.generate(harness.assistant.id);

      expect(harness.vedic.chat).toHaveBeenCalledTimes(1);
      expect(harness.conversation.engineSessionId).toBe('engine-newer');
      expect(harness.assistant.status).toBe(MessageStatus.GENERATING);
      expect(harness.userMessage.quotaState).toBe(MessageQuotaState.RESERVED);
      expect(harness.quota.refund).not.toHaveBeenCalled();
    });

    function throwingStream(error) {
      return {
        [Symbol.asyncIterator]: () => ({
          next: async () => {
            throw error;
          },
        }),
      };
    }

    it('recovers once when the SDK transport throws JyotishSessionNotFoundError', async () => {
      const harness = staleHarness();
      harness.vedic.chat
        .mockReset()
        .mockImplementationOnce(() =>
          throwingStream(new JyotishSessionNotFoundError(5, 'gone')),
        )
        .mockImplementationOnce(() => chatEvents(FRESH));

      await harness.service.generate(harness.assistant.id);

      expect(harness.vedic.chat).toHaveBeenCalledTimes(2);
      expect(harness.vedic.chat.mock.calls[1][0].sessionId).toBeUndefined();
      expect(harness.vedic.chat.mock.calls[1][0].customerId).toBe('customer-1');
      expect(harness.conversation.engineSessionId).toBe('engine-2');
      expect(harness.assistant.status).toBe(MessageStatus.COMPLETED);
      expect(harness.quota.refund).not.toHaveBeenCalled();
    });

    it('does not recover from other SDK errors, even with numeric code 5', async () => {
      for (const error of [
        new JyotishError(5, 'session not found'),
        new JyotishInternalError(5, 'session not found'),
        Object.assign(new Error('session not found'), { code: 5 }),
      ]) {
        const harness = staleHarness();
        harness.vedic.chat
          .mockReset()
          .mockImplementation(() => throwingStream(error));

        await harness.service.generate(harness.assistant.id);

        expect(harness.vedic.chat).toHaveBeenCalledTimes(1);
        expect(harness.assistant.status).toBe(MessageStatus.FAILED);
        expect(harness.quota.refund).toHaveBeenCalledTimes(1);
      }
    });

    it('does not recover from a transport session-not-found after text was streamed', async () => {
      const harness = staleHarness();
      harness.vedic.chat.mockReset().mockImplementation(() =>
        (async function* () {
          yield { kind: 'text_delta', event: { content: 'Partial' } };
          throw new JyotishSessionNotFoundError(5, 'gone');
        })(),
      );

      await harness.service.generate(harness.assistant.id);

      expect(harness.vedic.chat).toHaveBeenCalledTimes(1);
      expect(harness.assistant.status).toBe(MessageStatus.FAILED);
      expect(harness.quota.refund).toHaveBeenCalledTimes(1);
    });

    it('starts a new session without replaying completed local history', async () => {
      const harness = staleHarness(FRESH);
      harness.conversation.engineSessionId = null;

      await harness.service.generate(harness.assistant.id);

      const request = harness.vedic.chat.mock.calls[0][0];
      expect(request.sessionId).toBeUndefined();
      expect(request.customerId).toBe('customer-1');
      expect(request.message).not.toContain(
        'Earlier completed conversation turns:',
      );
      expect(request.message).not.toContain('Old Q');
      expect(request.message).not.toContain('Old A');
      expect(request.message.endsWith('\n\nPlease help')).toBe(true);
      expect(harness.vedic.chat).toHaveBeenCalledTimes(1);
      expect(harness.assistant.status).toBe(MessageStatus.COMPLETED);
    });
  });
});
