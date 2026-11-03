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
const SECONDS_PER_DAY = 24 * 60 * 60;

describe('QuotaService', () => {
  const makeFreeService = () => {
    const store = makeStore();
    const entitlement: jest.Mocked<EntitlementReader> = {
      isPremium: jest.fn().mockResolvedValue(false),
      getTier: jest.fn().mockResolvedValue('free'),
      invalidate: jest.fn(),
    };
    return { store, service: new QuotaService(store, entitlement) };
  };

  const makePremiumService = () => {
    const store = makeStore();
    const entitlement: jest.Mocked<EntitlementReader> = {
      isPremium: jest.fn().mockResolvedValue(true),
      getTier: jest.fn().mockResolvedValue('pro'),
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

  describe.each([
    ['free', 3],
    ['pro', 8],
  ])('conversation daily policy (%s)', (tier, cap) => {
    it('enforces the explicit allowance and resets at local midnight', async () => {
      const { service, store } =
        tier === 'free' ? makeFreeService() : makePremiumService();
      const user = tier === 'free' ? freeUser : premiumUser;
      const now = new Date('2026-06-16T16:59:59Z');
      for (let i = 0; i < cap; i++) {
        await service.checkAndReserve(
          user,
          'conversation-daily',
          now,
          'Asia/Bangkok',
        );
      }
      await expect(
        service.remaining(user, 'conversation-daily', now, 'Asia/Bangkok'),
      ).resolves.toEqual({ remaining: 0, limit: cap });
      await expect(
        service.checkAndReserve(
          user,
          'conversation-daily',
          now,
          'Asia/Bangkok',
        ),
      ).rejects.toMatchObject({ code: 'QUOTA-001', status: 402 });
      expect(
        store.counters.get(
          service.periodKey(
            user.userId,
            'conversation-daily',
            now,
            'Asia/Bangkok',
          ),
        ),
      ).toBe(cap);
      await expect(
        service.remaining(
          user,
          'conversation-daily',
          new Date('2026-06-16T17:00:00Z'),
          'Asia/Bangkok',
        ),
      ).resolves.toEqual({ remaining: cap, limit: cap });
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

      // limit 0 → rejected before any counter write, so the counter stays 0.
      const key = service.periodKey('u1', 'affirmation_regen', now, 'UTC');
      expect(store.counters.get(key) ?? 0).toBe(0);
      expect(store.decr).not.toHaveBeenCalled();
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

  describe('quota-monthly-bucket (rectification-monthly)', () => {
    it('uses a YYYYMM key (not YYYYMMDD) for a monthly task type', () => {
      const { service } = makeFreeService();
      const now = new Date('2026-06-16T10:00:00.000Z');
      const key = service.periodKey('u1', 'rectification-monthly', now, 'UTC');
      expect(key).toBe('quota:u1:rectification-monthly:202606');
    });

    it('keeps the same key across different days within the same TZ-month', () => {
      const { service } = makeFreeService();
      const dayEarly = new Date('2026-06-01T10:00:00.000Z');
      const dayLate = new Date('2026-06-30T10:00:00.000Z');
      expect(
        service.periodKey('u1', 'rectification-monthly', dayEarly, 'UTC'),
      ).toBe(service.periodKey('u1', 'rectification-monthly', dayLate, 'UTC'));
    });

    it('changes the key across a TZ-month boundary', () => {
      const { service } = makeFreeService();
      const june = new Date('2026-06-30T10:00:00.000Z');
      const july = new Date('2026-07-01T10:00:00.000Z');
      expect(
        service.periodKey('u1', 'rectification-monthly', june, 'UTC'),
      ).not.toBe(service.periodKey('u1', 'rectification-monthly', july, 'UTC'));
    });

    it('throws QUOTA-001 (402) for a Free user (limit 0) and leaves the counter net-unchanged', async () => {
      const { service, store } = makeFreeService();
      const now = new Date('2026-06-16T10:00:00.000Z');

      try {
        await service.checkAndReserve(freeUser, 'rectification-monthly', now);
        throw new Error('expected rejection');
      } catch (err) {
        expect(err).toBeInstanceOf(AppException);
        expect((err as AppException).code).toBe('QUOTA-001');
        expect((err as AppException).getStatus()).toBe(402);
      }

      const key = service.periodKey('u1', 'rectification-monthly', now, 'UTC');
      expect(store.counters.get(key) ?? 0).toBe(0);
    });

    it('honors the Pro 1/month boundary (0→ok, 1→reject)', async () => {
      const { service, store } = makePremiumService();
      const now = new Date('2026-06-16T10:00:00.000Z');

      await expect(
        service.checkAndReserve(premiumUser, 'rectification-monthly', now),
      ).resolves.toBeUndefined();
      await expect(
        service.checkAndReserve(premiumUser, 'rectification-monthly', now),
      ).rejects.toBeInstanceOf(AppException);

      const key = service.periodKey('u2', 'rectification-monthly', now, 'UTC');
      expect(store.counters.get(key)).toBe(1);
    });

    it('sets a TTL (end-of-month) on the key when a reservation succeeds', async () => {
      const { service, store } = makePremiumService();
      const now = new Date('2026-06-16T10:00:00.000Z');
      await service.checkAndReserve(premiumUser, 'rectification-monthly', now);
      expect(store.expire).toHaveBeenCalled();
      const [, ttlSeconds] = store.expire.mock.calls[0];
      // Remaining days in June from the 16th (14 full days) up to 31 days total,
      // so TTL must exceed 1 day but stay under 31 days.
      expect(ttlSeconds).toBeGreaterThan(SECONDS_PER_DAY);
      expect(ttlSeconds).toBeLessThan(31 * SECONDS_PER_DAY);
    });
  });

  describe('resetsAt / shortened non-production period', () => {
    const makeServiceWithEnv = (nodeEnv: string) => {
      const store = makeStore();
      const entitlement: jest.Mocked<EntitlementReader> = {
        isPremium: jest.fn().mockResolvedValue(true),
        getTier: jest.fn().mockResolvedValue('pro'),
        invalidate: jest.fn(),
      };
      return {
        store,
        service: new QuotaService(store, entitlement, undefined, { nodeEnv }),
      };
    };

    it('reports the 1st of next month as the monthly refill instant in production', () => {
      const { service } = makeServiceWithEnv('production');
      const now = new Date('2026-06-16T10:00:00.000Z');

      expect(
        service.resetsAt('rectification-monthly', now, 'UTC').toISOString(),
      ).toBe('2026-07-01T00:00:00.000Z');
    });

    it('keeps local calendar-month reset outside production', () => {
      const { service } = makeServiceWithEnv('development');
      const now = new Date('2026-06-16T10:02:30.000Z');

      expect(
        service.resetsAt('rectification-monthly', now, 'UTC').toISOString(),
      ).toBe('2026-07-01T00:00:00.000Z');
    });

    it('frees a spent allowance only once the local calendar month rolls over', async () => {
      const { service } = makeServiceWithEnv('development');
      const spentAt = new Date('2026-06-16T10:00:00.000Z');

      await service.checkAndReserve(
        premiumUser,
        'rectification-monthly',
        spentAt,
      );
      await expect(
        service.checkAndReserve(
          premiumUser,
          'rectification-monthly',
          new Date('2026-06-16T10:04:59.000Z'),
        ),
      ).rejects.toBeInstanceOf(AppException);
      await expect(
        service.checkAndReserve(
          premiumUser,
          'rectification-monthly',
          new Date('2026-07-01T00:00:00.000Z'),
        ),
      ).resolves.toBeUndefined();
    });

    it('leaves the daily task types on their real cadence outside production', () => {
      const { service } = makeServiceWithEnv('development');
      const now = new Date('2026-06-16T10:00:00.000Z');

      expect(service.resetsAt('story', now, 'UTC').toISOString()).toBe(
        '2026-06-17T00:00:00.000Z',
      );
    });

    it('keeps production cadence when no config is bound at all (unit specs, non-API processes)', () => {
      const { service } = makeFreeService();
      const now = new Date('2026-06-16T10:00:00.000Z');

      expect(
        service.resetsAt('rectification-monthly', now, 'UTC').toISOString(),
      ).toBe('2026-07-01T00:00:00.000Z');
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

  describe('transaction-aware reservation/refund', () => {
    // `conversation-daily` is entitlement-scoped (QUOTA_OWNER), so `reserve`
    // now also probes for an owned lineage through this same transaction —
    // give it a minimal EntityManager-shaped `getConnection`/
    // `getTransactionContext` (resolving no lineage) so that probe doesn't
    // throw; these tests are about transaction FORWARDING, not lineage
    // resolution.
    const makeNoLineageTx = () => ({
      name: 'caller transaction',
      getConnection: () => ({ execute: jest.fn(async () => []) }),
      getTransactionContext: () => ({}),
    });

    it('forwards the caller transaction to reserve store operations and returns the quota key', async () => {
      const { service, store } = makePremiumService();
      const tx = makeNoLineageTx();
      const now = new Date('2026-06-16T10:00:00.000Z');

      const key = await service.reserve(
        premiumUser,
        'conversation-daily',
        tx as never,
        now,
        'UTC',
      );

      expect(key).toBe('quota:u2:conversation-daily:20260616');
      expect(store.incr).toHaveBeenCalledWith(key, tx);
      expect(store.expire).toHaveBeenCalledWith(key, expect.any(Number), tx);
    });

    it('refunds the exact stored quota key through the caller transaction', async () => {
      const { service, store } = makePremiumService();
      const tx = { name: 'caller transaction' };
      const storedKey = 'quota:u2:conversation-daily:20260615';

      await service.refundByKey(
        {
          userId: premiumUser.userId,
          taskType: 'conversation-daily',
          quotaKey: storedKey,
          idempotencyKey: 'assistant-1',
        },
        tx as never,
      );

      expect(store.decr).toHaveBeenCalledWith(storedKey, tx);
    });

    it('forwards the caller transaction when releasing a rejected reservation', async () => {
      const { service, store } = makePremiumService();
      const tx = makeNoLineageTx();
      const now = new Date('2026-06-16T10:00:00.000Z');

      // Fill the tier's allowance exactly, whatever it is currently
      // configured to be, so this test proves the release behavior rather
      // than restating the limit table (which has changed under it before).
      const { limit } = await service.remaining(
        premiumUser,
        'conversation-daily',
        now,
        'UTC',
      );
      for (let i = 0; i < limit; i++) {
        await service.reserve(
          premiumUser,
          'conversation-daily',
          tx as never,
          now,
          'UTC',
        );
      }

      await expect(
        service.reserve(
          premiumUser,
          'conversation-daily',
          tx as never,
          now,
          'UTC',
        ),
      ).rejects.toBeInstanceOf(AppException);

      expect(store.decr).toHaveBeenCalledWith(
        'quota:u2:conversation-daily:20260616',
        tx,
      );
    });
  });

  // These assert the arithmetic `remaining` performs against whatever limit
  // the tier resolves to, not the limit values themselves — the table is a
  // product decision that has been retuned mid-flight before, and restating
  // it here only produced failures that outlived the change.
  describe('remaining', () => {
    it('allows three daily conversations for free and eight for pro', async () => {
      const { service: freeService } = makeFreeService();
      const { service: proService } = makePremiumService();

      await expect(
        freeService.remaining(freeUser, 'conversation-daily'),
      ).resolves.toEqual({ remaining: 3, limit: 3 });
      await expect(
        proService.remaining(premiumUser, 'conversation-daily'),
      ).resolves.toEqual({ remaining: 8, limit: 8 });
    });

    it('reports the full tier limit before anything is reserved', async () => {
      const { service } = makeFreeService();

      const { remaining, limit } = await service.remaining(
        freeUser,
        'conversation-daily',
      );

      expect(remaining).toBe(limit);
    });

    it('drops by one once a slot is reserved', async () => {
      const { service } = makeFreeService();
      const { limit } = await service.remaining(freeUser, 'conversation-daily');
      await service.checkAndReserve(freeUser, 'conversation-daily');

      await expect(
        service.remaining(freeUser, 'conversation-daily'),
      ).resolves.toEqual({ remaining: limit - 1, limit });
    });

    it('reports the premium limit for a pro user, which outranks the free one', async () => {
      const { service: freeService } = makeFreeService();
      const { service } = makePremiumService();
      const { limit: freeLimit } = await freeService.remaining(
        freeUser,
        'conversation-daily',
      );
      await service.checkAndReserve(premiumUser, 'conversation-daily');

      const { remaining, limit } = await service.remaining(
        premiumUser,
        'conversation-daily',
      );

      expect(limit).toBeGreaterThan(freeLimit);
      expect(remaining).toBe(limit - 1);
    });

    it('never reports a negative remaining count', async () => {
      const { store, service } = makeFreeService();
      const { limit } = await service.remaining(freeUser, 'conversation-daily');
      // Overshoot the cap, the state a mid-flight limit reduction leaves
      // behind for a user who had already spent more than the new limit.
      store.counters.set(
        service.periodKey('u1', 'conversation-daily'),
        limit + 5,
      );

      await expect(
        service.remaining(freeUser, 'conversation-daily'),
      ).resolves.toEqual({ remaining: 0, limit });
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

  // Task 3 — `quota:{quotaSubjectId}:...` key format (database reference M2).
  describe('subject-keyed counters', () => {
    const SUBJECT_ID = '11111111-1111-1111-1111-111111111111';

    const makeSubjectService = (subjectId: string | null) => {
      const store = makeStore();
      const entitlement: jest.Mocked<EntitlementReader> = {
        isPremium: jest.fn().mockResolvedValue(true),
        getTier: jest.fn().mockResolvedValue('pro'),
        invalidate: jest.fn(),
      };
      const execute = jest.fn(async () => [{ quota_subject_id: subjectId }]);
      const em = { getConnection: () => ({ execute }) };
      return {
        store,
        execute,
        service: new QuotaService(store, entitlement, em, {}),
      };
    };

    it("regression — split_part(key, ':', 4) still isolates the bucket for the new format (segment 4, no embedded colon)", () => {
      const { service } = makeSubjectService(SUBJECT_ID);
      const key = service.periodKey(
        SUBJECT_ID,
        'story',
        new Date('2026-06-16T00:00:00Z'),
        'UTC',
      );

      // split_part(key, ':', 4) ≡ key.split(':')[3] (1-indexed vs 0-indexed).
      const bucket = key.split(':')[3];
      expect(bucket).toBe('20260616');
      expect(key.split(':')).toHaveLength(4);
    });

    it('delete → re-register — a new userId sharing the old quota subject sees the usage already spent', async () => {
      const { service } = makeSubjectService(SUBJECT_ID);
      const now = new Date('2026-06-16T00:00:00Z');

      await service.checkAndReserve({ userId: 'u-old' }, 'story', now, 'UTC');

      // Re-registering mints a new userId, but linkAccount hands it the SAME
      // quota subject — so the counter must not start over.
      await expect(
        service.remaining({ userId: 'u-new' }, 'story', now, 'UTC'),
      ).resolves.toEqual({ remaining: 0, limit: 1 });
      await expect(
        service.checkAndReserve({ userId: 'u-new' }, 'story', now, 'UTC'),
      ).rejects.toMatchObject({ code: 'QUOTA-002' });
    });

    it('reserve writes to the subject key, not the legacy user key', async () => {
      const { store, service } = makeSubjectService(SUBJECT_ID);
      const now = new Date('2026-06-16T00:00:00Z');
      // Caller-owned transaction (e.g. conversation.service.ts) — the lookup
      // must go through IT, not the ambient `em`, to read-your-own-writes.
      const tx = {
        getConnection: () => ({
          execute: jest.fn(async () => [{ quota_subject_id: SUBJECT_ID }]),
        }),
        getTransactionContext: () => ({}),
      };

      const key = await service.reserve(
        { userId: 'u1' },
        'story',
        tx as never,
        now,
        'UTC',
      );

      expect(key).toBe(`quota:${SUBJECT_ID}:story:20260616`);
      expect(store.incr).toHaveBeenCalledWith(key, tx);
    });

    it('the user has no resolved subject yet — falls back to the legacy key', async () => {
      const { store, service } = makeSubjectService(null);
      const now = new Date('2026-06-16T00:00:00Z');
      const tx = {
        getConnection: () => ({
          execute: jest.fn(async () => [{ quota_subject_id: null }]),
        }),
        getTransactionContext: () => ({}),
      };

      const key = await service.reserve(
        { userId: 'u1' },
        'story',
        tx as never,
        now,
        'UTC',
      );

      expect(key).toBe('quota:u1:story:20260616');
      expect(store.incr).toHaveBeenCalledWith(key, tx);
    });

    it('dual-read — remaining() reads the subject key first', async () => {
      const { store, service } = makeSubjectService(SUBJECT_ID);
      const now = new Date('2026-06-16T00:00:00Z');
      store.counters.set(`quota:${SUBJECT_ID}:story:20260616`, 1);

      const result = await service.remaining(
        { userId: 'u1' },
        'story',
        now,
        'UTC',
      );

      expect(result).toEqual({ remaining: 0, limit: 1 });
    });

    it('dual-read — remaining() falls back to the legacy key when the subject key has no usage yet', async () => {
      const { store, service } = makeSubjectService(SUBJECT_ID);
      const now = new Date('2026-06-16T00:00:00Z');
      // Usage recorded before the migration, under the legacy key only.
      store.counters.set('quota:u1:story:20260616', 1);

      const result = await service.remaining(
        { userId: 'u1' },
        'story',
        now,
        'UTC',
      );

      expect(result).toEqual({ remaining: 0, limit: 1 });
    });

    it('refund accepts BOTH the legacy and subject-keyed formats — refund is format-agnostic', async () => {
      const { store } = makeSubjectService(SUBJECT_ID);
      const entitlement: jest.Mocked<EntitlementReader> = {
        isPremium: jest.fn().mockResolvedValue(true),
        getTier: jest.fn().mockResolvedValue('pro'),
        invalidate: jest.fn(),
      };
      const service = new QuotaService(store, entitlement);

      await service.refund('quota:u1:story:20260616', {} as never);
      await service.refund(`quota:${SUBJECT_ID}:story:20260616`, {} as never);

      expect(store.decr).toHaveBeenCalledWith('quota:u1:story:20260616', {});
      expect(store.decr).toHaveBeenCalledWith(
        `quota:${SUBJECT_ID}:story:20260616`,
        {},
      );
    });
  });

  // Entitlement-scoped quota ownership (design doc:
  // docs/specs/planning/entitlement-quota-ownership/entitlement-quota-ownership-2026-09-29-brainstorm.md).
  // `story`/`affirmation_regen`/`rectification-monthly`/`conversation-daily`
  // are all Pro benefits (QUOTA_OWNER), so their counters key on the
  // `subscription_lineages.id` the caller currently owns, not on `userId` —
  // this is what stops "consume quota -> delete -> new account -> restore
  // the same purchase -> fresh quota".
  describe('entitlement-scoped counters (QUOTA_OWNER)', () => {
    const LINEAGE_ID = '22222222-2222-2222-2222-222222222222';
    const OTHER_LINEAGE_ID = '33333333-3333-3333-3333-333333333333';

    // `lineageId: undefined` means "owns no lineage" (the raw SQL resolves
    // no row). `legacySubjectId` feeds the pre-existing `users.quota_subject_id`
    // fallback so the two lookups can be told apart even though both go
    // through the same mocked `execute`.
    const makeEntitlementService = (
      opts: {
        lineageId?: string | null;
        legacySubjectId?: string | null;
      } = {},
    ) => {
      const store = makeStore();
      const entitlement: jest.Mocked<EntitlementReader> = {
        isPremium: jest.fn().mockResolvedValue(true),
        getTier: jest.fn().mockResolvedValue('pro'),
        invalidate: jest.fn(),
      };
      const execute = jest.fn(async (sql: string) => {
        if (sql.includes('subscription_lineages')) {
          const id = opts.lineageId ?? null;
          return id ? [{ id }] : [];
        }
        return [{ quota_subject_id: opts.legacySubjectId ?? null }];
      });
      const em = { getConnection: () => ({ execute }) };
      return {
        store,
        execute,
        service: new QuotaService(store, entitlement, em, {}),
      };
    };

    it('keys the reservation on the owned lineage id, not the userId', async () => {
      const { store, service } = makeEntitlementService({
        lineageId: LINEAGE_ID,
      });
      const now = new Date('2026-06-16T00:00:00Z');

      await service.checkAndReserve({ userId: 'u1' }, 'story', now, 'UTC');

      const key = service.periodKey(LINEAGE_ID, 'story', now, 'UTC');
      expect(key).toBe(`quota:${LINEAGE_ID}:story:20260616`);
      expect(store.counters.get(key)).toBe(1);
      expect(store.counters.has('quota:u1:story:20260616')).toBe(false);
    });

    it('resolves the owned lineage with a deterministic, ascending-id-ordered, single-row query', async () => {
      const { execute, service } = makeEntitlementService({
        lineageId: LINEAGE_ID,
      });
      const now = new Date('2026-06-16T00:00:00Z');

      await service.checkAndReserve({ userId: 'u1' }, 'story', now, 'UTC');

      const lineageCall = execute.mock.calls.find(([sql]) =>
        sql.includes('subscription_lineages'),
      );
      expect(lineageCall).toBeDefined();
      const [sql, params] = lineageCall as [string, unknown[]];
      expect(sql.toLowerCase()).toContain('order by id');
      expect(sql.toLowerCase()).toContain('limit 1');
      expect(params).toEqual(['u1']);
    });

    it('a user owning no lineage falls back to the user-subject/legacy key (Free path still works)', async () => {
      const { store, service } = makeEntitlementService({
        lineageId: null,
      });
      const now = new Date('2026-06-16T00:00:00Z');

      await service.checkAndReserve({ userId: 'u1' }, 'story', now, 'UTC');

      const key = service.periodKey('u1', 'story', now, 'UTC');
      expect(key).toBe('quota:u1:story:20260616');
      expect(store.counters.get(key)).toBe(1);
    });

    it('remaining() reads the same key the write path targets (no read/write key divergence)', async () => {
      const { store, service } = makeEntitlementService({
        lineageId: LINEAGE_ID,
      });
      const now = new Date('2026-06-16T00:00:00Z');

      // Usage recorded under the legacy userId key must NOT be what
      // `remaining()` reports once this taskType is entitlement-scoped.
      store.counters.set('quota:u1:story:20260616', 99);
      store.counters.set(`quota:${LINEAGE_ID}:story:20260616`, 1);

      const result = await service.remaining(
        { userId: 'u1' },
        'story',
        now,
        'UTC',
      );

      expect(result).toEqual({ remaining: 0, limit: 1 });
    });

    it('a refund decrements the stored key verbatim, even if the owner changed after the reservation', async () => {
      const { store, service, execute } = makeEntitlementService({
        lineageId: LINEAGE_ID,
      });
      const now = new Date('2026-06-16T00:00:00Z');

      await service.checkAndReserve({ userId: 'u1' }, 'story', now, 'UTC');
      const key = service.periodKey(LINEAGE_ID, 'story', now, 'UTC');
      expect(store.counters.get(key)).toBe(1);

      // Simulate the lineage's ownership moving on before the refund runs —
      // the refund must still decrement the ORIGINAL key, never re-derive one.
      execute.mockImplementation(async (sql: string) =>
        sql.includes('subscription_lineages')
          ? [{ id: OTHER_LINEAGE_ID }]
          : [{ quota_subject_id: null }],
      );

      await service.refundByKey(
        { userId: 'u1', taskType: 'story', quotaKey: key },
        {} as never,
      );

      expect(store.decr).toHaveBeenCalledWith(key, {});
      expect(store.counters.get(key)).toBe(0);
      expect(
        store.counters.get(`quota:${OTHER_LINEAGE_ID}:story:20260616`),
      ).toBe(undefined);
    });

    it('keeps exactly 4 colon-separated segments with the bucket as the 4th (QuotaCleanupTask split_part compatibility)', async () => {
      const { service } = makeEntitlementService({ lineageId: LINEAGE_ID });
      const now = new Date('2026-06-16T00:00:00Z');

      await service.checkAndReserve({ userId: 'u1' }, 'story', now, 'UTC');
      const key = service.periodKey(LINEAGE_ID, 'story', now, 'UTC');

      const segments = key.split(':');
      expect(segments).toHaveLength(4);
      expect(segments[3]).toBe('20260616');
    });
  });
});
