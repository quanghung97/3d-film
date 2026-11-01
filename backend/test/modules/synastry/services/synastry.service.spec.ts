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
    getConnection: () => ({ execute: async () => [] }),
    getTransactionContext: () => ({}),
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
  let wallet: any;
  let outbox: any;
  let service: SynastryService;

  beforeEach(() => {
    jest.clearAllMocks();
    em = makeEm();
    wallet = {
      spendInTransaction: jest
        .fn()
        .mockResolvedValue({ wallet: { id: 'w1' }, paidTurn: false }),
      isPremiumTier: jest.fn().mockResolvedValue(true),
      reserveProfileSlot: jest.fn().mockResolvedValue(undefined),
      ensureWallet: jest.fn().mockResolvedValue({ id: 'w1' }),
      refund: jest.fn(),
      refundSpend: jest.fn().mockResolvedValue(undefined),
    };
    outbox = { enqueue: jest.fn() };
    service = new SynastryService(em, wallet, outbox);
  });

  describe('sendTurn', () => {
    beforeEach(() => {
      em.findOne.mockImplementation(async (entity) =>
        entity === SynastryProfile ? PROFILE : null,
      );
    });
    it.each([
      ['QUOTA-001', 402],
      ['AUTH-003', 401],
    ])(
      'gates %s before a reservation or durable command',
      async (code, status) => {
        wallet.spendInTransaction.mockRejectedValue(
          new AppException(code, status),
        );
        await expect(
          service.sendTurn('u1', { profileId: 'p1' }),
        ).rejects.toMatchObject({ code });
        expect(em.persist).not.toHaveBeenCalled();
        expect(outbox.enqueue).not.toHaveBeenCalled();
      },
    );
    it('rejects a profile the user does not own', async () => {
      em.findOne.mockResolvedValue(null);
      await expect(
        service.sendTurn('u1', { profileId: 'p1' }),
      ).rejects.toBeInstanceOf(NotFoundException);
    });
    it('persists a charged reservation and snapshots shape, voice and locale for recovery', async () => {
      wallet.spendInTransaction.mockResolvedValue({
        wallet: { id: 'w1' },
        paidTurn: true,
      });
      const result = await service.sendTurn(
        'u1',
        {
          profileId: 'p1',
          relationshipIntent: 'love',
          astrologyMode: 'vedic',
          dashaWindowPreset: '7y',
          readingVoice: 'warm_friend',
        },
        'vi',
      );
      expect(wallet.spendInTransaction).toHaveBeenCalledWith(em, 'u1');
      expect(em.persist).toHaveBeenCalledWith(
        expect.objectContaining({
          userId: 'u1',
          profileId: 'p1',
          walletId: 'w1',
          compatibilityId: '',
          astrologyMode: 'vedic',
          dashaWindowPreset: '7y',
          paidTurn: true,
        }),
      );
      expect(outbox.enqueue).toHaveBeenCalledWith(
        em,
        'synastry-reply',
        {
          turnId: 't1',
          userId: 'u1',
          readingVoice: 'warm_friend',
          language: 'vi',
        },
        'u1',
      );
      expect(result.status).toBe('pending');
      expect(result.result).toBeUndefined();
    });
    it('reuses an existing matching turn without another charge or command', async () => {
      em.findOne.mockImplementation(async (entity) =>
        entity === SynastryProfile
          ? PROFILE
          : { id: 'existing', status: 'answered_opened', resultText: 'hidden' },
      );
      const result = await service.sendTurn('u1', {
        profileId: 'p1',
        relationshipIntent: 'love',
      });
      expect(result.id).toBe('existing');
      expect(result.resultText).toBeUndefined();
      expect(wallet.spendInTransaction).not.toHaveBeenCalled();
      expect(outbox.enqueue).not.toHaveBeenCalled();
    });
    it('excludes failed turns and uses a deterministic matching order', async () => {
      await service.sendTurn('u1', {
        profileId: 'p1',
        relationshipIntent: 'love',
      });
      expect(em.findOne).toHaveBeenCalledWith(
        SynastryTurn,
        expect.objectContaining({
          status: { $ne: 'failed' },
          relationshipIntent: 'love',
          astrologyMode: 'western',
          dashaWindowPreset: '3y',
        }),
        expect.objectContaining({
          orderBy: { createdAt: 'desc', id: 'desc' },
          refresh: true,
        }),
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

    it('creating a profile records no reply command', async () => {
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
      expect(outbox.enqueue).not.toHaveBeenCalled();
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
      expect(em.findOne).toHaveBeenCalledWith(
        SynastryTurn,
        {
          id: 't1',
          userId: 'u1',
        },
        expect.objectContaining({
          fields: expect.arrayContaining(['id', 'status']),
        }),
      );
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
      expect(result.contentAccess).toBe('preview');
      expect(result.envelopeOpenedAt).toBeDefined();
      expect(result.resultText).toBeUndefined();
      expect(wallet.isPremiumTier).toHaveBeenCalledWith('u1');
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
      wallet.spendInTransaction = jest.fn(async () => {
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
      expect(wallet.spendInTransaction).toHaveBeenCalledWith(em, 'u1');
    });

    it('fails with QUOTA-001 once the single free turn is exhausted', async () => {
      await service.sendTurn('u1', { profileId: 'p1' });
      await expect(
        service.sendTurn('u1', {
          profileId: 'p1',
          relationshipIntent: 'friendship',
        }),
      ).rejects.toMatchObject({ code: 'QUOTA-001' });
      expect(outbox.enqueue).toHaveBeenCalledTimes(1);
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
