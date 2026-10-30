// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';
import { JyotishModelError } from 'public-vedic-sdk';

import { RectificationService } from '@/modules/rectification/services/rectification.service';
import { VedicGrpcClient } from '@/modules/vedic/services/vedic-grpc-client.service';
import { LifeMapService } from '@/modules/life-map/services/life-map.service';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';
import { QuotaService } from '@common/quota';
import { ENTITLEMENT_READER } from '@common/security/entitlement-reader';
import { AppException } from '@common/exceptions';
import { User } from '@/modules/users/entities/user.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { RectificationSession } from '@/modules/rectification/entities/rectification-session.entity';
import { RectificationEvent } from '@/modules/rectification/entities/rectification-event.entity';
import { RectificationStatus } from '@/modules/rectification/enums';

function makeUser(overrides = {}) {
  return {
    id: 'u1',
    timezone: 'Asia/Ho_Chi_Minh',
    gender: 'female',
    accessMode: 'journal',
    conversationMode: 'western',
    ...overrides,
  };
}

function makeBirthData(overrides = {}) {
  return {
    ownerUserId: 'u1',
    birthDate: '1990-01-01',
    birthCity: 'Hanoi',
    timezone: 'Asia/Ho_Chi_Minh',
    latitude: 21.0285,
    longitude: 105.8542,
    customerId: 'cust-1',
    ...overrides,
  };
}

async function drain(stream) {
  const events = [];
  for await (const e of stream) events.push(e);
  return events;
}

describe('RectificationService', () => {
  let service: RectificationService;
  let findOne: jest.Mock;
  let find: jest.Mock;
  let count: jest.Mock;
  let create: jest.Mock;
  let persist: jest.Mock;
  let flush: jest.Mock;
  let rectifyBirthTime: jest.Mock;
  let updateBirthTime: jest.Mock;
  let invalidateInterpretations: jest.Mock;
  let reserve: jest.Mock;
  let refund: jest.Mock;
  let checkAndReserve: jest.Mock;
  let rollback: jest.Mock;
  let remaining: jest.Mock;
  let resetsAt: jest.Mock;
  let getTier: jest.Mock;
  let transactional: jest.Mock;

  beforeEach(async () => {
    findOne = jest.fn();
    find = jest.fn();
    count = jest.fn();
    create = jest.fn((entity, data) => {
      const row = { id: 'created-session', ...data };
      if (entity === RectificationSession) {
        const previous = findOne.getMockImplementation();
        findOne.mockImplementation((type, where) =>
          type === RectificationSession && where.id === row.id
            ? Promise.resolve(row)
            : previous?.(type, where),
        );
      }
      return row;
    });
    persist = jest.fn();
    flush = jest.fn().mockResolvedValue(undefined);
    rectifyBirthTime = jest.fn();
    updateBirthTime = jest.fn();
    invalidateInterpretations = jest.fn().mockResolvedValue(undefined);
    reserve = jest
      .fn()
      .mockResolvedValue('quota:lineage-original:rectification-monthly:202606');
    refund = jest.fn().mockResolvedValue(undefined);
    checkAndReserve = jest.fn().mockResolvedValue(undefined);
    rollback = jest.fn().mockResolvedValue(undefined);
    // Only getRecommended reads these two; a pro-with-headroom default keeps
    // every other test in the suite untouched by their presence.
    remaining = jest.fn().mockResolvedValue({ remaining: 1, limit: 1 });
    resetsAt = jest.fn(() => new Date('2026-10-01T00:00:00.000Z'));
    getTier = jest.fn().mockResolvedValue('pro');
    // HIGH-07: startTurn()'s first-session check + insert now run inside
    // em.transactional with a pg_advisory_xact_lock. The tx object reuses the
    // SAME count/create/persist/flush mocks the rest of the suite already
    // asserts on, so existing `count.mockResolvedValue(...)` /
    // `expect(persist).toHaveBeenCalled()` style assertions keep working
    // unchanged whether the call went through `em` or `tx`.
    transactional = jest.fn((cb: (tx: unknown) => unknown) =>
      cb({
        findOne,
        count,
        create,
        persist,
        flush,
        getConnection: () => ({
          execute: jest.fn().mockResolvedValue(undefined),
        }),
        getTransactionContext: jest.fn(),
      }),
    );

    const moduleRef = await Test.createTestingModule({
      providers: [
        RectificationService,
        {
          provide: EntityManager,
          useValue: {
            findOne,
            find,
            count,
            create,
            persist,
            flush,
            transactional,
          },
        },
        { provide: VedicGrpcClient, useValue: { rectifyBirthTime } },
        {
          provide: CustomerChartResolverService,
          useValue: { updateBirthTime },
        },
        {
          provide: QuotaService,
          useValue: {
            reserve,
            refund,
            checkAndReserve,
            rollback,
            remaining,
            resetsAt,
          },
        },
        {
          provide: LifeMapService,
          useValue: {
            generateAhaMoment: jest.fn(() => Promise.resolve(null)),
            invalidateInterpretations,
          },
        },
        { provide: ENTITLEMENT_READER, useValue: { getTier } },
      ],
    }).compile();

    service = moduleRef.get(RectificationService);
  });

  function mockFindOne({
    userResult = makeUser(),
    birthDataResult = makeBirthData(),
    sessionResult = null,
  } = {}) {
    findOne.mockImplementation(async (entity) => {
      if (entity === User) return userResult;
      if (entity === BirthData) return birthDataResult;
      if (entity === RectificationSession) return sessionResult;
      return null;
    });
    return { userResult, birthDataResult, sessionResult };
  }

  describe('startOrContinueTurn — startTurn (no sessionId)', () => {
    it('does not reserve quota for the first session (first-session-free)', async () => {
      mockFindOne();
      count.mockResolvedValue(0);
      rectifyBirthTime.mockReturnValue((async function* () {})());

      const result = await service.startOrContinueTurn('u1', {
        knownTime: '21:30',
      });

      expect(checkAndReserve).not.toHaveBeenCalled();
      expect(result.session.isFirst).toBe(true);
      expect(result.session.reRectQuotaUsed).toBe(0);
      expect(persist).toHaveBeenCalled();
    });

    it('reserves repeat quota atomically and persists the exact key', async () => {
      mockFindOne();
      count.mockResolvedValue(1);
      const result = await service.startOrContinueTurn('u1', {
        knownTime: '21:30',
      });
      expect(reserve).toHaveBeenCalledWith(
        { userId: 'u1' },
        'rectification-monthly',
        expect.anything(),
        expect.any(Date),
        'Asia/Ho_Chi_Minh',
      );
      expect(result.session).toMatchObject({
        isFirst: false,
        reRectQuotaUsed: 1,
        quotaKey: 'quota:lineage-original:rectification-monthly:202606',
      });
    });

    it('rejects exhausted repeat quota before inserting a session', async () => {
      mockFindOne();
      count.mockResolvedValue(1);
      reserve.mockRejectedValue(new AppException('QUOTA-001', 402));
      await expect(
        service.startOrContinueTurn('u1', { knownTime: '21:30' }),
      ).rejects.toMatchObject({ code: 'QUOTA-001', status: 402 });
      expect(persist).not.toHaveBeenCalled();
    });

    it('rejects when neither knownTime nor estimatedWindow is provided', async () => {
      mockFindOne();
      count.mockResolvedValue(0);

      await expect(
        service.startOrContinueTurn('u1', {}),
      ).rejects.toBeInstanceOf(AppException);
    });

    it('defaults mode to user.conversationMode when dto.mode is absent (A3)', async () => {
      mockFindOne({ userResult: makeUser({ conversationMode: 'vedic' }) });
      count.mockResolvedValue(0);
      rectifyBirthTime.mockReturnValue((async function* () {})());

      const { stream } = await service.startOrContinueTurn('u1', {
        knownTime: '21:30',
      });
      await drain(stream);

      expect(rectifyBirthTime).toHaveBeenCalledWith(
        expect.objectContaining({ mode: 'vedic' }),
      );
    });

    it('honors an explicit dto.mode over user.conversationMode (A3)', async () => {
      mockFindOne({ userResult: makeUser({ conversationMode: 'vedic' }) });
      count.mockResolvedValue(0);
      rectifyBirthTime.mockReturnValue((async function* () {})());

      const { stream } = await service.startOrContinueTurn('u1', {
        knownTime: '21:30',
        mode: 'western',
      });
      await drain(stream);

      expect(rectifyBirthTime).toHaveBeenCalledWith(
        expect.objectContaining({ mode: 'western' }),
      );
    });

    it('resolves the generation language from Accept-Language over a stale user.language', async () => {
      mockFindOne({ userResult: makeUser({ language: 'en' }) });
      count.mockResolvedValue(0);
      rectifyBirthTime.mockReturnValue((async function* () {})());

      const { stream } = await service.startOrContinueTurn(
        'u1',
        { knownTime: '21:30' },
        'vi',
      );
      await drain(stream);

      expect(rectifyBirthTime).toHaveBeenCalledWith(
        expect.objectContaining({ language: 'vi' }),
      );
    });

    it('honors an explicit dto.language over the Accept-Language header', async () => {
      mockFindOne({ userResult: makeUser({ language: 'en' }) });
      count.mockResolvedValue(0);
      rectifyBirthTime.mockReturnValue((async function* () {})());

      const { stream } = await service.startOrContinueTurn(
        'u1',
        { knownTime: '21:30', language: 'en' },
        'vi',
      );
      await drain(stream);

      expect(rectifyBirthTime).toHaveBeenCalledWith(
        expect.objectContaining({ language: 'en' }),
      );
    });

    it('ignores an unsupported dto.language (only @IsString(), not @IsEnum)', async () => {
      mockFindOne({ userResult: makeUser({ language: 'en' }) });
      count.mockResolvedValue(0);
      rectifyBirthTime.mockReturnValue((async function* () {})());

      const { stream } = await service.startOrContinueTurn(
        'u1',
        { knownTime: '21:30', language: 'klingon' },
        'vi',
      );
      await drain(stream);

      expect(rectifyBirthTime).toHaveBeenCalledWith(
        expect.objectContaining({ language: 'vi' }),
      );
    });

    it('ignores an unsupported user.language rather than forwarding it', async () => {
      mockFindOne({ userResult: makeUser({ language: 'klingon' }) });
      count.mockResolvedValue(0);
      rectifyBirthTime.mockReturnValue((async function* () {})());

      const { stream } = await service.startOrContinueTurn('u1', {
        knownTime: '21:30',
      });
      await drain(stream);

      expect(rectifyBirthTime).toHaveBeenCalledWith(
        expect.objectContaining({ language: 'en' }),
      );
    });

    it('falls back to user.language when neither dto.language nor a header is present', async () => {
      mockFindOne({ userResult: makeUser({ language: 'vi' }) });
      count.mockResolvedValue(0);
      rectifyBirthTime.mockReturnValue((async function* () {})());

      const { stream } = await service.startOrContinueTurn('u1', {
        knownTime: '21:30',
      });
      await drain(stream);

      expect(rectifyBirthTime).toHaveBeenCalledWith(
        expect.objectContaining({ language: 'vi' }),
      );
    });

    it('ignores an unsupported Accept-Language and falls through to user.language', async () => {
      mockFindOne({ userResult: makeUser({ language: 'vi' }) });
      count.mockResolvedValue(0);
      rectifyBirthTime.mockReturnValue((async function* () {})());

      const { stream } = await service.startOrContinueTurn(
        'u1',
        { knownTime: '21:30' },
        'fr',
      );
      await drain(stream);

      expect(rectifyBirthTime).toHaveBeenCalledWith(
        expect.objectContaining({ language: 'vi' }),
      );
    });

    it('normalizes a full Accept-Language header to its primary subtag', async () => {
      mockFindOne({ userResult: makeUser({ language: 'en' }) });
      count.mockResolvedValue(0);
      rectifyBirthTime.mockReturnValue((async function* () {})());

      const { stream } = await service.startOrContinueTurn(
        'u1',
        { knownTime: '21:30' },
        'vi-VN,vi;q=0.9,en;q=0.8',
      );
      await drain(stream);

      expect(rectifyBirthTime).toHaveBeenCalledWith(
        expect.objectContaining({ language: 'vi' }),
      );
    });
  });

  describe('startOrContinueTurn — continueTurn (sessionId present)', () => {
    it('resumes the engine session by forwarding session.engineSessionId (turn-resumes-engine-session)', async () => {
      const session = {
        id: 's1',
        userId: 'u1',
        status: RectificationStatus.COLLECTING,
        questionCount: 0,
        engineSessionId: 'engine-abc',
        proposedTimes: [],
      };
      mockFindOne({ sessionResult: session });
      rectifyBirthTime.mockReturnValue((async function* () {})());

      const { stream } = await service.startOrContinueTurn('u1', {
        sessionId: 's1',
        message: 'Born around sunset',
      });
      await drain(stream);

      expect(rectifyBirthTime).toHaveBeenCalledWith(
        expect.objectContaining({
          sessionId: 'engine-abc',
          message: 'Born around sunset',
        }),
      );
      expect(session.questionCount).toBe(1);
    });

    it('rejects a follow-up turn once questionCount >= MAX_QUESTIONS (question-count-bounds)', async () => {
      const session = {
        id: 's1',
        userId: 'u1',
        status: RectificationStatus.COLLECTING,
        questionCount: 14,
        engineSessionId: 'engine-abc',
        proposedTimes: [],
      };
      mockFindOne({ sessionResult: session });

      await expect(
        service.startOrContinueTurn('u1', {
          sessionId: 's1',
          message: 'answer',
        }),
      ).rejects.toBeInstanceOf(AppException);
      expect(rectifyBirthTime).not.toHaveBeenCalled();
    });

    it('throws NotFoundException when the session does not exist', async () => {
      mockFindOne({ sessionResult: null });

      await expect(
        service.startOrContinueTurn('u1', {
          sessionId: 'missing',
          message: 'x',
        }),
      ).rejects.toThrow();
    });

    it('defaults mode to user.conversationMode when dto.mode is absent (A3)', async () => {
      const session = {
        id: 's1',
        userId: 'u1',
        status: RectificationStatus.COLLECTING,
        questionCount: 0,
        engineSessionId: 'engine-abc',
        proposedTimes: [],
      };
      mockFindOne({
        sessionResult: session,
        userResult: makeUser({ conversationMode: 'vedic' }),
      });
      rectifyBirthTime.mockReturnValue((async function* () {})());

      const { stream } = await service.startOrContinueTurn('u1', {
        sessionId: 's1',
        message: 'answer',
      });
      await drain(stream);

      expect(rectifyBirthTime).toHaveBeenCalledWith(
        expect.objectContaining({ mode: 'vedic' }),
      );
    });

    it('resolves the generation language from Accept-Language on a follow-up turn', async () => {
      const session = {
        id: 's1',
        userId: 'u1',
        status: RectificationStatus.COLLECTING,
        questionCount: 0,
        engineSessionId: 'engine-abc',
        proposedTimes: [],
      };
      mockFindOne({
        sessionResult: session,
        userResult: makeUser({ language: 'en' }),
      });
      rectifyBirthTime.mockReturnValue((async function* () {})());

      const { stream } = await service.startOrContinueTurn(
        'u1',
        { sessionId: 's1', message: 'answer' },
        'vi',
      );
      await drain(stream);

      expect(rectifyBirthTime).toHaveBeenCalledWith(
        expect.objectContaining({ language: 'vi' }),
      );
    });

    it('falls back to en when the user row is missing, without crashing', async () => {
      const session = {
        id: 's1',
        userId: 'u1',
        status: RectificationStatus.COLLECTING,
        questionCount: 0,
        engineSessionId: 'engine-abc',
        proposedTimes: [],
      };
      mockFindOne({ sessionResult: session, userResult: null });
      rectifyBirthTime.mockReturnValue((async function* () {})());

      const { stream } = await service.startOrContinueTurn('u1', {
        sessionId: 's1',
        message: 'answer',
      });
      await drain(stream);

      expect(rectifyBirthTime).toHaveBeenCalledWith(
        expect.objectContaining({ language: 'en' }),
      );
    });

    it('falls back to western when the user row is missing, without crashing (A3)', async () => {
      const session = {
        id: 's1',
        userId: 'u1',
        status: RectificationStatus.COLLECTING,
        questionCount: 0,
        engineSessionId: 'engine-abc',
        proposedTimes: [],
      };
      mockFindOne({ sessionResult: session, userResult: null });
      rectifyBirthTime.mockReturnValue((async function* () {})());

      const { stream } = await service.startOrContinueTurn('u1', {
        sessionId: 's1',
        message: 'answer',
      });
      await drain(stream);

      expect(rectifyBirthTime).toHaveBeenCalledWith(
        expect.objectContaining({ mode: 'western' }),
      );
    });
  });

  describe('runTurn / handleEvent', () => {
    it('persists the proposal and moves the session to Proposed on a terminal result event (terminal-result-persists-proposal)', async () => {
      mockFindOne({
        sessionResult: {
          id: 's1',
          userId: 'u1',
          status: RectificationStatus.COLLECTING,
          questionCount: 3,
          engineSessionId: 'engine-1',
          proposedTimes: [],
        },
      });
      const resultEvent = {
        kind: 'result',
        event: {
          finalTime: '21:15:00',
          ascSign: 'Leo',
          confidenceTier: 'High',
          remainingCandidateCount: 1,
          rationale: 'r',
          truncated: false,
        },
      };
      rectifyBirthTime.mockReturnValue(
        (async function* () {
          yield resultEvent;
        })(),
      );

      const { session, stream } = await service.startOrContinueTurn('u1', {
        sessionId: 's1',
        message: 'answer',
      });
      const events = await drain(stream);

      expect(events).toHaveLength(1);
      expect(events[0]).toMatchObject(resultEvent);
      expect(events[0].proposedTimeId).toBeDefined();
      // A1: confidenceScore is derived server-side from confidenceTier
      // (CONFIDENCE_SCORE_BY_TIER) — 'High' -> 65 — and streamed on the
      // result frame's `event`, not just persisted.
      expect(events[0].event.confidenceScore).toBe(65);
      expect(session.status).toBe(RectificationStatus.PROPOSED);
      expect(session.proposedTimes).toHaveLength(1);
      expect(session.proposedTimes[0]).toMatchObject({
        finalTime: '21:15:00',
        ascSign: 'Leo',
        confidenceScore: 65,
      });
    });

    it('persists one assistant RectificationEvent with accumulated text_delta content before the terminal result (two-sided-transcript)', async () => {
      mockFindOne({
        sessionResult: {
          id: 's1',
          userId: 'u1',
          status: RectificationStatus.COLLECTING,
          questionCount: 3,
          engineSessionId: 'engine-1',
          proposedTimes: [],
        },
      });
      rectifyBirthTime.mockReturnValue(
        (async function* () {
          yield { kind: 'text_delta', event: { content: 'What time ' } };
          yield { kind: 'text_delta', event: { content: 'were you born?' } };
          yield {
            kind: 'result',
            event: {
              finalTime: '21:15:00',
              ascSign: 'Leo',
              confidenceTier: 'High',
              remainingCandidateCount: 1,
              rationale: 'r',
              truncated: false,
            },
          };
        })(),
      );

      const { stream } = await service.startOrContinueTurn('u1', {
        sessionId: 's1',
        message: 'answer',
      });
      await drain(stream);

      const assistantCreateCalls = create.mock.calls.filter(
        ([entity, data]) =>
          entity === RectificationEvent && data.author === 'assistant',
      );
      expect(assistantCreateCalls).toHaveLength(1);
      expect(assistantCreateCalls[0][1]).toMatchObject({
        sessionId: 's1',
        eventText: 'What time were you born?',
        author: 'assistant',
      });
      // The user's own answer (continueTurn) is still persisted separately.
      const userCreateCalls = create.mock.calls.filter(
        ([entity, data]) =>
          entity === RectificationEvent && data.author === 'user',
      );
      expect(userCreateCalls).toHaveLength(1);
    });

    it('persists the accumulated assistant text when the consumer disconnects before the result frame (disconnect-persists-partial-turn)', async () => {
      mockFindOne({
        sessionResult: {
          id: 's1',
          userId: 'u1',
          status: RectificationStatus.COLLECTING,
          questionCount: 3,
          engineSessionId: 'engine-1',
          proposedTimes: [],
        },
      });
      rectifyBirthTime.mockReturnValue(
        (async function* () {
          yield { kind: 'text_delta', event: { content: 'What time ' } };
          yield { kind: 'text_delta', event: { content: 'were you born?' } };
          // Never reached — the consumer disconnects before this.
          yield {
            kind: 'result',
            event: {
              finalTime: '21:15:00',
              ascSign: 'Leo',
              confidenceTier: 'High',
              remainingCandidateCount: 1,
              rationale: 'r',
              truncated: false,
            },
          };
        })(),
      );

      const { stream } = await service.startOrContinueTurn('u1', {
        sessionId: 's1',
        message: 'answer',
      });

      // Mirrors the controller's `streamWithHeartbeat`: a `for await...of`
      // `break` on `response.on('close')` calls the generator's `.return()`
      // — a return completion (runs `finally`, does NOT enter `catch`).
      const first = await stream.next();
      expect(first.value).toMatchObject({ kind: 'text_delta' });
      await stream.return(undefined);

      const assistantCreateCalls = create.mock.calls.filter(
        ([entity, data]) =>
          entity === RectificationEvent && data.author === 'assistant',
      );
      expect(assistantCreateCalls).toHaveLength(1);
      expect(assistantCreateCalls[0][1]).toMatchObject({
        sessionId: 's1',
        eventText: 'What time ',
        author: 'assistant',
      });
    });

    it('persists the proposal and moves to Proposed when the result arrives on an early turn (terminal-result-at-any-question-count)', async () => {
      mockFindOne({
        sessionResult: {
          id: 's1',
          userId: 'u1',
          status: RectificationStatus.COLLECTING,
          questionCount: 1,
          engineSessionId: 'engine-1',
          proposedTimes: [],
        },
      });
      const resultEvent = {
        kind: 'result',
        event: {
          finalTime: '21:15:00',
          ascSign: 'Leo',
          confidenceTier: 'High',
          remainingCandidateCount: 1,
          rationale: 'r',
          truncated: false,
        },
      };
      rectifyBirthTime.mockReturnValue(
        (async function* () {
          yield resultEvent;
        })(),
      );

      const { session, stream } = await service.startOrContinueTurn('u1', {
        sessionId: 's1',
        message: 'answer',
      });
      const events = await drain(stream);

      // The frame is relayed to the client, with the stored proposal id attached.
      expect(events).toHaveLength(1);
      expect(events[0]).toMatchObject(resultEvent);
      expect(events[0].proposedTimeId).toBeDefined();
      // ...and stored as the proposal — `result` is terminal/authoritative in
      // core-vedic, even on an early turn (e.g. a Case A known-time short-circuit).
      expect(session.status).toBe(RectificationStatus.PROPOSED);
      expect(session.proposedTimes).toHaveLength(1);
      expect(session.proposedTimes[0]).toMatchObject({
        finalTime: '21:15:00',
        ascSign: 'Leo',
      });
    });

    it('caches engineSessionId on session_started', async () => {
      mockFindOne();
      count.mockResolvedValue(0);
      const startedEvent = {
        kind: 'session_started',
        event: { sessionId: 'engine-xyz' },
      };
      rectifyBirthTime.mockReturnValue(
        (async function* () {
          yield startedEvent;
        })(),
      );

      const { session, stream } = await service.startOrContinueTurn('u1', {
        knownTime: '21:30',
      });
      await drain(stream);

      expect(session.engineSessionId).toBe('engine-xyz');
    });

    it('abandons the session on an in-stream error event (grpc-error-event)', async () => {
      mockFindOne();
      count.mockResolvedValue(0);
      const errorEvent = {
        kind: 'error',
        event: { code: 'ENGINE_ERR', message: 'bad' },
      };
      rectifyBirthTime.mockReturnValue(
        (async function* () {
          // A partial question was streamed before the engine errored —
          // discard-on-engine-error means it must NOT be persisted.
          yield { kind: 'text_delta', event: { content: 'partial question' } };
          yield errorEvent;
        })(),
      );

      const { session, stream } = await service.startOrContinueTurn('u1', {
        knownTime: '21:30',
      });
      const events = await drain(stream);

      expect(events).toEqual([
        { kind: 'text_delta', event: { content: 'partial question' } },
        errorEvent,
      ]);
      expect(session.status).toBe(RectificationStatus.ABANDONED);
      expect(
        create.mock.calls.filter(
          ([entity, data]) =>
            entity === RectificationEvent && data.author === 'assistant',
        ),
      ).toHaveLength(0);
    });

    it('abandons the session and yields a synthetic error event when the gRPC stream throws (grpc-error-thrown)', async () => {
      mockFindOne();
      count.mockResolvedValue(0);
      rectifyBirthTime.mockReturnValue(
        (async function* () {
          // Discard-on-engine-error: a partial question streamed before the
          // throw must NOT be persisted — the session is Abandoned outright.
          yield { kind: 'text_delta', event: { content: 'partial question' } };
          throw new Error('JyotishError: upstream down');
        })(),
      );

      const { session, stream } = await service.startOrContinueTurn('u1', {
        knownTime: '21:30',
      });
      const events = await drain(stream);

      expect(events).toEqual([
        { kind: 'text_delta', event: { content: 'partial question' } },
        { kind: 'error', event: { code: 'INTERNAL', message: 'SRV-001' } },
      ]);
      expect(session.status).toBe(RectificationStatus.ABANDONED);
      expect(
        create.mock.calls.filter(
          ([entity, data]) =>
            entity === RectificationEvent && data.author === 'assistant',
        ),
      ).toHaveLength(0);
    });

    it('keeps the session Collecting and yields a retry-able synthetic event on a transient engine outage (HIGH-05)', async () => {
      mockFindOne();
      count.mockResolvedValue(0);
      rectifyBirthTime.mockReturnValue(
        (async function* () {
          // Discard-on-engine-error: the session stays Collecting and the
          // client resends the same turn, so the engine will produce a
          // fresh question — persisting the partial fragment here would
          // leave a broken half-sentence permanently above it.
          yield { kind: 'text_delta', event: { content: 'partial question' } };
          throw new JyotishModelError(14, 'UNAVAILABLE');
        })(),
      );

      const { session, stream } = await service.startOrContinueTurn('u1', {
        knownTime: '21:30',
      });
      const events = await drain(stream);

      expect(events).toEqual([
        { kind: 'text_delta', event: { content: 'partial question' } },
        {
          kind: 'error',
          event: { code: 'MODEL_UNAVAILABLE', message: 'AI-001' },
        },
      ]);
      // Unlike every other failure path, a transient outage is retry-able —
      // the session must NOT be abandoned so the client can resend the turn.
      expect(session.status).toBe(RectificationStatus.COLLECTING);
      expect(
        create.mock.calls.filter(
          ([entity, data]) =>
            entity === RectificationEvent && data.author === 'assistant',
        ),
      ).toHaveLength(0);
    });
  });

  describe('failure quota refunds', () => {
    it('refunds the persisted owner/month key once, even after the period and entitlement change', async () => {
      const session = {
        id: 'repeat',
        userId: 'u1',
        status: RectificationStatus.COLLECTING,
        isFirst: false,
        reRectQuotaUsed: 1,
        quotaKey: 'quota:old-owner:rectification-monthly:202605',
      };
      mockFindOne({ sessionResult: session });
      await service['refundFailedSession'](session, true);
      await service['refundFailedSession'](session, true);
      expect(refund).toHaveBeenCalledTimes(1);
      expect(refund).toHaveBeenCalledWith(
        'quota:old-owner:rectification-monthly:202605',
        expect.anything(),
      );
      expect(session.reRectQuotaUsed).toBe(0);
      expect(session.status).toBe(RectificationStatus.ABANDONED);
    });

    it('never derives a refund key for a legacy session without a stored key', async () => {
      const session = {
        id: 'legacy',
        userId: 'u1',
        isFirst: false,
        reRectQuotaUsed: 1,
      };
      mockFindOne({ sessionResult: session });
      await service['refundFailedSession'](session, true);
      expect(refund).not.toHaveBeenCalled();
    });

    it('restores first-free eligibility on terminal engine failure', async () => {
      mockFindOne();
      count.mockResolvedValue(0);
      rectifyBirthTime.mockReturnValue(
        (async function* () {
          throw new Error('engine failed');
        })(),
      );
      const { session, stream } = await service.startOrContinueTurn('u1', {
        knownTime: '21:30',
      });
      await drain(stream);
      expect(session.isFirst).toBe(false);
      expect(refund).not.toHaveBeenCalled();
    });
  });

  describe('apply', () => {
    it('unlocks the life map on apply (apply-unlocks-life-map)', async () => {
      const user = makeUser();
      const session = {
        id: 's1',
        userId: 'u1',
        status: RectificationStatus.PROPOSED,
        proposedTimes: [{ id: 'p1', finalTime: '21:15:00' }],
      };
      mockFindOne({ userResult: user, sessionResult: session });
      updateBirthTime.mockResolvedValue({
        customerId: 'cust-1',
        chartId: 'chart-2',
      });

      const result = await service.apply('u1', 's1', { selectedTimeId: 'p1' });

      expect(updateBirthTime).toHaveBeenCalledWith(
        'u1',
        {
          birthTime: '21:15:00',
          gender: 'female',
          mode: 'western',
        },
        expect.any(Function),
      );
      expect(invalidateInterpretations).not.toHaveBeenCalled();
      const tx = { nativeDelete: jest.fn() };
      await updateBirthTime.mock.calls[0][2](tx);
      expect(invalidateInterpretations).toHaveBeenCalledWith('u1', tx);
      expect(session.status).toBe(RectificationStatus.APPLIED);
      expect(session.selectedTimeId).toBe('p1');
      expect(session.firstAppliedAt).toBeInstanceOf(Date);
      expect(session.freeSwapUntil).toEqual(expect.any(String));
      expect(user.accessMode).toBe('life_map');
      expect(result).toMatchObject({
        sessionId: 's1',
        status: RectificationStatus.APPLIED,
        appliedTime: '21:15:00',
        accessMode: 'life_map',
      });
    });

    it('keeps the session Proposed and maps to SRV-001/500 when identity.updateBirthTime fails', async () => {
      const session = {
        id: 's1',
        userId: 'u1',
        status: RectificationStatus.PROPOSED,
        proposedTimes: [{ id: 'p1', finalTime: '21:15:00' }],
      };
      mockFindOne({ sessionResult: session });
      updateBirthTime.mockRejectedValue(new Error('core-vedic down'));

      await expect(
        service.apply('u1', 's1', { selectedTimeId: 'p1' }),
      ).rejects.toBeInstanceOf(AppException);
      expect(session.status).toBe(RectificationStatus.PROPOSED);
    });

    it('rejects with RES-002/409 when the session is not Proposed (HIGH-06)', async () => {
      const session = {
        id: 's1',
        userId: 'u1',
        status: RectificationStatus.COLLECTING,
      };
      mockFindOne({ sessionResult: session });

      await expect(
        service.apply('u1', 's1', { selectedTimeId: 'p1' }),
      ).rejects.toMatchObject({ code: 'RES-002', status: 409 });
    });

    it('throws NotFoundException when the selected proposal id is unknown', async () => {
      const session = {
        id: 's1',
        userId: 'u1',
        status: RectificationStatus.PROPOSED,
        proposedTimes: [{ id: 'p1', finalTime: '21:15:00' }],
      };
      mockFindOne({ sessionResult: session });

      await expect(
        service.apply('u1', 's1', { selectedTimeId: 'unknown' }),
      ).rejects.toThrow();
    });
  });

  describe('swap', () => {
    it('swaps within the free-swap window without touching quota (swap-within-window)', async () => {
      const session = {
        id: 's1',
        userId: 'u1',
        status: RectificationStatus.APPLIED,
        freeSwapUntil: '2099-01-01',
        proposedTimes: [{ id: 'p2', finalTime: '22:00:00' }],
      };
      mockFindOne({ sessionResult: session });
      updateBirthTime.mockResolvedValue({
        customerId: 'cust-1',
        chartId: 'chart-3',
      });

      const result = await service.swap('u1', 's1', { selectedTimeId: 'p2' });

      expect(updateBirthTime).toHaveBeenCalledWith(
        'u1',
        {
          birthTime: '22:00:00',
          gender: 'female',
          mode: 'western',
        },
        expect.any(Function),
      );
      expect(invalidateInterpretations).not.toHaveBeenCalled();
      const tx = { nativeDelete: jest.fn() };
      await updateBirthTime.mock.calls[0][2](tx);
      expect(invalidateInterpretations).toHaveBeenCalledWith('u1', tx);
      expect(session.selectedTimeId).toBe('p2');
      expect(session.status).toBe(RectificationStatus.APPLIED);
      expect(checkAndReserve).not.toHaveBeenCalled();
      expect(result).toMatchObject({
        sessionId: 's1',
        appliedTime: '22:00:00',
      });
    });

    it('rejects outright with QUOTA-001/402 outside the free-swap window, with no mutation (swap-outside-window)', async () => {
      const session = {
        id: 's1',
        userId: 'u1',
        status: RectificationStatus.APPLIED,
        freeSwapUntil: '2000-01-01',
        proposedTimes: [{ id: 'p2', finalTime: '22:00:00' }],
      };
      mockFindOne({ sessionResult: session });

      await expect(
        service.swap('u1', 's1', { selectedTimeId: 'p2' }),
      ).rejects.toMatchObject({ getStatus: expect.any(Function) });
      expect(updateBirthTime).not.toHaveBeenCalled();
      expect(session.selectedTimeId).toBeUndefined();
      expect(flush).not.toHaveBeenCalled();
    });

    it('rejects with RES-002/409 when the session is not Applied (HIGH-06)', async () => {
      const session = {
        id: 's1',
        userId: 'u1',
        status: RectificationStatus.PROPOSED,
      };
      mockFindOne({ sessionResult: session });

      await expect(
        service.swap('u1', 's1', { selectedTimeId: 'p2' }),
      ).rejects.toMatchObject({ code: 'RES-002', status: 409 });
    });
  });

  describe('listSessions', () => {
    it('returns an empty array when the user has no sessions (list-sessions-empty)', async () => {
      find.mockResolvedValue([]);
      const result = await service.listSessions('u1');
      expect(result).toEqual([]);
    });

    it('returns sessions newest-first, each with its Q&A events (list-sessions-with-events)', async () => {
      const s1 = {
        id: 's1',
        userId: 'u1',
        status: RectificationStatus.PROPOSED,
        isFirst: false,
        reRectQuotaUsed: 1,
        timeRangeLimit: { start: '19:30', end: '23:30' },
        searchWindow: undefined,
        questionCount: 3,
        proposedTimes: [{ id: 'p1', finalTime: '21:15:00' }],
        selectedTimeId: 'p1',
        firstAppliedAt: undefined,
        freeSwapUntil: undefined,
        createdAt: new Date('2026-08-22T10:00:00Z'),
        updatedAt: new Date('2026-08-22T10:05:00Z'),
      };
      find.mockResolvedValueOnce([s1]).mockResolvedValueOnce([
        {
          id: 'e1',
          sessionId: 's1',
          eventText: 'Born around sunset',
          eventDate: '2026-08-22',
          createdAt: new Date('2026-08-22T10:01:00Z'),
        },
      ]);

      const result = await service.listSessions('u1');

      expect(find).toHaveBeenCalledTimes(2);
      expect(result).toHaveLength(1);
      expect(result[0].id).toBe('s1');
      expect(result[0].proposedTimes).toEqual([
        { id: 'p1', finalTime: '21:15:00' },
      ]);
      expect(result[0].events).toHaveLength(1);
      expect(result[0].events[0].eventText).toBe('Born around sunset');
    });

    it('derives confidenceScore on read for a proposedTimes row persisted before A1, and surfaces event author (A1 back-fill + A2)', async () => {
      const s1 = {
        id: 's1',
        userId: 'u1',
        status: RectificationStatus.PROPOSED,
        isFirst: true,
        reRectQuotaUsed: 0,
        timeRangeLimit: { start: '19:30', end: '23:30' },
        questionCount: 1,
        // Legacy row: written before A1, so it has confidenceTier but no
        // confidenceScore.
        proposedTimes: [
          { id: 'p1', finalTime: '21:15:00', confidenceTier: 'Moderate' },
        ],
        createdAt: new Date('2026-08-22T10:00:00Z'),
        updatedAt: new Date('2026-08-22T10:05:00Z'),
      };
      find.mockResolvedValueOnce([s1]).mockResolvedValueOnce([
        {
          id: 'e1',
          sessionId: 's1',
          eventText: 'What time were you born?',
          eventDate: '2026-08-22',
          author: 'assistant',
          createdAt: new Date('2026-08-22T10:00:30Z'),
        },
        {
          id: 'e2',
          sessionId: 's1',
          eventText: 'Around sunset',
          eventDate: '2026-08-22',
          author: 'user',
          createdAt: new Date('2026-08-22T10:01:00Z'),
        },
      ]);

      const result = await service.listSessions('u1');

      expect(result[0].proposedTimes[0].confidenceScore).toBe(42);
      expect(result[0].events[0].author).toBe('assistant');
      expect(result[0].events[1].author).toBe('user');
    });
  });

  describe('getRecommended', () => {
    // Applied-session lookup and the plain user lookup both go through
    // findOne; the entity discriminates them.
    function mockRecommended({
      user = makeUser(),
      birthData = makeBirthData(),
      applied = null,
    } = {}) {
      findOne.mockImplementation(async (entity) => {
        if (entity === User) return user;
        if (entity === BirthData) return birthData;
        if (entity === RectificationSession) return applied;
        return null;
      });
    }

    function appliedSession(overrides = {}) {
      return {
        id: 's1',
        userId: 'u1',
        status: RectificationStatus.APPLIED,
        freeSwapUntil: '2099-01-01',
        proposedTimes: [
          { id: 'p1', finalTime: '22:00:00', confidenceTier: 'Moderate' },
        ],
        ...overrides,
      };
    }

    it('reports an open free-swap window with the applied session and its proposals', async () => {
      mockRecommended({ applied: appliedSession() });
      count.mockResolvedValue(1);

      const result = await service.getRecommended('u1');

      expect(result.isWithinFreeSwapWindow).toBe(true);
      expect(result.appliedSessionId).toBe('s1');
      expect(result.freeSwapUntil).toBe('2099-01-01');
      expect(result.birthDate).toBe('1990-01-01');
      expect(result).not.toHaveProperty('events');
      // Back-filled from the tier, exactly as listSessions does.
      expect(result.proposedTimes[0].confidenceScore).toBe(42);
    });

    it('reports the window closed once freeSwapUntil is in the past, while still naming the session', async () => {
      mockRecommended({
        applied: appliedSession({ freeSwapUntil: '2000-01-01' }),
      });
      count.mockResolvedValue(1);

      const result = await service.getRecommended('u1');

      expect(result.isWithinFreeSwapWindow).toBe(false);
      expect(result.appliedSessionId).toBe('s1');
    });

    it('returns the current birth date even when there is no applied session', async () => {
      mockRecommended({ applied: null });
      count.mockResolvedValue(0);

      const result = await service.getRecommended('u1');

      expect(result.birthDate).toBe('1990-01-01');
      expect(result.proposedTimes).toEqual([]);
    });

    it('returns a null birth date when the caller has no birth data', async () => {
      mockRecommended({ birthData: null });

      const result = await service.getRecommended('u1');

      expect(result.birthDate).toBeNull();
    });

    it('reports hasAnySession false when the caller has never started one, so the always-free first session is still available', async () => {
      mockRecommended();
      count.mockResolvedValue(0);

      const result = await service.getRecommended('u1');

      expect(result.hasAnySession).toBe(false);
      expect(result.appliedSessionId).toBeNull();
      expect(result.freeSwapUntil).toBeNull();
      expect(result.isWithinFreeSwapWindow).toBe(false);
      expect(result.proposedTimes).toEqual([]);
    });

    it('reports the canonical Free repeat paywall allowance', async () => {
      mockRecommended();
      count.mockResolvedValue(1);
      getTier.mockResolvedValue('free');
      remaining.mockResolvedValue({ remaining: 0, limit: 0 });

      const result = await service.getRecommended('u1');

      expect(result.tier).toBe('free');
      expect(result.quotaRemaining).toBe(0);
      expect(result.quotaLimit).toBe(0);
      expect(result.proResetIn).toBeNull();
      expect(remaining).toHaveBeenCalledWith(
        { userId: 'u1' },
        'rectification-monthly',
        expect.any(Date),
        'Asia/Ho_Chi_Minh',
      );
      expect(resetsAt).not.toHaveBeenCalled();
    });

    it('falls back to the free tier when the entitlement reader is unbound', async () => {
      const moduleRef = await Test.createTestingModule({
        providers: [
          RectificationService,
          {
            provide: EntityManager,
            useValue: {
              findOne,
              find,
              count,
              create,
              persist,
              flush,
              transactional,
            },
          },
          { provide: VedicGrpcClient, useValue: { rectifyBirthTime } },
          {
            provide: CustomerChartResolverService,
            useValue: { updateBirthTime },
          },
          {
            provide: QuotaService,
            useValue: {
              reserve,
              refund,
              checkAndReserve,
              rollback,
              remaining,
              resetsAt,
            },
          },
          {
            provide: LifeMapService,
            useValue: {
              generateAhaMoment: jest.fn(() => Promise.resolve(null)),
            },
          },
        ],
      }).compile();
      const unbound = moduleRef.get(RectificationService);
      mockRecommended();
      count.mockResolvedValue(1);

      const result = await unbound.getRecommended('u1');

      expect(result.tier).toBe('free');
    });

    it('rejects an unknown caller', async () => {
      mockRecommended({ user: null });

      await expect(service.getRecommended('u1')).rejects.toThrow(
        'No valid JWT token provided',
      );
    });
  });
});
