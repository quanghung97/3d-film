// @ts-nocheck
import { jest } from '@jest/globals';

import { AppException } from '@common/exceptions';
import { AskReplyJob } from '@/worker/jobs/handlers/ask-reply.job';
import { NotificationType } from '@common/enums/notification-type.enum';
import { AskTurn } from '@/modules/ask/entities/ask-turn.entity';
import { AskSession } from '@/modules/ask/entities/ask-session.entity';
import { AskTurnStatus } from '@/modules/ask/enums';
import { User } from '@/modules/users/entities/user.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { JournalEntry } from '@/modules/journal/entities/journal-entry.entity';

function chatStream(events: object[]) {
  return {
    async *[Symbol.asyncIterator]() {
      for (const e of events) yield e;
    },
  };
}

const SESSION = { id: 's1', userId: 'u1' } as AskSession;

function makeEm(
  turn: any,
  user: any,
  birth: any,
  findImpl?: jest.Mock,
  opts: { session?: any; refreshImpl?: jest.Mock } = {},
) {
  const session = opts.session === undefined ? SESSION : opts.session;
  return {
    findOne: jest.fn().mockImplementation((entity: any) => {
      if (entity === AskTurn) return Promise.resolve(turn);
      if (entity === AskSession) return Promise.resolve(session);
      if (entity === User) return Promise.resolve(user);
      if (entity === BirthData) return Promise.resolve(birth);
      return Promise.resolve(null);
    }),
    find: findImpl ?? jest.fn().mockResolvedValue([]),
    create: jest.fn((_e: any, d: any) => ({ ...d })),
    persist: jest.fn(),
    flush: jest.fn().mockResolvedValue(undefined),
    remove: jest.fn(),
    // MEDIUM-24: em.refresh() re-hydrates the SAME instance from the DB.
    // Default mock just echoes the (unmutated-so-far) turn back, matching
    // the real behavior for the single-invocation case.
    refresh:
      opts.refreshImpl ??
      jest.fn().mockImplementation((e: any) => Promise.resolve(e)),
  };
}

describe('AskReplyJob', () => {
  let quota: any;
  let notifications: any;
  let outbox: any;
  let logger: any;

  beforeEach(() => {
    jest.clearAllMocks();
    quota = {
      checkAndReserve: jest.fn().mockResolvedValue(undefined),
      rollback: jest.fn().mockResolvedValue(undefined),
    };
    notifications = { sendToUser: jest.fn().mockResolvedValue(undefined) };
    outbox = { enqueue: jest.fn() };
    logger = { warn: jest.fn(), error: jest.fn() };
  });

  function build(em: any, vedic: any) {
    return new AskReplyJob(em, vedic, quota, notifications, outbox, logger);
  }

  it('ask-reply-job-success: streams chat, persists the answer, notifies, no rollback', async () => {
    const turn: any = {
      id: 't1',
      sessionId: 's1',
      status: AskTurnStatus.PENDING,
      question: 'q',
    };
    const user: any = {
      id: 'u1',
      language: 'en',
      timezone: 'UTC',
      journalAiOptin: false,
    };
    const birth: any = { ownerUserId: 'u1', customerId: 'cust-1' };
    const em = makeEm(turn, user, birth);
    const vedic = {
      chat: jest.fn().mockReturnValue(
        chatStream([
          { kind: 'text_delta', event: { content: 'Hello' } },
          { kind: 'text_delta', event: { content: ' world' } },
        ]),
      ),
    };

    await build(em, vedic).handle({ turnId: 't1' });

    expect(vedic.chat).toHaveBeenCalledWith(
      expect.objectContaining({
        customerId: 'cust-1',
        message: 'q',
        language: 'en',
        currentTimezone: 'UTC',
      }),
    );
    expect(turn.answer).toBe('Hello world');
    expect(turn.status).toBe(AskTurnStatus.ANSWERED);
    expect(turn.answeredAt).toBeDefined();
    expect(quota.rollback).not.toHaveBeenCalled();
    // HIGH-13: no answer preview in the push payload — a lock-screen leak of
    // private content. The call carries only the generic title/body keys.
    expect(notifications.sendToUser).toHaveBeenCalledWith(
      expect.objectContaining({
        userId: 'u1',
        type: NotificationType.ASK_ANSWERED,
        titleKey: 'notifications.ask-answered.title',
        bodyKey: 'notifications.ask-answered.body',
      }),
    );
    expect(notifications.sendToUser).toHaveBeenCalledWith(
      expect.not.objectContaining({ args: expect.anything() }),
    );
  });

  it('ask-reply-forwards-persona: sends the turn personaId to the engine chat call', async () => {
    const turn: any = {
      id: 't1',
      sessionId: 's1',
      status: AskTurnStatus.PENDING,
      question: 'q',
      personaId: 'classical-jyotishi',
    };
    const user: any = {
      id: 'u1',
      language: 'en',
      timezone: 'UTC',
      journalAiOptin: false,
    };
    const birth: any = { ownerUserId: 'u1', customerId: 'cust-1' };
    const em = makeEm(turn, user, birth);
    const vedic = {
      chat: jest
        .fn()
        .mockReturnValue(
          chatStream([{ kind: 'text_delta', event: { content: 'hi' } }]),
        ),
    };

    await build(em, vedic).handle({ turnId: 't1' });

    expect(vedic.chat).toHaveBeenCalledWith(
      expect.objectContaining({ personaId: 'classical-jyotishi' }),
    );
  });

  it('ask-reply-default-persona: falls back to digital-soulmate when the turn has no personaId', async () => {
    const turn: any = {
      id: 't1',
      sessionId: 's1',
      status: AskTurnStatus.PENDING,
      question: 'q',
    };
    const user: any = {
      id: 'u1',
      language: 'en',
      timezone: 'UTC',
      journalAiOptin: false,
    };
    const birth: any = { ownerUserId: 'u1', customerId: 'cust-1' };
    const em = makeEm(turn, user, birth);
    const vedic = {
      chat: jest
        .fn()
        .mockReturnValue(
          chatStream([{ kind: 'text_delta', event: { content: 'hi' } }]),
        ),
    };

    await build(em, vedic).handle({ turnId: 't1' });

    expect(vedic.chat).toHaveBeenCalledWith(
      expect.objectContaining({ personaId: 'digital-soulmate' }),
    );
  });

  it('ask-reply-forwards-language: sends the turn language to the engine chat call', async () => {
    const turn: any = {
      id: 't1',
      sessionId: 's1',
      status: AskTurnStatus.PENDING,
      question: 'q',
      language: 'es',
    };
    const user: any = {
      id: 'u1',
      language: 'en',
      timezone: 'UTC',
      journalAiOptin: false,
    };
    const birth: any = { ownerUserId: 'u1', customerId: 'cust-1' };
    const em = makeEm(turn, user, birth);
    const vedic = {
      chat: jest
        .fn()
        .mockReturnValue(
          chatStream([{ kind: 'text_delta', event: { content: 'hi' } }]),
        ),
    };

    await build(em, vedic).handle({ turnId: 't1' });

    expect(vedic.chat).toHaveBeenCalledWith(
      expect.objectContaining({ language: 'es' }),
    );
  });

  it('ask-reply-default-language: falls back to user.language when the turn has no language', async () => {
    const turn: any = {
      id: 't1',
      sessionId: 's1',
      status: AskTurnStatus.PENDING,
      question: 'q',
    };
    const user: any = {
      id: 'u1',
      language: 'en',
      timezone: 'UTC',
      journalAiOptin: false,
    };
    const birth: any = { ownerUserId: 'u1', customerId: 'cust-1' };
    const em = makeEm(turn, user, birth);
    const vedic = {
      chat: jest
        .fn()
        .mockReturnValue(
          chatStream([{ kind: 'text_delta', event: { content: 'hi' } }]),
        ),
    };

    await build(em, vedic).handle({ turnId: 't1' });

    expect(vedic.chat).toHaveBeenCalledWith(
      expect.objectContaining({ language: 'en' }),
    );
  });

  it('ask-reply-job-failure-refunds: chat error event rolls back quota, marks refunded, records outbox, returns (no throw)', async () => {
    const reservedAt = new Date('2024-01-01T00:00:00.000Z');
    const turn: any = {
      id: 't1',
      sessionId: 's1',
      status: AskTurnStatus.PENDING,
      question: 'q',
      createdAt: reservedAt,
    };
    const user: any = {
      id: 'u1',
      language: 'en',
      timezone: 'UTC',
      journalAiOptin: false,
    };
    const birth: any = { ownerUserId: 'u1', customerId: 'cust-1' };
    const em = makeEm(turn, user, birth);
    const vedic = {
      chat: jest
        .fn()
        .mockReturnValue(
          chatStream([
            { kind: 'error', event: { code: 'X', message: 'boom' } },
          ]),
        ),
    };

    // The handler COMMITS the refund (no throw) so the worker's surrounding
    // em.transactional does NOT roll it back — that is the bug we fixed. A
    // throw would have leaked the ask-daily quota.
    await expect(
      build(em, vedic).handle({ turnId: 't1' }),
    ).resolves.toBeUndefined();

    // MEDIUM-22: refunds the SAME period bucket reserved at send time
    // (turn.createdAt), not a freshly computed "now" from inside the job.
    expect(quota.rollback).toHaveBeenCalledWith(
      { userId: 'u1' },
      'ask-daily',
      reservedAt,
      'UTC',
    );
    expect(turn.status).toBe(AskTurnStatus.REFUNDED);
    // The failure is recorded via the outbox (relay → AskReplyFailedJob later
    // notifies the user); the handler itself does NOT push the notification.
    expect(outbox.enqueue).toHaveBeenCalled();
    const [, typeArg, payloadArg] = outbox.enqueue.mock.calls[0];
    expect(typeArg).toBe('ask-reply-failed');
    expect(payloadArg).toEqual({ turnId: 't1', userId: 'u1' });
    expect(notifications.sendToUser).not.toHaveBeenCalled();
  });

  it('ask-reply-job-failure-no-birthdata: missing customer refunds, records outbox, returns (no throw)', async () => {
    const turn: any = {
      id: 't1',
      sessionId: 's1',
      status: AskTurnStatus.PENDING,
      question: 'q',
      createdAt: new Date('2024-01-01T00:00:00.000Z'),
    };
    const user: any = {
      id: 'u1',
      language: 'en',
      timezone: 'UTC',
      journalAiOptin: false,
    };
    const em = makeEm(turn, user, undefined); // no BirthData
    const vedic = { chat: jest.fn().mockReturnValue(chatStream([])) };

    await expect(
      build(em, vedic).handle({ turnId: 't1' }),
    ).resolves.toBeUndefined();
    expect(quota.rollback).toHaveBeenCalled();
    expect(turn.status).toBe(AskTurnStatus.REFUNDED);
    expect(outbox.enqueue).toHaveBeenCalledWith(
      expect.anything(),
      'ask-reply-failed',
      { turnId: 't1', userId: 'u1' },
    );
    expect(vedic.chat).not.toHaveBeenCalled();
  });

  it('idempotent: a non-pending turn is skipped (no chat, no notify, no rollback)', async () => {
    const turn: any = {
      id: 't1',
      sessionId: 's1',
      status: AskTurnStatus.ANSWERED,
    };
    const em = makeEm(turn, null, undefined);
    const vedic = { chat: jest.fn().mockReturnValue(chatStream([])) };

    await build(em, vedic).handle({ turnId: 't1' });

    expect(vedic.chat).not.toHaveBeenCalled();
    expect(notifications.sendToUser).not.toHaveBeenCalled();
    expect(quota.rollback).not.toHaveBeenCalled();
  });

  it('missing turn returns without error (no chat)', async () => {
    const em = makeEm(null, null, undefined);
    const vedic = { chat: jest.fn().mockReturnValue(chatStream([])) };

    await expect(
      build(em, vedic).handle({ turnId: 'ghost' }),
    ).resolves.toBeUndefined();
    expect(vedic.chat).not.toHaveBeenCalled();
    expect(logger.warn).toHaveBeenCalled();
  });

  it('builds a 30-day memory window when journalAiOptin is true', async () => {
    const turn: any = {
      id: 't1',
      sessionId: 's1',
      status: AskTurnStatus.PENDING,
      question: 'q',
    };
    const user: any = {
      id: 'u1',
      language: 'en',
      timezone: 'UTC',
      journalAiOptin: true,
    };
    const birth: any = { ownerUserId: 'u1', customerId: 'cust-1' };
    const em = makeEm(
      turn,
      user,
      birth,
      jest.fn().mockImplementation((entity: any) => {
        if (entity === AskSession) return Promise.resolve([SESSION]);
        if (entity === JournalEntry)
          return Promise.resolve([
            { id: 'j1', body: 'I felt lost this month' },
          ]);
        return Promise.resolve([]);
      }),
    );
    const vedic = {
      chat: jest
        .fn()
        .mockReturnValue(
          chatStream([{ kind: 'text_delta', event: { content: 'ok' } }]),
        ),
    };

    await build(em, vedic).handle({ turnId: 't1' });

    expect(vedic.chat).toHaveBeenCalledWith(
      expect.objectContaining({
        message: expect.stringContaining('Context from the last 30 days'),
      }),
    );
  });

  it('PLAUSIBLE-21: a quota rollback failure is logged, not thrown — refund still completes', async () => {
    const turn: any = {
      id: 't1',
      sessionId: 's1',
      status: AskTurnStatus.PENDING,
      question: 'q',
      createdAt: new Date('2024-01-01T00:00:00.000Z'),
    };
    const user: any = {
      id: 'u1',
      language: 'en',
      timezone: 'UTC',
      journalAiOptin: false,
    };
    const birth: any = { ownerUserId: 'u1', customerId: 'cust-1' };
    const em = makeEm(turn, user, birth);
    const vedic = {
      chat: jest
        .fn()
        .mockReturnValue(
          chatStream([
            { kind: 'error', event: { code: 'X', message: 'boom' } },
          ]),
        ),
    };
    quota.rollback.mockRejectedValue(new Error('quota service down'));

    // Must not throw/crash the handler despite the rollback failure.
    await expect(
      build(em, vedic).handle({ turnId: 't1' }),
    ).resolves.toBeUndefined();

    expect(quota.rollback).toHaveBeenCalled();
    expect(logger.error).toHaveBeenCalled();
    // The rest of the failure-handling flow (marking refunded, recording the
    // outbox row) still completes despite the rollback failure.
    expect(turn.status).toBe(AskTurnStatus.REFUNDED);
    expect(outbox.enqueue).toHaveBeenCalled();
  });

  it('MEDIUM-24: skips writing the answer if a concurrent invocation already resolved the turn', async () => {
    const turn: any = {
      id: 't1',
      sessionId: 's1',
      status: AskTurnStatus.PENDING,
      question: 'q',
      createdAt: new Date('2024-01-01T00:00:00.000Z'),
    };
    const user: any = {
      id: 'u1',
      language: 'en',
      timezone: 'UTC',
      journalAiOptin: false,
    };
    const birth: any = { ownerUserId: 'u1', customerId: 'cust-1' };
    // Simulate: by the time the (slow, soft-timed-out) original call finishes
    // streaming, a second concurrent invocation already answered this turn.
    const refreshImpl = jest
      .fn()
      .mockResolvedValue({ ...turn, status: AskTurnStatus.ANSWERED });
    const em = makeEm(turn, user, birth, undefined, { refreshImpl });
    const vedic = {
      chat: jest
        .fn()
        .mockReturnValue(
          chatStream([{ kind: 'text_delta', event: { content: 'late' } }]),
        ),
    };

    await build(em, vedic).handle({ turnId: 't1' });

    expect(em.flush).not.toHaveBeenCalled();
    expect(notifications.sendToUser).not.toHaveBeenCalled();
    // The in-memory turn object itself is untouched — the guard fired before
    // any mutation.
    expect(turn.answer).toBeUndefined();
    expect(turn.status).toBe(AskTurnStatus.PENDING);
  });

  it('MEDIUM-24: refund() skips the rollback if a concurrent invocation already resolved the turn', async () => {
    const turn: any = {
      id: 't1',
      sessionId: 's1',
      status: AskTurnStatus.PENDING,
      question: 'q',
      createdAt: new Date('2024-01-01T00:00:00.000Z'),
    };
    const user: any = {
      id: 'u1',
      language: 'en',
      timezone: 'UTC',
      journalAiOptin: false,
    };
    const birth: any = { ownerUserId: 'u1', customerId: 'cust-1' };
    const refreshImpl = jest
      .fn()
      .mockResolvedValue({ ...turn, status: AskTurnStatus.ANSWERED });
    const em = makeEm(turn, user, birth, undefined, { refreshImpl });
    const vedic = {
      chat: jest
        .fn()
        .mockReturnValue(
          chatStream([
            { kind: 'error', event: { code: 'X', message: 'boom' } },
          ]),
        ),
    };

    await build(em, vedic).handle({ turnId: 't1' });

    expect(quota.rollback).not.toHaveBeenCalled();
    expect(em.flush).not.toHaveBeenCalled();
    expect(turn.status).toBe(AskTurnStatus.PENDING);
  });

  it('LOW-27: an orphaned turn (no owning session) is marked FAILED, not REFUNDED — no rollback', async () => {
    const turn: any = {
      id: 't1',
      sessionId: 'missing-session',
      status: AskTurnStatus.PENDING,
      question: 'q',
      createdAt: new Date('2024-01-01T00:00:00.000Z'),
    };
    const em = makeEm(turn, null, undefined, undefined, { session: null });
    const vedic = { chat: jest.fn().mockReturnValue(chatStream([])) };

    await build(em, vedic).handle({ turnId: 't1' });

    expect(turn.status).toBe(AskTurnStatus.FAILED);
    expect(quota.rollback).not.toHaveBeenCalled();
    expect(em.flush).toHaveBeenCalled();
    expect(vedic.chat).not.toHaveBeenCalled();
  });
});
