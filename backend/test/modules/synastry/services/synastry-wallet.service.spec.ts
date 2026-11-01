// @ts-nocheck
import { jest } from '@jest/globals';
import { UniqueConstraintViolationException } from '@mikro-orm/core';

import { AppException } from '@common/exceptions';
import { SynastryWalletService } from '@/modules/synastry/services/synastry-wallet.service';
import { SynastryWallet } from '@/modules/synastry/entities/synastry-wallet.entity';
import { SynastryEntitlementBalance } from '@/modules/synastry/entities/synastry-entitlement-balance.entity';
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
    freeTurnsRemaining: 0,
    profilesUsed: 0,
    contentLocked: false,
    ...overrides,
  };
}

function makeBalance(overrides: Record<string, any> = {}) {
  return {
    lineageId: 'lineage-1',
    paidTurnsGranted: 0,
    paidTurnsConsumed: 0,
    initialGrantAt: undefined,
    lastTopupAt: undefined,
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
    getTransactionContext: jest.fn(),
    // No lineage by default (a Free user owns none) — `resolveLineageId`
    // resolves this via raw SQL against `subscription_lineages`.
    getConnection: jest.fn(() => ({
      execute: jest.fn().mockResolvedValue([]),
    })),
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

/** Points `em.getConnection().execute()` at a single resolved lineage id. */
function withLineage(em: any, lineageId: string) {
  em.getConnection = jest.fn(() => ({
    execute: jest.fn().mockResolvedValue([{ id: lineageId }]),
  }));
}

const FREE_READER = { getTier: jest.fn().mockResolvedValue('free') };
const PAID_READER = { getTier: jest.fn().mockResolvedValue('pro') };

describe('SynastryWalletService', () => {
  let em: any;

  beforeEach(() => {
    jest.clearAllMocks();
    em = makeEm();
  });

  it('does not reseed Free after delete and re-register with the retained quota subject', async () => {
    const execute = jest.fn(async (sql) => sql.includes('quota_subject_id') ? [{ quota_subject_id: 'durable-subject' }] : [{ count: 1 }]);
    em.getConnection = () => ({ execute });
    const wallet = await new SynastryWalletService(em, FREE_READER as any).ensureWallet('new-account');
    expect(wallet.freeTurnsRemaining).toBe(0);
    expect(execute).toHaveBeenCalledWith('select count from quota_counters where key = ?', ['quota:durable-subject:synastry-free:lifetime'], 'all', undefined);
  });

  describe('store entitlement transition', () => {
    it('grants a verified annual renewal once and ignores older replayed periods', async () => {
      const wallet = makeWallet();
      const balance = makeBalance({
        initialGrantAt: new Date('2025-01-01'),
        // A legacy scheduler timestamp after the verified renewal must not
        // suppress the first verified grant or act as its replay watermark.
        lastTopupAt: new Date('2026-06-01'),
        paidTurnsGranted: 4,
      });
      em.findOne.mockImplementation(async (entity) =>
        entity === SynastryEntitlementBalance ? balance : wallet,
      );
      const svc = new SynastryWalletService(em, PAID_READER as any);
      const transition = {
        previousOwnerId: 'u1',
        previousEntitling: true,
        nextOwnerId: 'u1',
        nextEntitling: true,
        lineageId: 'lineage-1',
        yearlyRenewalPeriodStart: new Date('2026-01-01'),
      };
      await svc.apply(em, transition);
      await svc.apply(em, transition);
      await svc.apply(em, {
        ...transition,
        yearlyRenewalPeriodStart: new Date('2025-01-01'),
      });
      expect(balance.paidTurnsGranted).toBe(8);
    });
    it.each([0, 1])(
      'initial Pro purchase yields four total turns with %i unused Free turns',
      async (freeTurnsRemaining) => {
        const wallet = makeWallet({ freeTurnsRemaining });
        const balance = makeBalance();
        em.findOne.mockImplementation(async (entity) =>
          entity === SynastryEntitlementBalance ? balance : wallet,
        );
        const svc = new SynastryWalletService(em, PAID_READER as any);

        await svc.applyRepurchaseUnlock('u1', 'lineage-1');
        expect(
          wallet.freeTurnsRemaining +
            balance.paidTurnsGranted -
            balance.paidTurnsConsumed,
        ).toBe(4);
        await svc.applyRepurchaseUnlock('u1', 'lineage-1');
        expect(
          wallet.freeTurnsRemaining +
            balance.paidTurnsGranted -
            balance.paidTurnsConsumed,
        ).toBe(4);
      },
    );
    it('does not lock a Free owner when a non-entitling lineage transfers', async () => {
      const svc = new SynastryWalletService(em, FREE_READER as any);

      await svc.apply(em, {
        previousOwnerId: 'old-free-owner',
        previousEntitling: false,
        nextOwnerId: 'new-pro-owner',
        nextEntitling: true,
        lineageId: 'lineage-1',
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
        lineageId: 'lineage-1',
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

    it('grants the paid cap on the NEW owner entitlement balance, once', async () => {
      const balance = makeBalance({ paidTurnsGranted: 0 });
      em.findOne.mockImplementation((e: any) =>
        e === SynastryEntitlementBalance
          ? Promise.resolve(balance)
          : Promise.resolve(makeWallet()),
      );
      const svc = new SynastryWalletService(em, PAID_READER as any);

      await svc.apply(em, {
        previousOwnerId: null,
        previousEntitling: false,
        nextOwnerId: 'new-pro-owner',
        nextEntitling: true,
        lineageId: 'lineage-1',
      });

      expect(balance.paidTurnsGranted).toBe(SYNASTRY_PAID_TURN_CAP);
      expect(balance.initialGrantAt).toBeInstanceOf(Date);
    });
  });

  describe('spend', () => {
    it('QUOTA-001 when the pool is empty (free tier base = 1)', async () => {
      const wallet = makeWallet({ freeTurnsRemaining: 0 });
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
      const wallet = makeWallet({ freeTurnsRemaining: 3, contentLocked: true });
      em.findOne.mockImplementation((e: any) =>
        e === SynastryWallet ? Promise.resolve(wallet) : Promise.resolve(null),
      );
      const svc = new SynastryWalletService(em, FREE_READER as any);
      await expect(svc.spend('u1')).rejects.toMatchObject({
        code: 'AUTH-003',
        status: 401,
      });
    });

    it('decrements the free turn first for an active pool', async () => {
      const wallet = makeWallet({ freeTurnsRemaining: 2 });
      em.findOne.mockImplementation((e: any) =>
        e === SynastryWallet ? Promise.resolve(wallet) : Promise.resolve(null),
      );
      const svc = new SynastryWalletService(em, PAID_READER as any);
      const { wallet: w, paidTurn } = await svc.spend('u1');
      expect(w.freeTurnsRemaining).toBe(1);
      expect(paidTurn).toBe(false);
      expect(em.flush).toHaveBeenCalled();
    });

    it('spends from the PAID balance once the free turn is exhausted', async () => {
      const wallet = makeWallet({ freeTurnsRemaining: 0 });
      const balance = makeBalance({
        paidTurnsGranted: SYNASTRY_PAID_TURN_CAP,
        paidTurnsConsumed: 0,
      });
      withLineage(em, 'lineage-1');
      em.findOne.mockImplementation((e: any) => {
        if (e === SynastryWallet) return Promise.resolve(wallet);
        if (e === SynastryEntitlementBalance) return Promise.resolve(balance);
        return Promise.resolve(null);
      });
      const svc = new SynastryWalletService(em, PAID_READER as any);

      const { wallet: w, paidTurn } = await svc.spend('u1');

      expect(w.freeTurnsRemaining).toBe(0);
      expect(balance.paidTurnsConsumed).toBe(1);
      expect(paidTurn).toBe(true);
    });

    it('QUOTA-001 when both the free turn and the paid balance are exhausted', async () => {
      const wallet = makeWallet({ freeTurnsRemaining: 0 });
      const balance = makeBalance({
        paidTurnsGranted: SYNASTRY_PAID_TURN_CAP,
        paidTurnsConsumed: SYNASTRY_PAID_TURN_CAP,
      });
      withLineage(em, 'lineage-1');
      em.findOne.mockImplementation((e: any) => {
        if (e === SynastryWallet) return Promise.resolve(wallet);
        if (e === SynastryEntitlementBalance) return Promise.resolve(balance);
        return Promise.resolve(null);
      });
      const svc = new SynastryWalletService(em, PAID_READER as any);

      await expect(svc.spend('u1')).rejects.toMatchObject({
        code: 'QUOTA-001',
        status: 402,
      });
    });

    it('Free user with no lineage: spend only ever touches the wallet', async () => {
      const wallet = makeWallet({ freeTurnsRemaining: 1 });
      em.findOne.mockImplementation((e: any) =>
        e === SynastryWallet ? Promise.resolve(wallet) : Promise.resolve(null),
      );
      const svc = new SynastryWalletService(em, FREE_READER as any);

      const { wallet: w, paidTurn } = await svc.spend('u1');

      expect(w.freeTurnsRemaining).toBe(0);
      expect(paidTurn).toBe(false);
      expect(em.findOne).not.toHaveBeenCalledWith(
        SynastryEntitlementBalance,
        expect.anything(),
        expect.anything(),
      );
    });
  });

  describe('refund (idempotent, PRIN-007)', () => {
    it('fails closed and flags legacy paid refunds with no spend lineage', async () => {
      const balance = makeBalance({ paidTurnsConsumed: 2 });
      withLineage(em, 'new-owner-lineage');
      em.findOne.mockResolvedValue(balance);
      const service = new SynastryWalletService(em, PAID_READER as any);
      const turn = { userId: 'u1', paidTurn: true, status: SynastryTurnStatus.PENDING };
      expect(await service.refundInTransaction(em, turn)).toBe(false);
      expect(balance.paidTurnsConsumed).toBe(2);
      expect(turn.refundReconciliationRequired).toBe(true);
    });
    it.each([
      ['free', false, false, 0, true],
      ['paid', true, true, 2, true],
      ['missing lineage', true, false, 2, false],
      ['zero consumed', true, true, 0, false],
    ])(
      'reports the actual credit outcome for %s',
      async (_name, paidTurn, lineage, consumed, expected) => {
        const wallet = makeWallet();
        const balance = makeBalance({ paidTurnsConsumed: consumed });
        if (lineage) withLineage(em, 'lineage-1');
        em.findOne.mockImplementation((entity) =>
          Promise.resolve(
            entity === SynastryEntitlementBalance ? balance : wallet,
          ),
        );
        const service = new SynastryWalletService(em, PAID_READER as any);
        const turn = {
          userId: 'u1',
          paidTurn,
          paidLineageId: lineage ? 'lineage-1' : undefined,
          status: SynastryTurnStatus.PENDING,
        };
        expect(await service.refundInTransaction(em, turn)).toBe(expected);
        expect(turn.status).toBe(SynastryTurnStatus.FAILED);
        expect(wallet.freeTurnsRemaining).toBe(paidTurn ? 0 : 1);
        expect(balance.paidTurnsConsumed).toBe(
          paidTurn && lineage && consumed > 0 ? consumed - 1 : consumed,
        );
        expect(await service.refundInTransaction(em, turn)).toBe(false);
        expect(wallet.freeTurnsRemaining).toBe(paidTurn ? 0 : 1);
      },
    );
    it('refunds the FREE bucket and marks FAILED only when still PENDING', async () => {
      const wallet = makeWallet({ freeTurnsRemaining: 0 });
      const turn: any = {
        userId: 'u1',
        status: SynastryTurnStatus.PENDING,
        paidTurn: false,
      };
      em.findOne.mockImplementation((e: any) =>
        e === SynastryWallet
          ? Promise.resolve(wallet)
          : e === SynastryTurn
            ? Promise.resolve(turn)
            : Promise.resolve(null),
      );
      const svc = new SynastryWalletService(em, FREE_READER as any);
      await svc.refund(turn);
      expect(wallet.freeTurnsRemaining).toBe(1);
      expect(turn.status).toBe(SynastryTurnStatus.FAILED);
    });

    it('refunds the PAID bucket when the turn drew from it', async () => {
      const balance = makeBalance({
        paidTurnsGranted: SYNASTRY_PAID_TURN_CAP,
        paidTurnsConsumed: 2,
      });
      const turn: any = {
        userId: 'u1',
        status: SynastryTurnStatus.PENDING,
        paidTurn: true,
        paidLineageId: 'lineage-1',
      };
      withLineage(em, 'transferred-lineage');
      em.findOne.mockImplementation((e: any) =>
        e === SynastryEntitlementBalance
          ? Promise.resolve(balance)
          : e === SynastryTurn
            ? Promise.resolve(turn)
            : Promise.resolve(null),
      );
      const svc = new SynastryWalletService(em, PAID_READER as any);
      await svc.refund(turn);
      expect(balance.paidTurnsConsumed).toBe(1);
      expect(turn.status).toBe(SynastryTurnStatus.FAILED);
    });

    it('does nothing when the turn is no longer PENDING', async () => {
      const wallet = makeWallet({ freeTurnsRemaining: 0 });
      const turn: any = {
        userId: 'u1',
        status: SynastryTurnStatus.ANSWERED_SEALED,
        paidTurn: false,
      };
      em.findOne.mockImplementation((e: any) =>
        e === SynastryWallet
          ? Promise.resolve(wallet)
          : e === SynastryTurn
            ? Promise.resolve(turn)
            : Promise.resolve(null),
      );
      const svc = new SynastryWalletService(em, FREE_READER as any);
      await svc.refund(turn);
      expect(wallet.freeTurnsRemaining).toBe(0);
      expect(turn.status).toBe(SynastryTurnStatus.ANSWERED_SEALED);
    });
  });

  describe('refundSpend (immediate pre-persist undo)', () => {
    it('credits the free wallet when paidTurn is false', async () => {
      const wallet = makeWallet({ freeTurnsRemaining: 0 });
      em.findOne.mockImplementation((e: any) =>
        e === SynastryWallet ? Promise.resolve(wallet) : Promise.resolve(null),
      );
      const svc = new SynastryWalletService(em, FREE_READER as any);
      await svc.refundSpend('u1', false);
      expect(wallet.freeTurnsRemaining).toBe(1);
    });

    it('credits the paid balance when paidTurn is true', async () => {
      const balance = makeBalance({
        paidTurnsGranted: SYNASTRY_PAID_TURN_CAP,
        paidTurnsConsumed: 1,
      });
      withLineage(em, 'lineage-1');
      em.findOne.mockImplementation((e: any) =>
        e === SynastryEntitlementBalance
          ? Promise.resolve(balance)
          : Promise.resolve(null),
      );
      const svc = new SynastryWalletService(em, PAID_READER as any);
      await svc.refundSpend('u1', true, 'lineage-1');
      expect(balance.paidTurnsConsumed).toBe(0);
    });
  });

  describe('reserveProfileSlot (HIGH-17 — atomic cap check + increment)', () => {
    it.each([
      [FREE_READER, 1],
      [PAID_READER, 4],
    ])('enforces the explicit saved-profile allowance', async (reader, cap) => {
      const wallet = makeWallet({ profilesUsed: cap - 1 });
      em.findOne.mockImplementation((entity) =>
        Promise.resolve(entity === SynastryWallet ? wallet : null),
      );
      const svc = new SynastryWalletService(em, reader as any);
      await expect(svc.reserveProfileSlot('u1')).resolves.toBeUndefined();
      expect(wallet.profilesUsed).toBe(cap);
      await expect(svc.reserveProfileSlot('u1')).rejects.toMatchObject({
        code: 'QUOTA-001',
        status: 402,
      });
      expect(wallet.profilesUsed).toBe(cap);
    });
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

  describe('yearly top-up (per-lineage, C2)', () => {
    it('no-op when the caller owns no lineage', async () => {
      const svc = new SynastryWalletService(em, FREE_READER as any);
      await svc.applyYearlyTopup('u1', undefined);
      expect(em.findOne).not.toHaveBeenCalled();
    });

    it('adds +4 uncapped and stamps the BALANCE lastTopupAt on first eligibility', async () => {
      const balance = makeBalance({ paidTurnsGranted: 100 });
      em.findOne.mockImplementation((e: any) =>
        e === SynastryEntitlementBalance
          ? Promise.resolve(balance)
          : Promise.resolve(null),
      );
      const svc = new SynastryWalletService(em, FREE_READER as any);
      await svc.applyYearlyTopup('u1', 'lineage-1');
      expect(balance.paidTurnsGranted).toBe(100);
      expect(balance.lastTopupAt).toBeUndefined();
    });

    it('does not re-apply before the yearly anniversary', async () => {
      const balance = makeBalance({
        paidTurnsGranted: 100,
        lastTopupAt: new Date(),
      });
      em.findOne.mockImplementation((e: any) =>
        e === SynastryEntitlementBalance
          ? Promise.resolve(balance)
          : Promise.resolve(null),
      );
      const svc = new SynastryWalletService(em, FREE_READER as any);
      await svc.applyYearlyTopup('u1', 'lineage-1');
      expect(balance.paidTurnsGranted).toBe(100);
    });

    it('applies once per anniversary PER LINEAGE, not per account', async () => {
      const balance = makeBalance({ paidTurnsGranted: 100 });
      em.findOne.mockImplementation((e: any) =>
        e === SynastryEntitlementBalance
          ? Promise.resolve(balance)
          : Promise.resolve(null),
      );
      const svc = new SynastryWalletService(em, FREE_READER as any);

      // Account A credits the top-up for the lineage...
      await svc.applyYearlyTopup('account-a', 'lineage-1');
      expect(balance.paidTurnsGranted).toBe(100);

      // ...a DIFFERENT account owning the SAME lineage (e.g. after a restore)
      // must not double the top-up: the gate is the lineage's own
      // last_topup_at, not anything keyed by account.
      await svc.applyYearlyTopup('account-b', 'lineage-1');
      expect(balance.paidTurnsGranted).toBe(100);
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

    it('applyDropLock does not touch the entitlement balance', async () => {
      const wallet = makeWallet({ contentLocked: false });
      em.findOne.mockImplementation((e: any) =>
        e === SynastryWallet ? Promise.resolve(wallet) : Promise.resolve(null),
      );
      const svc = new SynastryWalletService(em, FREE_READER as any);
      await svc.applyDropLock('u1');
      expect(em.findOne).not.toHaveBeenCalledWith(
        SynastryEntitlementBalance,
        expect.anything(),
        expect.anything(),
      );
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

    it('applyRepurchaseUnlock with no lineageId never touches the entitlement balance', async () => {
      const wallet = makeWallet({ contentLocked: true });
      em.findOne.mockImplementation((e: any) =>
        e === SynastryWallet ? Promise.resolve(wallet) : Promise.resolve(null),
      );
      const svc = new SynastryWalletService(em, FREE_READER as any);
      await svc.applyRepurchaseUnlock('u1');
      expect(em.findOne).not.toHaveBeenCalledWith(
        SynastryEntitlementBalance,
        expect.anything(),
        expect.anything(),
      );
    });

    it('C2 — first claim on a lineage credits the paid cap exactly once; a second unlock credits nothing', async () => {
      const balance = makeBalance();
      const wallet = makeWallet({ contentLocked: true });
      em.findOne.mockImplementation((e: any) => {
        if (e === SynastryEntitlementBalance) return Promise.resolve(balance);
        if (e === SynastryWallet) return Promise.resolve(wallet);
        return Promise.resolve(null);
      });
      const svc = new SynastryWalletService(em, PAID_READER as any);

      // First unlock (first-ever purchase): grants the paid cap once.
      await svc.applyRepurchaseUnlock('u1', 'lineage-1');
      expect(balance.paidTurnsGranted).toBe(SYNASTRY_PAID_TURN_CAP);
      expect(balance.initialGrantAt).toBeInstanceOf(Date);

      // Second unlock on the SAME lineage (e.g. a drop → re-claim cycle, or —
      // the exploit this closes — a brand NEW account re-claiming the same
      // lineage after the prior account was deleted): credits ZERO turns.
      await svc.applyRepurchaseUnlock('u2', 'lineage-1');
      expect(balance.paidTurnsGranted).toBe(SYNASTRY_PAID_TURN_CAP);
    });

    it('C2 — a re-claim by a NEW account credits zero turns (the exploit, closed)', async () => {
      // The lineage already has a full grant from its original owner.
      const balance = makeBalance({
        paidTurnsGranted: SYNASTRY_PAID_TURN_CAP,
        paidTurnsConsumed: SYNASTRY_PAID_TURN_CAP,
        initialGrantAt: new Date('2026-01-01'),
      });
      const newAccountWallet = makeWallet({
        userId: 'new-account',
        contentLocked: false,
      });
      em.findOne.mockImplementation((e: any) => {
        if (e === SynastryEntitlementBalance) return Promise.resolve(balance);
        if (e === SynastryWallet) return Promise.resolve(newAccountWallet);
        return Promise.resolve(null);
      });
      const svc = new SynastryWalletService(em, PAID_READER as any);

      // Old account deleted; a brand new account restores the same purchase.
      await svc.applyRepurchaseUnlock('new-account', 'lineage-1');

      expect(balance.paidTurnsGranted).toBe(SYNASTRY_PAID_TURN_CAP);
      expect(balance.paidTurnsConsumed).toBe(SYNASTRY_PAID_TURN_CAP);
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
    it('seeds a fresh wallet to the FREE turn cap regardless of tier — paid lives on the balance now', async () => {
      em.findOne.mockResolvedValue(null);
      const svc = new SynastryWalletService(em, PAID_READER as any);
      const wallet = await svc.ensureWallet('u1');
      expect(wallet.freeTurnsRemaining).toBe(SYNASTRY_FREE_TURN_CAP);
      expect(wallet.profilesUsed).toBe(0);
      expect(em.persist).toHaveBeenCalled();
      expect(em.flush).toHaveBeenCalled();
    });

    it('fails safe to the free base when ENTITLEMENT_READER is unbound', async () => {
      em.findOne.mockResolvedValue(null);
      const svc = new SynastryWalletService(em, undefined);
      const wallet = await svc.ensureWallet('u1');
      expect(wallet.freeTurnsRemaining).toBe(SYNASTRY_FREE_TURN_CAP);
    });

    it('returns the existing wallet without re-seeding', async () => {
      const existing = makeWallet({ freeTurnsRemaining: 2 });
      em.findOne.mockResolvedValue(existing);
      const svc = new SynastryWalletService(em, PAID_READER as any);
      const wallet = await svc.ensureWallet('u1');
      expect(wallet).toBe(existing);
      expect(wallet.freeTurnsRemaining).toBe(2);
      expect(em.persist).not.toHaveBeenCalled();
    });

    it('returns the winning row instead of leaking UniqueConstraintViolationException on a concurrent double-create', async () => {
      const winner = makeWallet({ id: 'winner', freeTurnsRemaining: 1 });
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
    it('returns Free controls and does not cap accumulated free turns', async () => {
      const wallet = makeWallet({ freeTurnsRemaining: 9, profilesUsed: 0 });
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

    it('sums free + paid remaining for a Pro user who owns a lineage', async () => {
      const wallet = makeWallet({ freeTurnsRemaining: 1, profilesUsed: 3 });
      const balance = makeBalance({
        paidTurnsGranted: 12,
        paidTurnsConsumed: 4,
        lastTopupAt: new Date('2026-01-01T00:00:00.000Z'),
      });
      withLineage(em, 'lineage-1');
      em.findOne.mockImplementation((e: any) => {
        if (e === SynastryWallet) return Promise.resolve(wallet);
        if (e === SynastryEntitlementBalance) return Promise.resolve(balance);
        return Promise.resolve(null);
      });
      const svc = new SynastryWalletService(em, PAID_READER as any);

      await expect(svc.getSnapshot('u1')).resolves.toMatchObject({
        // 1 free + (12 granted - 4 consumed) paid = 9
        turnsRemaining: 9,
        turnGrant: SYNASTRY_PAID_TURN_CAP,
        profilesUsed: 3,
        profileCap: SYNASTRY_PAID_PROFILE_CAP,
        tier: 'pro',
        canCreateProfile: true,
        lastTopupAt: balance.lastTopupAt,
      });
    });

    it('a Pro user who owns no lineage sees only the free remaining', async () => {
      const wallet = makeWallet({ freeTurnsRemaining: 1, profilesUsed: 3 });
      em.findOne.mockImplementation((e: any) =>
        e === SynastryWallet ? Promise.resolve(wallet) : Promise.resolve(null),
      );
      const svc = new SynastryWalletService(em, PAID_READER as any);

      await expect(svc.getSnapshot('u1')).resolves.toMatchObject({
        turnsRemaining: 1,
        lastTopupAt: undefined,
      });
    });

    it('normalizes an unsupported entitlement to Free and disables profile creation when locked', async () => {
      const wallet = makeWallet({
        freeTurnsRemaining: 5,
        profilesUsed: 0,
        contentLocked: true,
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
      });
    });
  });
});
