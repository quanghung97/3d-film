// @ts-nocheck
import { jest } from '@jest/globals';

import { AskGenerationService } from '@/modules/ask/services/ask-generation.service';
import { AskConversation } from '@/modules/ask/entities/ask-conversation.entity';
import { AskMessage } from '@/modules/ask/entities/ask-message.entity';
import { AskStreamEvent } from '@/modules/ask/entities/ask-stream-event.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { JournalEntry } from '@/modules/journal/entities/journal-entry.entity';
import { LifeEvent } from '@/modules/rectification/entities/life-event.entity';
import { User } from '@/modules/users/entities/user.entity';
import {
  AskMessageRole,
  AskMessageStatus,
  AskQuotaState,
  AskStreamEventKind,
} from '@/modules/ask/enums';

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
    role: AskMessageRole.USER,
    content: 'Please help',
    status: AskMessageStatus.COMPLETED,
    quotaState: AskQuotaState.RESERVED,
    quotaKey: 'quota:user-1:ask-daily:20260915',
    createdAt: new Date('2026-09-15T00:00:00.000Z'),
    latestEventSequence: 0,
  };
  const assistant = {
    id: 'assistant-message',
    conversationId: conversation.id,
    role: AskMessageRole.ASSISTANT,
    replyToMessageId: userMessage.id,
    content: '',
    status: AskMessageStatus.QUEUED,
    quotaState: undefined,
    attemptCount: 0,
    latestEventSequence: 0,
  };
  const createdEvents = [];
  const em = {
    fork: jest.fn(),
    transactional: jest.fn(async (work) => work(em)),
    findOne: jest.fn(async (entity, where) => {
      if (entity === AskMessage) {
        if (where.id === assistant.id) return assistant;
        if (where.id === userMessage.id) return userMessage;
      }
      if (entity === AskConversation && where.id === conversation.id) {
        return conversation;
      }
      if (entity === User && where.id === user.id) return user;
      if (entity === BirthData && where.ownerUserId === user.id) {
        return { customerId: 'customer-1' };
      }
      return null;
    }),
    find: jest.fn(async (entity) => {
      if (entity === JournalEntry || entity === LifeEvent) return [];
      if (entity === AskMessage) return [];
      return [];
    }),
    create: jest.fn((entity, data) => {
      if (entity === AskStreamEvent) createdEvents.push(data);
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

describe('AskGenerationService', () => {
  it('persists engine session, text deltas, and a terminal done event while consuming quota', async () => {
    const harness = makeHarness([
      { kind: 'session_started', event: { sessionId: 'engine-1' } },
      { kind: 'reasoning_delta', event: { content: 'private reasoning' } },
      { kind: 'text_delta', event: { content: 'Hello' } },
      { kind: 'text_delta', event: { content: ' world' } },
      { kind: 'done', event: { sessionId: 'engine-1', tokenUsage: {} } },
    ]);
    const service = new AskGenerationService(
      harness.em as never,
      harness.vedic as never,
      harness.quota as never,
      undefined,
    );

    await service.generate(harness.assistant.id);

    expect(harness.vedic.chat).toHaveBeenCalledWith(
      expect.objectContaining({
        customerId: 'customer-1',
        mode: 'western',
        personaId: 'digital-soulmate',
      }),
    );
    expect(harness.conversation.engineSessionId).toBe('engine-1');
    expect(harness.assistant.content).toBe('Hello world');
    expect(harness.assistant.status).toBe(AskMessageStatus.COMPLETED);
    expect(harness.userMessage.quotaState).toBe(AskQuotaState.CONSUMED);
    expect(harness.conversation.lastMessageAt).toBeInstanceOf(Date);
    expect(harness.createdEvents.map((event) => event.kind)).toEqual([
      AskStreamEventKind.STATUS,
      AskStreamEventKind.TEXT_DELTA,
      AskStreamEventKind.TEXT_DELTA,
      AskStreamEventKind.DONE,
    ]);
    expect(JSON.stringify(harness.createdEvents)).not.toContain(
      'private reasoning',
    );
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
    const service = new AskGenerationService(
      harness.em as never,
      harness.vedic as never,
      harness.quota as never,
      undefined,
    );

    await service.generate(harness.assistant.id);

    expect(harness.assistant.content).toBe('Partial');
    expect(harness.assistant.status).toBe(AskMessageStatus.FAILED);
    expect(harness.assistant.failureCode).toBe('AI-001');
    expect(harness.conversation.engineSessionId).toBeNull();
    expect(harness.userMessage.quotaState).toBe(AskQuotaState.REFUNDED);
    expect(harness.quota.refund).toHaveBeenCalledWith(
      harness.userMessage.quotaKey,
      harness.em,
    );
    expect(harness.createdEvents.at(-1)).toMatchObject({
      kind: AskStreamEventKind.ERROR,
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
      harness.assistant.status = AskMessageStatus.GENERATING;
      yield { kind: 'text_delta', event: { content: 'stale text' } };
      yield { kind: 'done', event: { sessionId: 'engine-1', tokenUsage: {} } };
    });
    const service = new AskGenerationService(
      harness.em as never,
      harness.vedic as never,
      harness.quota as never,
      undefined,
    );

    await service.generate(harness.assistant.id);

    expect(harness.assistant.content).toBe('');
    expect(harness.assistant.status).toBe(AskMessageStatus.GENERATING);
    expect(harness.userMessage.quotaState).toBe(AskQuotaState.RESERVED);
    expect(harness.createdEvents.map((event) => event.kind)).toEqual([
      AskStreamEventKind.STATUS,
    ]);
  });

  it('requeues an expired empty generation while its retry budget remains', async () => {
    const harness = makeHarness([]);
    harness.assistant.status = AskMessageStatus.GENERATING;
    harness.assistant.attemptCount = 1;
    harness.assistant.leaseUntil = new Date(0);
    const service = new AskGenerationService(
      harness.em as never,
      harness.vedic as never,
      harness.quota as never,
      undefined,
    );

    await expect(service.reconcileExpired(harness.assistant.id)).resolves.toBe(
      'requeued',
    );

    expect(harness.assistant.status).toBe(AskMessageStatus.QUEUED);
    expect(harness.assistant.nextDispatchAt).toBeInstanceOf(Date);
    expect(harness.quota.refund).not.toHaveBeenCalled();
  });

  it('fails and refunds an expired generation that already has partial output', async () => {
    const harness = makeHarness([]);
    harness.assistant.status = AskMessageStatus.GENERATING;
    harness.assistant.attemptCount = 1;
    harness.assistant.leaseUntil = new Date(0);
    harness.assistant.content = 'partial answer';
    const service = new AskGenerationService(
      harness.em as never,
      harness.vedic as never,
      harness.quota as never,
      undefined,
    );

    await expect(service.reconcileExpired(harness.assistant.id)).resolves.toBe(
      'failed',
    );

    expect(harness.assistant.status).toBe(AskMessageStatus.FAILED);
    expect(harness.userMessage.quotaState).toBe(AskQuotaState.REFUNDED);
    expect(harness.quota.refund).toHaveBeenCalledTimes(1);
  });
});
