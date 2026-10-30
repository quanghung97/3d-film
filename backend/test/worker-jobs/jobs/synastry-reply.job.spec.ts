// @ts-nocheck
import { jest } from '@jest/globals';

import { SynastryReplyJob } from '@/worker/jobs/handlers/synastry-reply.job';
import { NotificationType } from '@common/enums/notification-type.enum';
import { SynastryTurn } from '@/modules/synastry/entities/synastry-turn.entity';
import { SynastryProfile } from '@/modules/synastry/entities/synastry-profile.entity';
import { SynastryStreamEvent } from '@/modules/synastry/entities/synastry-stream-event.entity';
import { SYNASTRY_STREAM_CHUNK_MIN_CHARS } from '@/modules/synastry/constants';
import { SynastryWallet } from '@/modules/synastry/entities/synastry-wallet.entity';
import { SynastryTurnStatus } from '@/modules/synastry/enums';
import { User } from '@/modules/users/entities/user.entity';
import {
  InterpretationLength,
  InterpretationStyle,
} from '@/modules/onboarding/enums';

function narrativeStream(events: object[]) {
  return {
    async *[Symbol.asyncIterator]() {
      for (const e of events) yield e;
    },
  };
}

function makeEm(turn: any, user: any, synastryWallet: any = null) {
  const em = {
    findOne: jest.fn().mockImplementation((entity: any) => {
      if (entity === SynastryTurn) return Promise.resolve(turn);
      if (entity === User) return Promise.resolve(user);
      if (entity === SynastryWallet) return Promise.resolve(synastryWallet);
      return Promise.resolve(null);
    }),
    find: jest.fn().mockResolvedValue([]),
    create: jest.fn((_e: any, d: any) => ({ ...d })),
    persist: jest.fn(),
    flush: jest.fn().mockResolvedValue(undefined),
    remove: jest.fn(),
    nativeDelete: jest.fn().mockResolvedValue(0),
    nativeUpdate: jest.fn().mockResolvedValue(1),
  };
  em.fork = jest.fn().mockReturnValue(em);
  em.transactional = jest.fn(async (work) => work(em));
  return em;
}

describe('SynastryReplyJob', () => {
  let wallet: any;
  let notifications: any;
  let outbox: any;
  let logger: any;

  beforeEach(() => {
    jest.clearAllMocks();
    wallet = {
      refund: jest.fn().mockResolvedValue(undefined),
      refundInTransaction: jest.fn(async (_tx, turn) => {
        turn.status = SynastryTurnStatus.FAILED;
        return true;
      }),
      isPremiumTier: jest.fn().mockResolvedValue(true),
    };
    notifications = {
      recordIntent: jest.fn().mockResolvedValue('n1'),
      dispatchPending: jest.fn().mockResolvedValue(undefined),
    };
    outbox = { enqueue: jest.fn() };
    logger = { warn: jest.fn(), error: jest.fn() };
  });

  function build(em: any, vedic: any) {
    return new SynastryReplyJob(
      em,
      vedic,
      wallet,
      notifications,
      outbox,
      logger,
    );
  }

  it('success: streams the narrative, seals the answer, notifies, no refund', async () => {
    const turn: any = {
      id: 't1',
      userId: 'u1',
      walletId: 'w1',
      status: SynastryTurnStatus.PENDING,
      compatibilityId: 'comp-1',
      astrologyMode: 'vedic',
      dashaWindowPreset: '7y',
    };
    const user: any = { id: 'u1', language: 'en' };
    const em = makeEm(turn, user, { id: 'w1', contentLocked: false });
    const milestones: number[] = [];
    em.flush.mockImplementation(async () => {
      milestones.push(turn.progressPercent ?? 0);
    });
    const vedic = {
      compatibilityNarrative: jest.fn().mockReturnValue(
        narrativeStream([
          { kind: 'text_delta', event: { content: 'Hello' } },
          { kind: 'text_delta', event: { content: ' world' } },
        ]),
      ),
    };

    await build(em, vedic).handle({ turnId: 't1' });

    expect(vedic.compatibilityNarrative).toHaveBeenCalledWith(
      expect.objectContaining({
        compatibilityId: 'comp-1',
        mode: 'vedic',
        language: 'en',
        windowPreset: '7y',
      }),
    );
    expect(vedic.compatibilityNarrative.mock.calls[0][0]).not.toHaveProperty(
      'relationshipIntent',
    );
    expect(milestones).toEqual(expect.arrayContaining([45, 90, 100]));
    expect(milestones.indexOf(45)).toBeLessThan(milestones.indexOf(90));
    expect(milestones.indexOf(90)).toBeLessThan(milestones.indexOf(100));
    expect(turn.resultText).toBe('Hello world');
    expect(turn.status).toBe(SynastryTurnStatus.ANSWERED_SEALED);
    expect(turn.answeredAt).toBeDefined();
    expect(wallet.refund).not.toHaveBeenCalled();
    expect(outbox.enqueue).not.toHaveBeenCalled();
    // The sealed narrative never rides in the SQS payload or the push body;
    // only the turn identifier is passed for in-app navigation.
    expect(notifications.recordIntent).toHaveBeenCalledWith(
      em,
      'u1',
      expect.objectContaining({
        dedupKey: 'synastry-answered:t1',
        dueAt: expect.any(Date),
        payload: expect.objectContaining({
          userId: 'u1',
          type: NotificationType.SYNASTRY_ANSWERED,
          data: {
            action: { version: 1, type: 'synastry_letters', turnId: 't1' },
          },
        }),
      }),
    );
    expect(
      JSON.stringify(notifications.recordIntent.mock.calls[0][2]),
    ).not.toContain('Hello world');
    expect(notifications.dispatchPending).toHaveBeenCalledWith(['n1']);
  });

  it("sends personaId mapped from the user's interpretation style, mode/language unchanged", async () => {
    const turn: any = {
      id: 't1',
      userId: 'u1',
      walletId: 'w1',
      status: SynastryTurnStatus.PENDING,
      compatibilityId: 'comp-1',
      astrologyMode: 'vedic',
      dashaWindowPreset: '7y',
    };
    const user: any = {
      id: 'u1',
      language: 'en',
      preferredInterpretationStyle: InterpretationStyle.CLASSIC_JYOTISHI,
    };
    const em = makeEm(turn, user, { id: 'w1', contentLocked: false });
    const vedic = {
      compatibilityNarrative: jest
        .fn()
        .mockReturnValue(
          narrativeStream([{ kind: 'text_delta', event: { content: 'Hi' } }]),
        ),
    };

    await build(em, vedic).handle({ turnId: 't1' });

    expect(vedic.compatibilityNarrative).toHaveBeenCalledWith(
      expect.objectContaining({
        compatibilityId: 'comp-1',
        mode: 'vedic',
        language: 'en',
        windowPreset: '7y',
        // classic_jyotishi is NOT a pure underscore→hyphen swap.
        personaId: 'classical-jyotishi',
      }),
    );
  });

  it.each([
    ['western', 'vi', 'en', 'vi'],
    ['vedic', 'en', 'vi', 'en'],
    ['vedic', undefined, 'vi', 'vi'],
    ['western', undefined, undefined, 'en'],
  ])(
    'forwards %s language %s with account language %s as %s to compatibility, timeline and narrative',
    async (mode, queuedLanguage, accountLanguage, expectedLanguage) => {
      const turn: any = {
        id: 't1',
        userId: 'u1',
        profileId: 'p1',
        walletId: 'w1',
        status: SynastryTurnStatus.PENDING,
        compatibilityId: '',
        astrologyMode: mode,
        dashaWindowPreset: '3y',
      };
      const em = makeEm(
        turn,
        { id: 'u1', language: accountLanguage },
        { id: 'w1' },
      );
      const originalFindOne = em.findOne.getMockImplementation();
      em.findOne.mockImplementation((entity, ...args) =>
        entity === SynastryProfile
          ? Promise.resolve({
              id: 'p1',
              birthDate: '1994-03-02',
              birthTime: '12:00:00',
              birthCity: 'Hanoi',
              latitude: 21.0285,
              longitude: 105.8542,
              timezone: 'Asia/Ho_Chi_Minh',
              gender: 'female',
            })
          : originalFindOne(entity, ...args),
      );
      const vedic = {
        compatibilityNarrative: jest
          .fn()
          .mockReturnValue(
            narrativeStream([
              { kind: 'text_delta', event: { content: 'Nội dung' } },
            ]),
          ),
      };
      const timeline = {
        points: [{ meaning: 'Hai bạn dễ lắng nghe nhau.' }],
      };
      const result = {
        mode,
        ashtaKoota: {
          scores: [
            {
              vedicFactor: 'Bhakoot',
              detail: 'Gemini / Cancer',
              detailLabel:
                expectedLanguage === 'vi'
                  ? 'Song Tử / Cự Giải'
                  : 'Gemini / Cancer',
              score: 5,
              maxScore: 7,
            },
          ],
          total: 5,
          maxTotal: 36,
        },
      };
      const rest = {
        createCompatibility: jest.fn().mockResolvedValue({
          compatibilityId: 'comp-vi',
          partnerBChartId: 'chart-b',
          result,
        }),
        getDashaTimeline: jest.fn().mockResolvedValue(timeline),
      };
      const identity = {
        getOrHeal: jest
          .fn()
          .mockResolvedValue({ customerId: 'customer-a', chartId: 'chart-a' }),
      };

      await new SynastryReplyJob(
        em,
        vedic,
        wallet,
        notifications,
        outbox,
        logger,
        identity,
        rest,
      ).handle({ turnId: 't1', language: queuedLanguage });

      expect(rest.createCompatibility).toHaveBeenCalledWith(
        expect.objectContaining({
          mode,
          language: expectedLanguage,
        }),
      );
      expect(rest.getDashaTimeline).toHaveBeenCalledWith({
        partnerAChartId: 'chart-a',
        partnerBChartId: 'chart-b',
        mode,
        language: expectedLanguage,
        windowPreset: '3y',
      });
      expect(vedic.compatibilityNarrative).toHaveBeenCalledWith(
        expect.objectContaining({
          compatibilityId: 'comp-vi',
          language: expectedLanguage,
          mode,
        }),
      );
      expect(turn.result).toEqual(result);
      expect(turn.dashaTimeline).toEqual(timeline);
    },
  );

  it('forwards queued Vietnamese to the SDK despite an English account', async () => {
    const turn: any = {
      id: 't1',
      userId: 'u1',
      walletId: 'w1',
      status: SynastryTurnStatus.PENDING,
      compatibilityId: 'comp-1',
      astrologyMode: 'vedic',
      dashaWindowPreset: '3y',
    };
    const em = makeEm(turn, { id: 'u1', language: 'en' }, { id: 'w1' });
    const vedic = {
      compatibilityNarrative: jest
        .fn()
        .mockReturnValue(
          narrativeStream([
            { kind: 'text_delta', event: { content: 'Nội dung' } },
          ]),
        ),
    };

    await build(em, vedic).handle({ turnId: 't1', language: 'vi' });

    expect(vedic.compatibilityNarrative).toHaveBeenCalledWith(
      expect.objectContaining({ language: 'vi', compatibilityId: 'comp-1' }),
    );
  });

  it.each([
    [InterpretationStyle.DIGITAL_SOULMATE, 'digital-soulmate'],
    [InterpretationStyle.BEGINNER_FRIENDLY, 'beginner-friendly'],
    [InterpretationStyle.POETIC_STORYTELLER, 'poetic-storyteller'],
    [InterpretationStyle.CLASSIC_JYOTISHI, 'classical-jyotishi'],
    [InterpretationStyle.PRACTICAL_COACH, 'practical-coach'],
    [InterpretationStyle.WARM_FRIEND, 'warm-friend'],
  ])(
    'maps every InterpretationStyle exhaustively: %s -> %s',
    async (style, expectedPersonaId) => {
      const turn: any = {
        id: 't1',
        userId: 'u1',
        walletId: 'w1',
        status: SynastryTurnStatus.PENDING,
        compatibilityId: 'comp-1',
        astrologyMode: 'vedic',
      };
      const user: any = {
        id: 'u1',
        language: 'en',
        preferredInterpretationStyle: style,
      };
      const em = makeEm(turn, user, { id: 'w1', contentLocked: false });
      const vedic = {
        compatibilityNarrative: jest
          .fn()
          .mockReturnValue(
            narrativeStream([{ kind: 'text_delta', event: { content: 'Hi' } }]),
          ),
      };

      await build(em, vedic).handle({ turnId: 't1' });

      expect(vedic.compatibilityNarrative).toHaveBeenCalledWith(
        expect.objectContaining({ personaId: expectedPersonaId }),
      );
    },
  );

  it('falls back to digital-soulmate when the interpretation style is unmapped/missing', async () => {
    const turn: any = {
      id: 't1',
      userId: 'u1',
      walletId: 'w1',
      status: SynastryTurnStatus.PENDING,
      compatibilityId: 'comp-1',
      astrologyMode: 'vedic',
    };
    // No preferredInterpretationStyle set (e.g. user not found / not yet onboarded).
    const user: any = { id: 'u1', language: 'en' };
    const em = makeEm(turn, user, { id: 'w1', contentLocked: false });
    const vedic = {
      compatibilityNarrative: jest
        .fn()
        .mockReturnValue(
          narrativeStream([{ kind: 'text_delta', event: { content: 'Hi' } }]),
        ),
    };

    await build(em, vedic).handle({ turnId: 't1' });

    expect(vedic.compatibilityNarrative).toHaveBeenCalledWith(
      expect.objectContaining({ personaId: 'digital-soulmate' }),
    );
  });

  it("clamps a Free-tier user's length preference to BRIEF at generate-time (HIGH-11 mirror)", async () => {
    const turn: any = {
      id: 't1',
      userId: 'u1',
      walletId: 'w1',
      status: SynastryTurnStatus.PENDING,
      compatibilityId: 'comp-1',
      astrologyMode: 'vedic',
    };
    const user: any = {
      id: 'u1',
      language: 'en',
      preferredInterpretationLength: InterpretationLength.DEEP,
    };
    wallet.isPremiumTier.mockResolvedValue(false);
    const em = makeEm(turn, user, { id: 'w1', contentLocked: false });
    const vedic = {
      compatibilityNarrative: jest
        .fn()
        .mockReturnValue(
          narrativeStream([{ kind: 'text_delta', event: { content: 'Hi' } }]),
        ),
    };

    await build(em, vedic).handle({ turnId: 't1' });

    expect(wallet.isPremiumTier).toHaveBeenCalledWith('u1');
    expect(turn.interpretationLength).toBe(InterpretationLength.BRIEF);
    // The length is recorded but never sent — the SDK has no field for it.
    expect(vedic.compatibilityNarrative.mock.calls[0][0]).not.toHaveProperty(
      'responseLength',
    );
  });

  it('a Pro user keeps their requested length preference', async () => {
    const turn: any = {
      id: 't1',
      userId: 'u1',
      walletId: 'w1',
      status: SynastryTurnStatus.PENDING,
      compatibilityId: 'comp-1',
      astrologyMode: 'vedic',
    };
    const user: any = {
      id: 'u1',
      language: 'en',
      preferredInterpretationLength: InterpretationLength.DEEP,
    };
    wallet.isPremiumTier.mockResolvedValue(true);
    const em = makeEm(turn, user, { id: 'w1', contentLocked: false });
    const vedic = {
      compatibilityNarrative: jest
        .fn()
        .mockReturnValue(
          narrativeStream([{ kind: 'text_delta', event: { content: 'Hi' } }]),
        ),
    };

    await build(em, vedic).handle({ turnId: 't1' });

    expect(turn.interpretationLength).toBe(InterpretationLength.DEEP);
  });

  it('success after a Pro entitlement drop persists the answer as locked', async () => {
    const turn: any = {
      id: 't1',
      userId: 'u1',
      walletId: 'w1',
      status: SynastryTurnStatus.PENDING,
      compatibilityId: 'comp-1',
      astrologyMode: 'vedic',
    };
    const user: any = { id: 'u1', language: 'en' };
    const vedic = {
      compatibilityNarrative: jest
        .fn()
        .mockReturnValue(
          narrativeStream([
            { kind: 'text_delta', event: { content: 'Hello' } },
          ]),
        ),
    };
    const synastryWallet = { id: 'w1', contentLocked: true };
    const em = makeEm(turn, user, synastryWallet);

    await build(em, vedic).handle({ turnId: 't1' });

    expect(turn.resultText).toBe('Hello');
    expect(turn.contentLocked).toBe(true);
    expect(turn.status).toBe(SynastryTurnStatus.ANSWERED_SEALED);
  });

  it('success for a Free wallet without a drop keeps the sealed turn unlocked', async () => {
    const turn: any = {
      id: 't1',
      userId: 'u1',
      walletId: 'w1',
      status: SynastryTurnStatus.PENDING,
      compatibilityId: 'comp-1',
      astrologyMode: 'vedic',
    };
    const em = makeEm(
      turn,
      { id: 'u1', language: 'en' },
      { id: 'w1', contentLocked: false },
    );
    const vedic = {
      compatibilityNarrative: jest
        .fn()
        .mockReturnValue(
          narrativeStream([
            { kind: 'text_delta', event: { content: 'Hello' } },
          ]),
        ),
    };

    await build(em, vedic).handle({ turnId: 't1' });

    expect(turn.status).toBe(SynastryTurnStatus.ANSWERED_SEALED);
    expect(turn.contentLocked).toBe(false);
  });

  it('failure: narrative error refunds the pool, records outbox, returns (no throw)', async () => {
    const turn: any = {
      id: 't1',
      userId: 'u1',
      status: SynastryTurnStatus.PENDING,
      compatibilityId: 'comp-1',
      astrologyMode: 'vedic',
    };
    const user: any = { id: 'u1', language: 'en' };
    const em = makeEm(turn, user);
    const vedic = {
      compatibilityNarrative: jest
        .fn()
        .mockReturnValue(
          narrativeStream([
            { kind: 'error', event: { code: 'X', message: 'boom' } },
          ]),
        ),
    };

    await expect(
      build(em, vedic).handle({ turnId: 't1' }),
    ).resolves.toBeUndefined();

    expect(wallet.refundInTransaction).toHaveBeenCalledWith(em, turn);
    expect(outbox.enqueue).toHaveBeenCalled();
    const [, typeArg, payloadArg] = outbox.enqueue.mock.calls[0];
    expect(typeArg).toBe('synastry-reply-failed');
    expect(payloadArg).toEqual({
      turnId: 't1',
      userId: 'u1',
      refundApplied: true,
    });
    expect(notifications.recordIntent).not.toHaveBeenCalled();
  });

  it('carries an unapplied refund outcome in the failure transaction', async () => {
    const turn = {
      id: 't1',
      userId: 'u1',
      status: SynastryTurnStatus.PENDING,
      compatibilityId: 'comp-1',
      astrologyMode: 'vedic',
    };
    const em = makeEm(turn, { id: 'u1', language: 'en' });
    wallet.refundInTransaction.mockImplementation(async (_tx, current) => {
      current.status = SynastryTurnStatus.FAILED;
      return false;
    });
    const vedic = {
      compatibilityNarrative: jest
        .fn()
        .mockReturnValue(
          narrativeStream([{ kind: 'error', event: { code: 'X' } }]),
        ),
    };
    await build(em, vedic).handle({ turnId: 't1' });
    expect(outbox.enqueue).toHaveBeenCalledWith(
      em,
      'synastry-reply-failed',
      { turnId: 't1', userId: 'u1', refundApplied: false },
      'u1',
    );
    expect(turn.status).toBe(SynastryTurnStatus.FAILED);
  });

  it('rejects an outbox write failure through the mocked transaction boundary', async () => {
    const turn = {
      id: 't1',
      userId: 'u1',
      status: SynastryTurnStatus.PENDING,
      compatibilityId: 'comp-1',
      astrologyMode: 'vedic',
    };
    const em = makeEm(turn, { id: 'u1', language: 'en' });
    em.transactional.mockImplementation(async (work) => {
      const before = { ...turn };
      try {
        return await work(em);
      } catch (error) {
        for (const key of Object.keys(turn)) delete turn[key];
        Object.assign(turn, before);
        throw error;
      }
    });
    outbox.enqueue.mockImplementation(() => {
      throw new Error('outbox unavailable');
    });
    const vedic = {
      compatibilityNarrative: jest
        .fn()
        .mockReturnValue(
          narrativeStream([{ kind: 'error', event: { code: 'X' } }]),
        ),
    };
    await expect(build(em, vedic).handle({ turnId: 't1' })).rejects.toThrow(
      'outbox unavailable',
    );
    expect(turn.status).toBe(SynastryTurnStatus.PENDING);
    expect(outbox.enqueue.mock.calls[0][0]).toBe(em);
  });

  it('idempotent: a non-pending turn is skipped (no narrative, no notify, no refund)', async () => {
    const turn: any = {
      id: 't1',
      userId: 'u1',
      status: SynastryTurnStatus.ANSWERED_SEALED,
    };
    const em = makeEm(turn, null);
    const vedic = {
      compatibilityNarrative: jest.fn().mockReturnValue(narrativeStream([])),
    };

    await build(em, vedic).handle({ turnId: 't1' });

    expect(vedic.compatibilityNarrative).not.toHaveBeenCalled();
    expect(notifications.recordIntent).not.toHaveBeenCalled();
    expect(wallet.refund).not.toHaveBeenCalled();
  });

  it('missing turn returns without error', async () => {
    const em = makeEm(null, null);
    const vedic = {
      compatibilityNarrative: jest.fn().mockReturnValue(narrativeStream([])),
    };

    await expect(
      build(em, vedic).handle({ turnId: 'ghost' }),
    ).resolves.toBeUndefined();
    expect(vedic.compatibilityNarrative).not.toHaveBeenCalled();
    expect(logger.warn).toHaveBeenCalled();
  });

  describe('replayable stream frames', () => {
    const streamFrames = (em: any) =>
      em.create.mock.calls
        .filter(([entity]: any[]) => entity === SynastryStreamEvent)
        .map(([, data]: any[]) => data);

    it('persists coalesced text_delta frames and a terminal done frame', async () => {
      const turn: any = {
        id: 't1',
        userId: 'u1',
        walletId: 'w1',
        status: SynastryTurnStatus.PENDING,
        compatibilityId: 'comp-1',
        astrologyMode: 'vedic',
      };
      const em = makeEm(turn, { id: 'u1', language: 'en' }, { id: 'w1' });
      // Two chunks well past the coalescing floor, so each flushes on its own
      // and the sequence numbering is observable.
      const first = 'A'.repeat(SYNASTRY_STREAM_CHUNK_MIN_CHARS + 5);
      const second = 'B'.repeat(SYNASTRY_STREAM_CHUNK_MIN_CHARS + 5);
      const vedic = {
        compatibilityNarrative: jest.fn().mockReturnValue(
          narrativeStream([
            { kind: 'text_delta', event: { content: first } },
            { kind: 'text_delta', event: { content: second } },
          ]),
        ),
      };

      await build(em, vedic).handle({ turnId: 't1' });

      const frames = streamFrames(em);
      expect(frames.map((f: any) => f.kind)).toEqual([
        'text_delta',
        'text_delta',
        'done',
      ]);
      expect(frames.map((f: any) => f.sequence)).toEqual([1, 2, 3]);
      expect(frames.every((f: any) => f.turnId === 't1')).toBe(true);
      // The frames reconstruct exactly the sealed narrative.
      expect(
        frames
          .filter((f: any) => f.kind === 'text_delta')
          .map((f: any) => f.content)
          .join(''),
      ).toBe(turn.resultText);
      // The terminal frame carries no reading content.
      expect(frames[2].content).toBeUndefined();
    });

    it('coalesces token-sized chunks into one frame', async () => {
      const turn: any = {
        id: 't1',
        userId: 'u1',
        walletId: 'w1',
        status: SynastryTurnStatus.PENDING,
        compatibilityId: 'comp-1',
        astrologyMode: 'vedic',
      };
      const em = makeEm(turn, { id: 'u1', language: 'en' }, { id: 'w1' });
      const vedic = {
        compatibilityNarrative: jest.fn().mockReturnValue(
          narrativeStream(
            Array.from({ length: 6 }, () => ({
              kind: 'text_delta',
              event: { content: 'tok ' },
            })),
          ),
        ),
      };

      await build(em, vedic).handle({ turnId: 't1' });

      const deltas = streamFrames(em).filter(
        (f: any) => f.kind === 'text_delta',
      );
      expect(deltas).toHaveLength(1);
      expect(deltas[0].content).toBe('tok '.repeat(6));
      expect(turn.resultText).toBe('tok '.repeat(6));
    });

    it('records an error frame when the narrative fails mid-stream', async () => {
      const turn: any = {
        id: 't1',
        userId: 'u1',
        walletId: 'w1',
        status: SynastryTurnStatus.PENDING,
        compatibilityId: 'comp-1',
        astrologyMode: 'vedic',
      };
      const em = makeEm(turn, { id: 'u1', language: 'en' }, { id: 'w1' });
      const vedic = {
        compatibilityNarrative: jest.fn().mockReturnValue(
          narrativeStream([
            { kind: 'text_delta', event: { content: 'x'.repeat(200) } },
            { kind: 'error', event: { message: 'upstream exploded' } },
          ]),
        ),
      };

      await build(em, vedic).handle({ turnId: 't1' });

      const frames = streamFrames(em);
      expect(frames.at(-1).kind).toBe('error');
      expect(frames.at(-1).content).toBeUndefined();
      expect(wallet.refundInTransaction).toHaveBeenCalled();
    });
  });
});
