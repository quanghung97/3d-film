// @ts-nocheck
import { jest } from '@jest/globals';
import { UniqueConstraintViolationException } from '@mikro-orm/core';

import { AppException } from '@common/exceptions';
import { SynastryWalletService } from '@/modules/synastry/services/synastry-wallet.service';
import { SynastryWallet } from '@/modules/synastry/entities/synastry-wallet.entity';
import { SynastryProfile } from '@/modules/synastry/entities/synastry-profile.entity';
import { SynastryTurn } from '@/modules/synastry/entities/synastry-turn.entity';
import {
  SynastryTurnStatus,
  SynastryProfileStatus,
} from '@/modules/synastry/enums';
import {
  SYNASTRY_FREE_TURN_CAP,
  SYNASTRY_PAID_TURN_CAP,
  SYNASTRY_FREE_PROFILE_CAP,
  SYNASTRY_PAID_PROFILE_CAP,
  SYNASTRY_YEARLY_TOPUP,
} from '@/modules/synastry/constants';

function makeWallet(overrides: Record<string, any> = {}) {
  return {
    id: 'w1',
    userId: 'u1',
    turnsRemaining: 0,
    profilesUsed: 0,
    lastTopupAt: undefined,
    contentLocked: false,
    ...overrides,
  };
}

function makeEm(overrides: Record<string, jest.Mock> = {}) {
  const em: any = {
    findOne: jest.fn().mockResolvedValue(null),
    find: jest.fn().mockResolvedValue([]),
    create: jest.fn((_e: any, d: any) => ({ id: 'new', ...d })),
    persist: jest.fn(),
    flush: jest.fn().mockResolvedValue(undefined),
    remove: jest.fn(),
    ...overrides,
  };
  // HIGH-16: spend/refund/applyYearlyTopup/reserveProfileSlot run inside
  // `em.transactional`, locking the wallet via the callback's `tx` — the mock
  // just re-enters with the same `em`, so existing `expect(em.flush)`-style
  // assertions keep working unchanged (`tx` IS `em` here).
  if (!em.transactional) {
    em.transactional = jest.fn((cb: any) => cb(em));
  }
  return em;
}

const FREE_READER = { getTier: jest.fn().mockResolvedValue('free') };
const PAID_READER = { getTier: jest.fn().mockResolvedValue('pro') };

describe('SynastryWalletService', () => {
  let em: any;

  beforeEach(() => {
    jest.clearAllMocks();
    em = makeEm();
  });

  describe('store entitlement transition', () => {
    it('does not lock a Free owner when a non-entitling lineage transfers', async () => {
      const svc = new SynastryWalletService(em, FREE_READER as any);

      await svc.apply(em, {
        previousOwnerId: 'old-free-owner',
        previousEntitling: false,
        nextOwnerId: 'new-pro-owner',
        nextEntitling: true,
      });

      expect(em.find).not.toHaveBeenCalledWith(
        SynastryProfile,
        expect.objectContaining({ userId: 'old-free-owner' }),
        expect.anything(),
      );
      expect(em.find).not.toHaveBeenCalledWith(
        SynastryTurn,
        expect.objectContaining({ userId: 'old-free-owner' }),
      );
      expect(em.find).toHaveBeenCalledWith(
        SynastryProfile,
        expect.objectContaining({ userId: 'new-pro-owner' }),
      );
    });

    it('locks a prior Pro owner on transfer and unlocks the new Pro owner', async () => {
      const svc = new SynastryWalletService(em, PAID_READER as any);

      await svc.apply(em, {
        previousOwnerId: 'old-pro-owner',
        previousEntitling: true,
        nextOwnerId: 'new-pro-owner',
        nextEntitling: true,
      });

      expect(em.find).toHaveBeenCalledWith(
        SynastryProfile,
        expect.objectContaining({ userId: 'old-pro-owner' }),
        expect.anything(),
      );
      expect(em.find).toHaveBeenCalledWith(
        SynastryProfile,
        expect.objectContaining({ userId: 'new-pro-owner' }),
      );
    });
  });

  describe('spend', () => {
    it('QUOTA-001 when the pool is empty (free tier base = 1)', async () => {
      const wallet = makeWallet({ turnsRemaining: 0 });
      em.findOne.mockImplementation((e: any) =>
        e === SynastryWallet ? Promise.resolve(wallet) : Promise.resolve(null),
      );
      const svc = new SynastryWalletService(em, FREE_READER as any);
      await expect(svc.spend('u1')).rejects.toMatchObject({
        code: 'QUOTA-001',
        status: 402,
      });
    });

    it('AUTH-003 when content is locked', async () => {
      const wallet = makeWallet({ turnsRemaining: 3, contentLocked: true });
      em.findOne.mockImplementation((e: any) =>
        e === SynastryWallet ? Promise.resolve(wallet) : Promise.resolve(null),
      );
      const svc = new SynastryWalletService(em, FREE_READER as any);
      await expect(svc.spend('u1')).rejects.toMatchObject({
        code: 'AUTH-003',
        status: 401,
      });
    });

    it('decrements one turn for an active pool', async () => {
      const wallet = makeWallet({ turnsRemaining: 2 });
      em.findOne.mockImplementation((e: any) =>
        e === SynastryWallet ? Promise.resolve(wallet) : Promise.resolve(null),
      );
      const svc = new SynastryWalletService(em, PAID_READER as any);
      const w = await svc.spend('u1');
      expect(w.turnsRemaining).toBe(1);
      expect(em.flush).toHaveBeenCalled();
    });
  });

  describe('refund (idempotent, PRIN-007)', () => {
    it('refunds +1 and marks FAILED only when still PENDING', async () => {
      const wallet = makeWallet({ turnsRemaining: 0 });
      const turn: any = { userId: 'u1', status: SynastryTurnStatus.PENDING };
      em.findOne.mockImplementation((e: any) =>
        e === SynastryWallet ? Promise.resolve(wallet) : Promise.resolve(null),
      );
      const svc = new SynastryWalletService(em, FREE_READER as any);
      await svc.refund(turn);
      expect(wallet.turnsRemaining).toBe(1);
      expect(turn.status).toBe(SynastryTurnStatus.FAILED);
    });

    it('does nothing when the turn is no longer PENDING', async () => {
      const wallet = makeWallet({ turnsRemaining: 0 });
      const turn: any = {
        userId: 'u1',
        status: SynastryTurnStatus.ANSWERED_SEALED,
      };
      em.findOne.mockImplementation((e: any) =>
        e === SynastryWallet ? Promise.resolve(wallet) : Promise.resolve(null),
      );
      const svc = new SynastryWalletService(em, FREE_READER as any);
      await svc.refund(turn);
      expect(wallet.turnsRemaining).toBe(0);
      expect(turn.status).toBe(SynastryTurnStatus.ANSWERED_SEALED);
    });
  });

  describe('reserveProfileSlot (HIGH-17 — atomic cap check + increment)', () => {
    it('QUOTA-001 when the saved-profile cap is reached (free = 5)', async () => {
      const wallet = makeWallet({ profilesUsed: SYNASTRY_FREE_PROFILE_CAP });
      em.findOne.mockImplementation((e: any) =>
        e === SynastryWallet ? Promise.resolve(wallet) : Promise.resolve(null),
      );
      const svc = new SynastryWalletService(em, FREE_READER as any);
      await expect(svc.reserveProfileSlot('u1')).rejects.toMatchObject({
        code: 'QUOTA-001',
        status: 402,
      });
      expect(wallet.profilesUsed).toBe(SYNASTRY_FREE_PROFILE_CAP);
    });

    it('reserves a slot when under the paid cap (10)', async () => {
      const wallet = makeWallet({
        profilesUsed: SYNASTRY_PAID_PROFILE_CAP - 1,
      });
      em.findOne.mockImplementation((e: any) =>
        e === SynastryWallet ? Promise.resolve(wallet) : Promise.resolve(null),
      );
      const svc = new SynastryWalletService(em, PAID_READER as any);
      await expect(svc.reserveProfileSlot('u1')).resolves.toBeUndefined();
      expect(wallet.profilesUsed).toBe(SYNASTRY_PAID_PROFILE_CAP);
    });
  });

  describe('yearly top-up', () => {
    it('adds +4 uncapped and stamps lastTopupAt', async () => {
      const wallet = makeWallet({ turnsRemaining: 100 });
      em.findOne.mockImplementation((e: any) =>
        e === SynastryWallet ? Promise.resolve(wallet) : Promise.resolve(null),
      );
      const svc = new SynastryWalletService(em, FREE_READER as any);
      await svc.applyYearlyTopup('u1');
      expect(wallet.turnsRemaining).toBe(100 + SYNASTRY_YEARLY_TOPUP);
      expect(wallet.lastTopupAt).toBeInstanceOf(Date);
    });
  });

  describe('drop lock / repurchase unlock', () => {
    it('applyDropLock (REQ-SYNA-007) keeps the OLDEST `cap` profiles active and locks the newest first', async () => {
      const wallet = makeWallet({ contentLocked: false });
      const older: any = {
        id: 'p1',
        status: SynastryProfileStatus.ACTIVE,
        createdAt: new Date('2024-01-01'),
      };
      const newer: any = {
        id: 'p2',
        status: SynastryProfileStatus.ACTIVE,
        createdAt: new Date('2024-06-01'),
      };
      const middle = Array.from({ length: 4 }, (_, index) => ({
        id: `p${index + 3}`,
        status: SynastryProfileStatus.ACTIVE,
        createdAt: new Date(`2024-02-0${index + 1}`),
      }));
      em.findOne.mockImplementation((e: any) =>
        e === SynastryWallet ? Promise.resolve(wallet) : Promise.resolve(null),
      );
      // Honour the requested ordering rather than hardcoding one, so this
      // test fails if the service stops asking for oldest-first.
      em.find.mockImplementation((e: any, _where: any, opts: any) => {
        if (e !== SynastryProfile) return Promise.resolve([]);
        const ascending = opts?.orderBy?.createdAt === 'ASC';
        return Promise.resolve(
          ascending ? [older, ...middle, newer] : [newer, ...middle, older],
        );
      });
      // Free tier caps at 5 saved profiles. REQ-SYNA-007: "khóa profile tạo
      // mới nhất trước" — the newest is locked first, so the partner the user
      // has had longest is the one they keep.
      const svc = new SynastryWalletService(em, FREE_READER as any);
      await svc.applyDropLock('u1');
      expect(wallet.contentLocked).toBe(true);
      expect(older.status).toBe(SynastryProfileStatus.ACTIVE);
      expect(newer.status).toBe(SynastryProfileStatus.LOCKED);
    });

    it('applyDropLock leaves every profile active when the count is within the cap', async () => {
      const wallet = makeWallet({ contentLocked: false });
      const only: any = {
        id: 'p1',
        status: SynastryProfileStatus.ACTIVE,
        createdAt: new Date('2024-01-01'),
      };
      em.findOne.mockImplementation((e: any) =>
        e === SynastryWallet ? Promise.resolve(wallet) : Promise.resolve(null),
      );
      em.find.mockImplementation((e: any) =>
        e === SynastryProfile ? Promise.resolve([only]) : Promise.resolve([]),
      );
      const svc = new SynastryWalletService(em, FREE_READER as any);
      await svc.applyDropLock('u1');
      expect(wallet.contentLocked).toBe(true);
      expect(only.status).toBe(SynastryProfileStatus.ACTIVE);
    });

    it('applyRepurchaseUnlock unlocks the wallet and all locked profiles', async () => {
      const wallet = makeWallet({ contentLocked: true });
      const locked: any = { id: 'p1', status: SynastryProfileStatus.LOCKED };
      em.findOne.mockImplementation((e: any) =>
        e === SynastryWallet ? Promise.resolve(wallet) : Promise.resolve(null),
      );
      em.find.mockImplementation((e: any) =>
        e === SynastryProfile ? Promise.resolve([locked]) : Promise.resolve([]),
      );
      const svc = new SynastryWalletService(em, FREE_READER as any);
      await svc.applyRepurchaseUnlock('u1');
      expect(wallet.contentLocked).toBe(false);
      expect(locked.status).toBe(SynastryProfileStatus.ACTIVE);
    });

    it('locks answered turns and restores their historical envelope state after Pro returns', async () => {
      const wallet = makeWallet({ contentLocked: false });
      const sealed: any = {
        id: 't-sealed',
        status: SynastryTurnStatus.ANSWERED_SEALED,
        contentLocked: false,
      };
      const opened: any = {
        id: 't-opened',
        status: SynastryTurnStatus.ANSWERED_OPENED,
        contentLocked: false,
      };
      em.findOne.mockImplementation((e: any) =>
        e === SynastryWallet ? Promise.resolve(wallet) : Promise.resolve(null),
      );
      em.find.mockImplementation((e: any) => {
        if (e === SynastryProfile) return Promise.resolve([]);
        if (e === SynastryTurn) return Promise.resolve([sealed, opened]);
        return Promise.resolve([]);
      });

      const svc = new SynastryWalletService(em, FREE_READER as any);
      await svc.applyDropLock('u1');

      expect(sealed.contentLocked).toBe(true);
      expect(opened.contentLocked).toBe(true);
      expect(sealed.status).toBe(SynastryTurnStatus.ANSWERED_SEALED);
      expect(opened.status).toBe(SynastryTurnStatus.ANSWERED_OPENED);

      await svc.applyRepurchaseUnlock('u1');

      expect(sealed.contentLocked).toBe(false);
      expect(opened.contentLocked).toBe(false);
      expect(sealed.status).toBe(SynastryTurnStatus.ANSWERED_SEALED);
      expect(opened.status).toBe(SynastryTurnStatus.ANSWERED_OPENED);
    });
  });

  describe('ensureWallet base seeding (B1)', () => {
    it('seeds a fresh FREE wallet to the base turn cap (1)', async () => {
      em.findOne.mockResolvedValue(null);
      const svc = new SynastryWalletService(em, FREE_READER as any);
      const wallet = await svc.ensureWallet('u1');
      expect(wallet.turnsRemaining).toBe(SYNASTRY_FREE_TURN_CAP);
      expect(wallet.profilesUsed).toBe(0);
      expect(em.persist).toHaveBeenCalled();
      expect(em.flush).toHaveBeenCalled();
    });

    it('seeds a fresh Pro wallet to the paid base turn cap (4)', async () => {
      em.findOne.mockResolvedValue(null);
      const svc = new SynastryWalletService(em, PAID_READER as any);
      const wallet = await svc.ensureWallet('u1');
      expect(wallet.turnsRemaining).toBe(SYNASTRY_PAID_TURN_CAP);
    });

    it('fails safe to free base when ENTITLEMENT_READER is unbound', async () => {
      em.findOne.mockResolvedValue(null);
      const svc = new SynastryWalletService(em, undefined);
      const wallet = await svc.ensureWallet('u1');
      expect(wallet.turnsRemaining).toBe(SYNASTRY_FREE_TURN_CAP);
    });

    it('returns the existing wallet without re-seeding', async () => {
      const existing = makeWallet({ turnsRemaining: 2 });
      em.findOne.mockResolvedValue(existing);
      const svc = new SynastryWalletService(em, PAID_READER as any);
      const wallet = await svc.ensureWallet('u1');
      expect(wallet).toBe(existing);
      expect(wallet.turnsRemaining).toBe(2);
      expect(em.persist).not.toHaveBeenCalled();
    });

    it('returns the winning row instead of leaking UniqueConstraintViolationException on a concurrent double-create', async () => {
      const winner = makeWallet({ id: 'winner', turnsRemaining: 1 });
      // First findOne (the check) misses; flush hits the unique constraint the
      // other concurrent call already won; the re-fetch after catch finds it.
      em.findOne.mockResolvedValueOnce(null).mockResolvedValueOnce(winner);
      em.flush.mockRejectedValueOnce(
        new UniqueConstraintViolationException('duplicate'),
      );
      const svc = new SynastryWalletService(em, FREE_READER as any);

      const wallet = await svc.ensureWallet('u1');

      expect(wallet).toBe(winner);
      expect(em.findOne).toHaveBeenCalledTimes(2);
    });

    it('rethrows UniqueConstraintViolationException when the winning row cannot be found', async () => {
      em.findOne.mockResolvedValueOnce(null).mockResolvedValueOnce(null);
      em.flush.mockRejectedValueOnce(
        new UniqueConstraintViolationException('duplicate'),
      );
      const svc = new SynastryWalletService(em, FREE_READER as any);

      await expect(svc.ensureWallet('u1')).rejects.toBeInstanceOf(
        UniqueConstraintViolationException,
      );
    });
  });

  describe('getSnapshot', () => {
    it('returns Free controls and does not cap accumulated turns', async () => {
      const wallet = makeWallet({ turnsRemaining: 9, profilesUsed: 0 });
      em.findOne.mockResolvedValue(wallet);
      const svc = new SynastryWalletService(em, FREE_READER as any);

      await expect(svc.getSnapshot('u1')).resolves.toMatchObject({
        turnsRemaining: 9,
        turnGrant: SYNASTRY_FREE_TURN_CAP,
        profilesUsed: 0,
        profileCap: SYNASTRY_FREE_PROFILE_CAP,
        tier: 'free',
        canCreateProfile: true,
        contentLocked: false,
        lastTopupAt: undefined,
      });
    });

    it('returns Pro controls and allows a balance above the base grant', async () => {
      const wallet = makeWallet({ turnsRemaining: 12, profilesUsed: 3 });
      em.findOne.mockResolvedValue(wallet);
      const svc = new SynastryWalletService(em, PAID_READER as any);

      await expect(svc.getSnapshot('u1')).resolves.toMatchObject({
        turnsRemaining: 12,
        turnGrant: SYNASTRY_PAID_TURN_CAP,
        profilesUsed: 3,
        profileCap: SYNASTRY_PAID_PROFILE_CAP,
        tier: 'pro',
        canCreateProfile: true,
      });
    });

    it('normalizes an unsupported entitlement to Free and disables profile creation when locked', async () => {
      const wallet = makeWallet({
        turnsRemaining: 5,
        profilesUsed: 0,
        contentLocked: true,
        lastTopupAt: new Date('2026-01-01T00:00:00.000Z'),
      });
      em.findOne.mockResolvedValue(wallet);
      const reader = { getTier: jest.fn().mockResolvedValue('lifetime') };
      const svc = new SynastryWalletService(em, reader as any);

      await expect(svc.getSnapshot('u1')).resolves.toMatchObject({
        turnsRemaining: 5,
        turnGrant: SYNASTRY_FREE_TURN_CAP,
        profileCap: SYNASTRY_FREE_PROFILE_CAP,
        tier: 'free',
        canCreateProfile: false,
        contentLocked: true,
        lastTopupAt: wallet.lastTopupAt,
      });
    });
  });
});
