// @ts-nocheck
import { jest } from '@jest/globals';
import { NotFoundException } from '@nestjs/common';
import { LockMode } from '@mikro-orm/postgresql';

import { AppException } from '@common/exceptions';
import { SynastryService } from '@/modules/synastry/services/synastry.service';
import { SynastryProfile } from '@/modules/synastry/entities/synastry-profile.entity';
import { SynastryTurn } from '@/modules/synastry/entities/synastry-turn.entity';
import {
  SynastryTurnStatus,
  SynastryAstrologyMode,
} from '@/modules/synastry/enums';
import { SYNASTRY_FREE_TURN_CAP } from '@/modules/synastry/constants';

function makeEm(overrides: Record<string, jest.Mock> = {}) {
  const em: any = {
    findOne: jest.fn().mockResolvedValue(null),
    find: jest.fn().mockResolvedValue([]),
    findAndCount: jest.fn().mockResolvedValue([[], 0]),
    create: jest.fn((_e: any, d: any) => ({ id: 't1', ...d })),
    persist: jest.fn(),
    flush: jest.fn().mockResolvedValue(undefined),
    remove: jest.fn(),
    ...overrides,
  };
  em.transactional ??= jest.fn(async (work: any) => work(em));
  return em;
}

const PROFILE = {
  id: 'p1',
  userId: 'u1',
  name: 'Anjali',
  birthDate: '1992-04-18',
  birthTime: '07:30:00',
  birthCity: 'Hanoi',
  timezone: 'Asia/Ho_Chi_Minh',
  latitude: 21.0285,
  longitude: 105.8542,
  gender: 'female',
  sexualOrientation: 'other',
};

describe('SynastryService', () => {
  let em: any;
  let identity: any;
  let vedic: any;
  let wallet: any;
  let jobDispatcher: any;
  let service: SynastryService;

  beforeEach(() => {
    jest.clearAllMocks();
    em = makeEm();
    identity = {
      getOrHeal: jest
        .fn()
        .mockResolvedValue({ customerId: 'c1', chartId: 'ch1' }),
    };
    vedic = {
      createCompatibility: jest
        .fn()
        .mockResolvedValue({ compatibilityId: 'comp-1' }),
      createChart: jest.fn().mockResolvedValue({ id: 'ch-b-1' }),
      getDashaTimeline: jest.fn().mockResolvedValue({
        windowPreset: '3y',
        granularity: 'month',
        anchorDate: '2026-08-22',
        from: '2026-01-01',
        to: '2028-12-31',
        points: [{ startDate: '2026-01-01' }],
      }),
    };
    wallet = {
      spend: jest
        .fn()
        .mockResolvedValue({ wallet: { id: 'w1' }, paidTurn: false }),
      isPremiumTier: jest.fn().mockResolvedValue(true),
      reserveProfileSlot: jest.fn().mockResolvedValue(undefined),
      ensureWallet: jest.fn().mockResolvedValue({ id: 'w1' }),
      refund: jest.fn(),
      refundSpend: jest.fn().mockResolvedValue(undefined),
    };
    jobDispatcher = { dispatch: jest.fn().mockResolvedValue(undefined) };
    service = new SynastryService(em, identity, vedic, wallet, jobDispatcher);
  });

  describe('sendTurn', () => {
    it.each(['female', 'other'])(
      'does not forward stored orientation for %s gender',
      async (gender) => {
        em.findOne.mockImplementation((entity) =>
          Promise.resolve(
            entity === SynastryProfile ? { ...PROFILE, gender } : null,
          ),
        );

        await service.sendTurn('u1', { profileId: 'p1' });

        expect(
          vedic.createCompatibility.mock.calls[0][0].partnerB,
        ).not.toHaveProperty('sexualOrientation');
        expect(vedic.createChart.mock.calls[0][0]).not.toHaveProperty(
          'sexualOrientation',
        );
      },
    );
    beforeEach(() => {
      em.findOne.mockImplementation((e: any) =>
        e === SynastryProfile
          ? Promise.resolve(PROFILE)
          : Promise.resolve(null),
      );
    });

    it('QUOTA-001 before any external call when the pool is empty', async () => {
      wallet.spend.mockRejectedValue(new AppException('QUOTA-001', 402));
      await expect(
        service.sendTurn('u1', { profileId: 'p1' }),
      ).rejects.toMatchObject({ code: 'QUOTA-001' });
      expect(vedic.createCompatibility).not.toHaveBeenCalled();
      expect(jobDispatcher.dispatch).not.toHaveBeenCalled();
    });

    it('AUTH-003 before any external call when content is locked', async () => {
      wallet.spend.mockRejectedValue(new AppException('AUTH-003', 401));
      await expect(
        service.sendTurn('u1', { profileId: 'p1' }),
      ).rejects.toMatchObject({ code: 'AUTH-003' });
      expect(vedic.createCompatibility).not.toHaveBeenCalled();
    });

    it('404 when the profile is not owned', async () => {
      em.findOne.mockImplementation((e: any) =>
        e === SynastryProfile ? Promise.resolve(null) : Promise.resolve(null),
      );
      await expect(
        service.sendTurn('u1', { profileId: 'p1' }),
      ).rejects.toBeInstanceOf(NotFoundException);
    });

    it('success: spends, computes compatibility, persists a pending turn, dispatches', async () => {
      const dto = {
        profileId: 'p1',
        relationshipIntent: 'love',
        astrologyMode: SynastryAstrologyMode.VEDIC,
        dashaWindowPreset: '3y',
        readingVoice: 'warm_friend',
      };
      const result = await service.sendTurn('u1', dto);

      expect(wallet.spend).toHaveBeenCalledWith('u1');
      expect(identity.getOrHeal).toHaveBeenCalledWith('u1');
      expect(vedic.createCompatibility).toHaveBeenCalledWith(
        expect.objectContaining({
          customerId: 'c1',
          partnerA: { chartId: 'ch1' },
          partnerB: expect.objectContaining({
            date: '1992-04-18',
            time: '07:30:00',
            place: 'Hanoi',
            latitude: 21.0285,
            longitude: 105.8542,
            timezone: 'Asia/Ho_Chi_Minh',
            gender: 'female',
          }),
          mode: 'vedic',
        }),
      );
      expect(em.create).toHaveBeenCalledWith(
        SynastryTurn,
        expect.objectContaining({
          userId: 'u1',
          profileId: 'p1',
          compatibilityId: 'comp-1',
          status: SynastryTurnStatus.PENDING,
          paidTurn: false,
        }),
        expect.anything(),
      );
      // HIGH-24: dispatched on the 'low' lane so this LLM-generation job
      // never head-of-line-blocks the 'notification' push job's 'normal' lane.
      expect(jobDispatcher.dispatch).toHaveBeenCalledWith(
        'synastry-reply',
        { turnId: 't1', readingVoice: 'warm_friend' },
        { lane: 'low' },
      );
      expect(result.status).toBe(SynastryTurnStatus.PENDING);
    });

    it('dispatch failure refunds the spent turn and drops the orphan', async () => {
      jobDispatcher.dispatch.mockRejectedValue(new Error('SQS down'));
      await expect(
        service.sendTurn('u1', { profileId: 'p1' }),
      ).rejects.toThrow();
      expect(wallet.spend).toHaveBeenCalled();
      // refund: credits the bucket the spend drew from
      expect(wallet.refundSpend).toHaveBeenCalledWith('u1', false);
      expect(em.remove).toHaveBeenCalled();
    });

    it('dispatch failure refunds the PAID bucket when the spend drew from it', async () => {
      wallet.spend.mockResolvedValue({ wallet: { id: 'w1' }, paidTurn: true });
      jobDispatcher.dispatch.mockRejectedValue(new Error('SQS down'));
      await expect(
        service.sendTurn('u1', { profileId: 'p1' }),
      ).rejects.toThrow();
      expect(wallet.refundSpend).toHaveBeenCalledWith('u1', true);
    });

    it('HIGH-20: refunds the spent turn when getOrHeal (chart resolution) fails', async () => {
      identity.getOrHeal.mockRejectedValue(new Error('chart resolution down'));

      await expect(service.sendTurn('u1', { profileId: 'p1' })).rejects.toThrow(
        'chart resolution down',
      );

      expect(wallet.spend).toHaveBeenCalledWith('u1');
      expect(wallet.refundSpend).toHaveBeenCalledWith('u1', false);
      // No turn was ever persisted for the failed attempt.
      expect(em.create).not.toHaveBeenCalled();
      expect(jobDispatcher.dispatch).not.toHaveBeenCalled();
    });

    it('captures the ashtaKoota result + best-effort dasha timeline and returns them', async () => {
      const ashtaKoota = {
        scores: Array.from({ length: 8 }, (_, i) => ({
          factor: `K${i}`,
          score: i + 1,
          maxScore: i + 1,
          detail: 'x',
        })),
        total: 36,
        maxTotal: 36,
      };
      vedic.createCompatibility.mockResolvedValue({
        compatibilityId: 'comp-1',
        result: {
          mode: 'vedic',
          ashtaKoota,
          synastry: {
            lagnaComparison: {},
            crossAspects: [],
            tightConjunctions: [],
          },
        },
      });

      const result = await service.sendTurn('u1', { profileId: 'p1' });

      // createChart (partner B) then getDashaTimeline were both called.
      expect(vedic.createChart).toHaveBeenCalledWith(
        expect.objectContaining({ customerId: 'c1', date: '1992-04-18' }),
      );
      expect(vedic.getDashaTimeline).toHaveBeenCalledWith(
        expect.objectContaining({
          partnerAChartId: 'ch1',
          partnerBChartId: 'ch-b-1',
          windowPreset: '3y',
        }),
      );
      // Persisted, but not returned while pending.
      expect(em.create).toHaveBeenCalledWith(
        SynastryTurn,
        expect.objectContaining({
          compatibilityId: 'comp-1',
          result: expect.objectContaining({ ashtaKoota }),
        }),
        expect.anything(),
      );
      const persisted = em.create.mock.calls.at(-1)[1];
      expect(persisted.result.ashtaKoota.scores).toHaveLength(8);
      expect(persisted.result.ashtaKoota.maxTotal).toBe(36);
      expect(persisted.dashaTimeline).toBeDefined();
      expect(result.result).toBeUndefined();
      expect(result.dashaTimeline).toBeUndefined();
    });

    it('returns metadata only while the turn is pending', async () => {
      vedic.createCompatibility.mockResolvedValue({
        compatibilityId: 'comp-1',
        result: { ashtaKoota: { total: 36 } },
      });
      const result = await service.sendTurn('u1', { profileId: 'p1' });

      expect(result.status).toBe(SynastryTurnStatus.PENDING);
      expect(result.result).toBeUndefined();
      expect(result.dashaTimeline).toBeUndefined();
      expect(result.resultText).toBeUndefined();
    });

    it('persists the selected relationship intent, current astrology mode, and reading range', async () => {
      await service.sendTurn('u1', {
        profileId: 'p1',
        relationshipIntent: 'love',
        astrologyMode: 'western',
        dashaWindowPreset: '7y',
      });

      expect(vedic.createCompatibility).toHaveBeenCalledWith(
        expect.objectContaining({ mode: 'western' }),
      );
      expect(vedic.getDashaTimeline).toHaveBeenCalledWith(
        expect.objectContaining({ windowPreset: '7y', mode: 'western' }),
      );
      expect(em.create).toHaveBeenCalledWith(
        SynastryTurn,
        expect.objectContaining({
          relationshipIntent: 'love',
          astrologyMode: 'western',
          dashaWindowPreset: '7y',
        }),
        expect.anything(),
      );
    });

    it.each(['vi', 'en'])(
      'forwards the resolved %s language to the compatibility timeline',
      async (language) => {
        await service.sendTurn(
          'u1',
          { profileId: 'p1', astrologyMode: 'vedic' },
          language,
        );

        expect(vedic.getDashaTimeline).toHaveBeenCalledWith(
          expect.objectContaining({ language, mode: 'vedic' }),
        );
      },
    );

    it('defaults the timeline language to English for callers without a locale', async () => {
      await service.sendTurn('u1', { profileId: 'p1' });

      expect(vedic.getDashaTimeline).toHaveBeenCalledWith(
        expect.objectContaining({ language: 'en' }),
      );
    });

    it('persists upstream timeline meanings while keeping the pending turn private', async () => {
      const timeline = {
        points: [
          {
            score: 80,
            meaning: 'Hai bạn dễ nói rõ mong muốn và quan tâm đến nhau.',
          },
        ],
      };
      vedic.getDashaTimeline.mockResolvedValue(timeline);

      const result = await service.sendTurn('u1', { profileId: 'p1' }, 'vi');

      expect(em.create).toHaveBeenCalledWith(
        SynastryTurn,
        expect.objectContaining({ dashaTimeline: timeline }),
        expect.anything(),
      );
      expect(result.dashaTimeline).toBeUndefined();
    });

    it('keeps the turn valid when dasha timeline fails (best-effort)', async () => {
      vedic.getDashaTimeline.mockRejectedValue(new Error('dasha down'));
      const result = await service.sendTurn('u1', { profileId: 'p1' });
      // Turn still created and dispatched despite the dasha failure.
      expect(em.create).toHaveBeenCalled();
      expect(jobDispatcher.dispatch).toHaveBeenCalled();
      expect(result.dashaTimeline).toBeUndefined();
    });

    it('returns the partner existing matching turn without spending again', async () => {
      const existing = {
        id: 't-existing',
        userId: 'u1',
        profileId: 'p1',
        relationshipIntent: 'love',
        astrologyMode: SynastryAstrologyMode.WESTERN,
        dashaWindowPreset: '3y',
        status: SynastryTurnStatus.ANSWERED_SEALED,
        resultText: 'secret',
        dashaTimeline: { points: [{ meaning: 'Saved English explanation.' }] },
        createdAt: new Date(),
      };
      em.findOne.mockImplementation((e: any) =>
        Promise.resolve(e === SynastryProfile ? PROFILE : existing),
      );

      const result = await service.sendTurn(
        'u1',
        { profileId: 'p1', relationshipIntent: 'love' },
        'vi',
      );

      expect(result.id).toBe('t-existing');
      expect(wallet.spend).not.toHaveBeenCalled();
      expect(vedic.createCompatibility).not.toHaveBeenCalled();
      expect(vedic.getDashaTimeline).not.toHaveBeenCalled();
      expect(jobDispatcher.dispatch).not.toHaveBeenCalled();
      expect(em.create).not.toHaveBeenCalled();
      // Reuse must not widen access: content stays hidden until openTurn.
      expect(result.resultText).toBeUndefined();
      expect(result.dashaTimeline).toBeUndefined();
    });

    it('excludes a failed turn from reuse and computes a new one', async () => {
      em.findOne.mockImplementation((e: any) =>
        Promise.resolve(e === SynastryProfile ? PROFILE : null),
      );

      await service.sendTurn('u1', {
        profileId: 'p1',
        relationshipIntent: 'love',
      });

      expect(em.findOne).toHaveBeenCalledWith(
        SynastryTurn,
        expect.objectContaining({
          userId: 'u1',
          profileId: 'p1',
          relationshipIntent: 'love',
          status: { $ne: SynastryTurnStatus.FAILED },
        }),
        expect.objectContaining({ orderBy: { createdAt: 'desc' } }),
      );
      expect(wallet.spend).toHaveBeenCalledWith('u1');
      expect(jobDispatcher.dispatch).toHaveBeenCalled();
    });

    it('a different request shape against the same partner spends a new turn', async () => {
      em.findOne.mockImplementation((e: any, where: any) => {
        if (e === SynastryProfile) return Promise.resolve(PROFILE);
        // Only the 3y/western/love pairing exists.
        const matches =
          where.relationshipIntent === 'love' &&
          where.astrologyMode === SynastryAstrologyMode.WESTERN &&
          where.dashaWindowPreset === '3y';
        return Promise.resolve(matches ? { id: 't-existing' } : null);
      });

      await service.sendTurn('u1', {
        profileId: 'p1',
        relationshipIntent: 'friendship',
      });

      expect(wallet.spend).toHaveBeenCalledWith('u1');
      expect(vedic.createCompatibility).toHaveBeenCalled();
    });

    it('persists paidTurn: true when spend() drew from the paid bucket', async () => {
      wallet.spend.mockResolvedValue({ wallet: { id: 'w1' }, paidTurn: true });

      await service.sendTurn('u1', { profileId: 'p1' });

      expect(em.create).toHaveBeenCalledWith(
        SynastryTurn,
        expect.objectContaining({ paidTurn: true }),
        expect.anything(),
      );
    });
  });

  describe('createProfile', () => {
    it('persists and returns an other-gender profile without orientation', async () => {
      const { id, userId, sexualOrientation, ...dto } = PROFILE;
      dto.gender = 'other';

      const result = await service.createProfile('u1', dto);

      expect(em.create.mock.calls[0][1]).not.toHaveProperty(
        'sexualOrientation',
      );
      expect(result).not.toHaveProperty('sexualOrientation');
      expect(result.gender).toBe('other');
    });
    it('QUOTA-001 when the saved-profile cap is reached', async () => {
      wallet.reserveProfileSlot.mockRejectedValue(
        new AppException('QUOTA-001', 402),
      );
      await expect(
        service.createProfile('u1', {
          name: 'A',
          birthDate: '1990-01-01',
          birthTime: '08:00:00',
          birthCity: 'X',
          timezone: 'UTC',
          latitude: 21.0285,
          longitude: 105.8542,
          gender: 'female',
        } as any),
      ).rejects.toMatchObject({ code: 'QUOTA-001' });
    });

    it('success: creates a profile and bumps the pool', async () => {
      const dto: any = {
        name: 'A',
        birthDate: '1990-01-01',
        birthTime: '08:00:00',
        birthCity: 'X',
        timezone: 'UTC',
        latitude: 21.0285,
        longitude: 105.8542,
        gender: 'female',
      };
      const result = await service.createProfile('u1', dto);
      expect(wallet.reserveProfileSlot).toHaveBeenCalledWith('u1');
      expect(em.create).toHaveBeenCalledWith(
        SynastryProfile,
        expect.anything(),
        expect.anything(),
      );
      expect(result.name).toBe('A');
    });

    it('defaults astrologyMode to western when the caller omits it', async () => {
      const dto: any = {
        name: 'A',
        birthDate: '1990-01-01',
        birthTime: '08:00:00',
        birthCity: 'X',
        timezone: 'UTC',
        latitude: 21.0285,
        longitude: 105.8542,
        gender: 'female',
      };
      const result = await service.createProfile('u1', dto);
      expect(em.create).toHaveBeenCalledWith(
        SynastryProfile,
        expect.objectContaining({
          astrologyMode: SynastryAstrologyMode.WESTERN,
        }),
        expect.anything(),
      );
      expect(result.astrologyMode).toBe(SynastryAstrologyMode.WESTERN);
    });

    it('persists and returns an explicit vedic astrologyMode', async () => {
      const dto: any = {
        name: 'A',
        birthDate: '1990-01-01',
        birthTime: '08:00:00',
        birthCity: 'X',
        timezone: 'UTC',
        latitude: 21.0285,
        longitude: 105.8542,
        gender: 'female',
        astrologyMode: SynastryAstrologyMode.VEDIC,
      };
      const result = await service.createProfile('u1', dto);
      expect(em.create).toHaveBeenCalledWith(
        SynastryProfile,
        expect.objectContaining({
          astrologyMode: SynastryAstrologyMode.VEDIC,
        }),
        expect.anything(),
      );
      expect(result.astrologyMode).toBe(SynastryAstrologyMode.VEDIC);
    });

    it('never calls core-vedic — creating a profile is pure persistence', async () => {
      const dto: any = {
        name: 'A',
        birthDate: '1990-01-01',
        birthTime: '08:00:00',
        birthCity: 'X',
        timezone: 'UTC',
        latitude: 21.0285,
        longitude: 105.8542,
        gender: 'female',
        astrologyMode: SynastryAstrologyMode.VEDIC,
      };
      await service.createProfile('u1', dto);
      expect(vedic.createCompatibility).not.toHaveBeenCalled();
      expect(vedic.createChart).not.toHaveBeenCalled();
    });
  });

  describe('getProfiles', () => {
    // `astrologyMode` is captured on POST and echoed back per profile; the
    // list is deliberately never filtered by it, so a caller always sees
    // every saved partner regardless of the mode it was created under.
    it('lists every profile the user owns, never filtered by mode', async () => {
      await service.getProfiles('u1');
      expect(em.find).toHaveBeenCalledWith(
        SynastryProfile,
        { userId: 'u1' },
        expect.anything(),
      );
    });
  });

  describe('getTurn', () => {
    it('returns one owned turn without opening it', async () => {
      em.findOne.mockResolvedValue({
        id: 't1',
        userId: 'u1',
        status: SynastryTurnStatus.PENDING,
      });
      const result = await service.getTurn('u1', 't1');
      expect(em.findOne).toHaveBeenCalledWith(SynastryTurn, {
        id: 't1',
        userId: 'u1',
      });
      expect(result.id).toBe('t1');
      expect(result.status).toBe(SynastryTurnStatus.PENDING);
      expect(em.flush).not.toHaveBeenCalled();
    });

    it('never reveals a sealed narrative — polling must not bypass the envelope', async () => {
      em.findOne.mockResolvedValue({
        id: 't1',
        userId: 'u1',
        status: SynastryTurnStatus.ANSWERED_SEALED,
        resultText: 'SECRET paid narrative',
        result: { mode: 'vedic' },
        dashaTimeline: { windowPreset: '3y' },
      });
      const result = await service.getTurn('u1', 't1');
      expect(result.status).toBe(SynastryTurnStatus.ANSWERED_SEALED);
      expect(result.resultText).toBeUndefined();
      expect(result.result).toBeUndefined();
      expect(result.dashaTimeline).toBeUndefined();
      expect(result.envelopeOpenedAt).toBeUndefined();
    });

    it('rejects a turn owned by someone else', async () => {
      em.findOne.mockResolvedValue(null);
      await expect(service.getTurn('u1', 't1')).rejects.toBeInstanceOf(
        NotFoundException,
      );
    });
  });

  describe('openTurn', () => {
    const sealedTurn = (text: string) => ({
      id: 't1',
      userId: 'u1',
      status: SynastryTurnStatus.ANSWERED_SEALED,
      resultText: text,
    });

    it('free tier: records an opening and returns the full reading', async () => {
      wallet.isPremiumTier.mockResolvedValue(false);
      const narrative =
        '## Part one\n' +
        'A'.repeat(50) +
        '\n\n## Part two\n' +
        'B'.repeat(50) +
        '\n\n## Part three\n' +
        'C'.repeat(50);
      em.findOne.mockImplementation((e: any) =>
        e === SynastryTurn
          ? Promise.resolve(sealedTurn(narrative))
          : Promise.resolve(null),
      );
      const result = await service.openTurn('u1', 't1');
      expect(result.status).toBe(SynastryTurnStatus.ANSWERED_OPENED);
      expect(result.contentAccess).toBe('full');
      expect(result.envelopeOpenedAt).toBeDefined();
      expect(result.resultText).toBe(narrative);
      expect(wallet.isPremiumTier).not.toHaveBeenCalled();
    });

    it('paid tier: reveals the full text and marks opened', async () => {
      wallet.isPremiumTier.mockResolvedValue(true);
      em.findOne.mockImplementation((e: any) =>
        e === SynastryTurn
          ? Promise.resolve(sealedTurn('full answer'))
          : Promise.resolve(null),
      );
      const result = await service.openTurn('u1', 't1');
      expect(result.status).toBe(SynastryTurnStatus.ANSWERED_OPENED);
      expect(result.contentAccess).toBe('full');
      expect(result.resultText).toBe('full answer');
    });

    it('locks the sealed-to-opened transition and preserves the first opening timestamp', async () => {
      const firstOpenedAt = new Date('2026-08-22T10:00:00.000Z');
      const initial = sealedTurn('full answer');
      const locked = {
        ...initial,
        status: SynastryTurnStatus.ANSWERED_OPENED,
        envelopeOpenedAt: firstOpenedAt,
      };
      em.findOne.mockImplementation((e: any) =>
        e === SynastryTurn ? Promise.resolve(initial) : Promise.resolve(null),
      );
      const lockedFindOne = jest.fn().mockResolvedValue(locked);
      em.transactional.mockImplementation(async (work: any) =>
        work({
          findOne: lockedFindOne,
          flush: jest.fn().mockResolvedValue(undefined),
        }),
      );

      const result = await service.openTurn('u1', 't1');

      expect(em.transactional).toHaveBeenCalled();
      expect(lockedFindOne).toHaveBeenCalledWith(
        SynastryTurn,
        { id: 't1', userId: 'u1' },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      );
      expect(result.envelopeOpenedAt).toBe(firstOpenedAt);
    });

    it('never reveals a locked historical reading', async () => {
      wallet.isPremiumTier.mockResolvedValue(true);
      em.findOne.mockImplementation((e: any) =>
        e === SynastryTurn
          ? Promise.resolve({
              ...sealedTurn('private answer'),
              status: SynastryTurnStatus.ANSWERED_OPENED,
              contentLocked: true,
              result: { ashtaKoota: { total: 30 } },
              dashaTimeline: { points: [{ score: 80 }] },
            })
          : Promise.resolve(null),
      );

      const result = await service.openTurn('u1', 't1');

      expect(result.contentAccess).toBe('locked');
      expect(result.resultText).toBeUndefined();
      expect(result.result).toBeUndefined();
      expect(result.dashaTimeline).toBeUndefined();
    });

    it('404 when the turn is not owned', async () => {
      em.findOne.mockResolvedValue(null);
      await expect(service.openTurn('u1', 't1')).rejects.toBeInstanceOf(
        NotFoundException,
      );
    });
  });

  describe('sendTurn base allowance (B1 regression)', () => {
    beforeEach(() => {
      em.findOne.mockImplementation((e: any) =>
        e === SynastryProfile
          ? Promise.resolve(PROFILE)
          : Promise.resolve(null),
      );
      // Fresh free user → base of exactly 1 turn; spend decrements, then QUOTA-001.
      let remaining = SYNASTRY_FREE_TURN_CAP;
      wallet.spend = jest.fn(async () => {
        if (remaining <= 0) {
          throw new AppException('QUOTA-001', 402);
        }
        remaining -= 1;
        return { wallet: { id: 'w1' }, paidTurn: false };
      });
    });

    it('succeeds for a fresh free user (exactly 1 turn)', async () => {
      const result = await service.sendTurn('u1', { profileId: 'p1' });
      expect(result.status).toBe(SynastryTurnStatus.PENDING);
      expect(wallet.spend).toHaveBeenCalledWith('u1');
    });

    it('fails with QUOTA-001 once the single free turn is exhausted', async () => {
      await service.sendTurn('u1', { profileId: 'p1' });
      await expect(
        service.sendTurn('u1', { profileId: 'p1' }),
      ).rejects.toMatchObject({ code: 'QUOTA-001' });
      expect(vedic.createCompatibility).toHaveBeenCalledTimes(1);
    });
  });

  describe('getTurns hides resultText for sealed turns (B2)', () => {
    const sealed = {
      id: 't1',
      userId: 'u1',
      profileId: 'p1',
      relationshipIntent: 'love',
      astrologyMode: 'vedic',
      dashaWindowPreset: '3y',
      status: SynastryTurnStatus.ANSWERED_SEALED,
      resultText: 'secret full answer for the sealed turn',
      createdAt: new Date('2024-01-01'),
    };
    const opened = {
      id: 't2',
      userId: 'u1',
      profileId: 'p1',
      relationshipIntent: 'love',
      astrologyMode: 'vedic',
      dashaWindowPreset: '3y',
      status: SynastryTurnStatus.ANSWERED_OPENED,
      resultText: 'revealed answer',
      createdAt: new Date('2024-01-02'),
    };

    it('omits resultText for an answered_sealed turn but keeps it for opened ones', async () => {
      em.findAndCount.mockResolvedValue([[sealed, opened], 2]);
      const page = { page: 1, limit: 20, offset: 0 } as any;
      const result = await service.getTurns('u1', page);
      const sealedDto = result.data.find((d) => d.id === 't1');
      const openedDto = result.data.find((d) => d.id === 't2');
      expect(sealedDto!.resultText).toBeUndefined();
      expect(sealedDto!.result).toBeUndefined();
      expect(sealedDto!.dashaTimeline).toBeUndefined();
      expect(openedDto!.resultText).toBe('revealed answer');
    });

    it('exposes an opened reading through the list endpoint', async () => {
      em.findAndCount.mockResolvedValue([[opened], 1]);

      const result = await service.getTurns('u1', {
        page: 1,
        limit: 20,
        offset: 0,
      });

      expect(result.data[0].contentAccess).toBe('full');
      expect(result.data[0].resultText).toBe('revealed answer');
    });

    it('redacts content for pending, failed, and locked historical turns', async () => {
      wallet.isPremiumTier.mockResolvedValue(true);
      const protectedContent = {
        resultText: 'private answer',
        result: { ashtaKoota: { total: 30 } },
        dashaTimeline: { points: [{ score: 80 }] },
      };
      const turns = [
        { ...sealed, id: 'pending', status: SynastryTurnStatus.PENDING },
        { ...sealed, id: 'failed', status: SynastryTurnStatus.FAILED },
        {
          ...sealed,
          id: 'locked',
          status: SynastryTurnStatus.ANSWERED_LOCKED,
          contentLocked: true,
        },
      ].map((turn) => ({ ...turn, ...protectedContent }));
      em.findAndCount.mockResolvedValue([turns, turns.length]);

      const result = await service.getTurns('u1', {
        page: 1,
        limit: 20,
        offset: 0,
      });

      for (const turn of result.data) {
        expect(turn.resultText).toBeUndefined();
        expect(turn.result).toBeUndefined();
        expect(turn.dashaTimeline).toBeUndefined();
      }
    });

    // The mobile saved-partner list pairs each partner with their own newest
    // reading by walking these pages in order, so the contract commits to this
    // ordering: reversing it silently mispairs that list.
    it('lists the whole history newest first', async () => {
      em.findAndCount.mockResolvedValue([[opened, sealed], 2]);

      await service.getTurns('u1', { page: 1, limit: 20, offset: 0 });

      const [, , options] = em.findAndCount.mock.calls[0];
      expect(options.orderBy).toEqual({ createdAt: 'DESC', id: 'ASC' });
    });
  });
});
