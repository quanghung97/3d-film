// @ts-nocheck
import { jest } from '@jest/globals';

import { ConversationGenerationService } from '@/modules/conversation/services/conversation-generation.service';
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
        return { customerId: 'customer-1', chartId: 'chart-1' };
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
  return {
    assistant,
    conversation,
    userMessage,
    createdEvents,
    em,
    vedic,
    quota,
  };
}

describe('ConversationGenerationService', () => {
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
      StreamEventKind.TEXT_DELTA,
      StreamEventKind.DONE,
    ]);
    expect(
      harness.createdEvents
        .filter((event) => event.kind === StreamEventKind.TEXT_DELTA)
        .map((event) => event.content),
    ).toEqual(['Hello', ' world']);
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
});
