// @ts-nocheck
import 'reflect-metadata';
import { jest } from '@jest/globals';
import { QuotaService } from '@/common/quota/quota.service';
import { AppException } from '@common/exceptions';
import type { EntitlementReader } from '@common/security/entitlement-reader';

// A minimal in-memory QuotaStore mock with jest spies so we can assert
// incr/decr call patterns (the reserve→release contract).
const makeStore = () => {
  const counters = new Map<string, number>();
  return {
    counters,
    incr: jest.fn(async (key: string) => {
      const next = (counters.get(key) ?? 0) + 1;
      counters.set(key, next);
      return next;
    }),
    decr: jest.fn(async (key: string) => {
      const next = (counters.get(key) ?? 0) - 1;
      counters.set(key, next);
      return next;
    }),
    get: jest.fn(async (key: string) => counters.get(key) ?? 0),
    expire: jest.fn(async () => undefined),
  };
};

const freeUser = { userId: 'u1' };
const premiumUser = { userId: 'u2' };

describe('QuotaService', () => {
  const makeFreeService = () => {
    const store = makeStore();
    const entitlement: jest.Mocked<EntitlementReader> = {
      isPremium: jest.fn().mockResolvedValue(false),
      invalidate: jest.fn(),
    };
    return { store, service: new QuotaService(store, entitlement) };
  };

  const makePremiumService = () => {
    const store = makeStore();
    const entitlement: jest.Mocked<EntitlementReader> = {
      isPremium: jest.fn().mockResolvedValue(true),
      invalidate: jest.fn(),
    };
    return { store, service: new QuotaService(store, entitlement) };
  };

  const makeNoEntitlementService = () => {
    const store = makeStore();
    // QuotaService with no entitlement reader (null) — treats all users as free
    return { store, service: new QuotaService(store, null) };
  };

  describe('periodKey (user-TZ daily reset)', () => {
    it('uses different keys for two calls on different TZ-dates', () => {
      const { service } = makeFreeService();
      // 2026-06-16 23:30 UTC. In Asia/Bangkok (UTC+7) this is already 2026-06-17.
      const utcDate = new Date('2026-06-16T16:30:00.000Z'); // 23:30 Bangkok
      const nextUtcDate = new Date('2026-06-17T16:30:00.000Z');

      const key1 = service.periodKey('u1', 'story', utcDate, 'Asia/Bangkok');
      const key2 = service.periodKey(
        'u1',
        'story',
        nextUtcDate,
        'Asia/Bangkok',
      );

      expect(key1).toBe('quota:u1:story:20260616');
      expect(key2).toBe('quota:u1:story:20260617');
      expect(key1).not.toBe(key2);
    });

    it('derives the date in the user timezone, not UTC', () => {
      const { service } = makeFreeService();
      // 2026-06-16T20:00Z is still 2026-06-16 in UTC but already 2026-06-17 in Bangkok.
      const now = new Date('2026-06-16T20:00:00.000Z');

      const utcKey = service.periodKey('u1', 'story', now, 'UTC');
      const bkkKey = service.periodKey('u1', 'story', now, 'Asia/Bangkok');

      expect(utcKey).toBe('quota:u1:story:20260616');
      expect(bkkKey).toBe('quota:u1:story:20260617');
    });
  });

  describe('checkAndReserve', () => {
    it('throws PRAC-002 (429) for a Free user on affirmation_regen (limit 0) and leaves the counter net-unchanged', async () => {
      const { service, store } = makeFreeService();
      const now = new Date('2026-06-16T10:00:00.000Z');

      await expect(
        service.checkAndReserve(freeUser, 'affirmation_regen', now),
      ).rejects.toBeInstanceOf(AppException);

      try {
        await service.checkAndReserve(freeUser, 'affirmation_regen', now);
      } catch (err) {
        expect((err as AppException).code).toBe('PRAC-002');
        expect((err as AppException).getStatus()).toBe(429);
      }

      // INCR-then-check then DECR on rejection → net counter unchanged (0).
      const key = service.periodKey('u1', 'affirmation_regen', now, 'UTC');
      expect(store.counters.get(key) ?? 0).toBe(0);
      expect(store.decr).toHaveBeenCalled();
    });

    it('honors the Premium 2/day boundary for affirmation_regen (0→ok, 1→ok, 2→reject)', async () => {
      const { service, store } = makePremiumService();
      const now = new Date('2026-06-16T10:00:00.000Z');

      await expect(
        service.checkAndReserve(premiumUser, 'affirmation_regen', now),
      ).resolves.toBeUndefined();
      await expect(
        service.checkAndReserve(premiumUser, 'affirmation_regen', now),
      ).resolves.toBeUndefined();
      // Third reservation exceeds the 2/day premium limit.
      await expect(
        service.checkAndReserve(premiumUser, 'affirmation_regen', now),
      ).rejects.toBeInstanceOf(AppException);

      const key = service.periodKey('u2', 'affirmation_regen', now, 'UTC');
      // Two committed reservations remain; the rejected one was released.
      expect(store.counters.get(key)).toBe(2);
    });

    it('throws QUOTA-002 for a Free user on story (limit 0)', async () => {
      const { service } = makeFreeService();
      const now = new Date('2026-06-16T10:00:00.000Z');
      try {
        await service.checkAndReserve(freeUser, 'story', now);
        throw new Error('expected rejection');
      } catch (err) {
        expect(err).toBeInstanceOf(AppException);
        expect((err as AppException).code).toBe('QUOTA-002');
      }
    });

    it('sets a TTL on the key when a reservation succeeds', async () => {
      const { service, store } = makePremiumService();
      const now = new Date('2026-06-16T10:00:00.000Z');
      await service.checkAndReserve(premiumUser, 'affirmation_regen', now);
      expect(store.expire).toHaveBeenCalled();
    });

    it('falls back to free limits when entitlement reader is null', async () => {
      const { service, store } = makeNoEntitlementService();
      const now = new Date('2026-06-16T10:00:00.000Z');

      await expect(
        service.checkAndReserve(freeUser, 'affirmation_regen', now),
      ).rejects.toBeInstanceOf(AppException);

      const key = service.periodKey('u1', 'affirmation_regen', now, 'UTC');
      expect(store.counters.get(key) ?? 0).toBe(0);
    });
  });

  describe('rollback', () => {
    it('decrements (releases) the reserved counter', async () => {
      const { service, store } = makePremiumService();
      const now = new Date('2026-06-16T10:00:00.000Z');
      await service.checkAndReserve(premiumUser, 'affirmation_regen', now);
      const key = service.periodKey('u2', 'affirmation_regen', now, 'UTC');
      expect(store.counters.get(key)).toBe(1);

      await service.rollback(premiumUser, 'affirmation_regen', now);
      expect(store.counters.get(key)).toBe(0);
    });
  });

  describe('runAtomic', () => {
    it('returns the work result when work succeeds (committed transaction)', async () => {
      const { service } = makeFreeService();
      const em = {
        transactional: jest.fn(async (cb: () => Promise<unknown>) => cb()),
      };
      const work = jest.fn(async () => 'ok');

      const result = await service.runAtomic(em as never, work);

      expect(result).toBe('ok');
      expect(em.transactional).toHaveBeenCalledTimes(1);
    });

    it('rolls back (propagates the throw) and does NOT commit when work throws', async () => {
      const { service } = makeFreeService();
      let committed = false;
      // transactional runs the callback; if it throws, the tx is rolled back and
      // the throw propagates — commit never happens.
      const em = {
        transactional: jest.fn(async (cb: () => Promise<unknown>) => {
          // If cb throws, the await rethrows and `committed` is never set —
          // modeling a rolled-back transaction.
          const r = await cb();
          committed = true;
          return r;
        }),
      };
      const boom = new Error('LLM persist failed');
      const work = jest.fn(async () => {
        throw boom;
      });

      await expect(service.runAtomic(em as never, work)).rejects.toBe(boom);
      expect(committed).toBe(false);
    });
  });
});
