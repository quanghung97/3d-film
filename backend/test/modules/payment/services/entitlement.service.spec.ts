// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { EntitlementService } from '@/modules/payment/services/entitlement.service';
import { PaymentStateService } from '@/modules/payment/services/payment-state.service';
import { SubscriptionStatus } from '@/modules/payment/enums';
import { PaymentEnvironment } from '@common/enums';
import type { AppConfig } from '@/config/app.config';

describe('EntitlementService', () => {
  const GRACE_DAYS = 5;
  let service: EntitlementService;
  let find: jest.Mock;

  const config = {
    payment: {
      environment: PaymentEnvironment.SANDBOX,
      gracePeriodDays: GRACE_DAYS,
    },
  } as unknown as AppConfig;

  const dayMs = 24 * 60 * 60 * 1000;

  beforeEach(async () => {
    find = jest.fn();

    const moduleRef = await Test.createTestingModule({
      providers: [
        EntitlementService,
        { provide: EntityManager, useValue: { find } },
        { provide: 'APP_CONFIG', useValue: config },
      ],
    }).compile();

    service = moduleRef.get(EntitlementService);
  });

  it('returns false for user with no subscription', async () => {
    find.mockResolvedValue([]);

    await expect(service.isPremium('u1')).resolves.toBe(false);
  });

  it('returns true for active subscription within period', async () => {
    find.mockResolvedValue([
      {
        status: SubscriptionStatus.ACTIVE,
        currentPeriodEnd: new Date(Date.now() + dayMs),
        updatedAt: new Date(),
      },
    ]);

    await expect(service.isPremium('u1')).resolves.toBe(true);
  });

  it('returns true for trialing subscription', async () => {
    find.mockResolvedValue([
      {
        status: SubscriptionStatus.TRIALING,
        currentPeriodEnd: new Date(Date.now() + dayMs),
        updatedAt: new Date(),
      },
    ]);

    await expect(service.isPremium('u1')).resolves.toBe(true);
  });

  it('keeps a past_due subscription premium INSIDE the configured grace window', async () => {
    find.mockResolvedValue([
      {
        status: SubscriptionStatus.PAST_DUE,
        currentPeriodEnd: new Date(Date.now() + dayMs),
        updatedAt: new Date(Date.now() - 4 * dayMs),
      },
    ]);

    await expect(service.isPremium('u1')).resolves.toBe(true);
  });

  it('drops premium once past the configured grace window', async () => {
    find.mockResolvedValue([
      {
        status: SubscriptionStatus.PAST_DUE,
        currentPeriodEnd: new Date(Date.now() + dayMs),
        updatedAt: new Date(Date.now() - 6 * dayMs),
      },
    ]);

    await expect(service.isPremium('u1')).resolves.toBe(false);
  });

  it('returns false for expired subscription even if currentPeriodEnd is in future', async () => {
    find.mockResolvedValue([
      {
        status: SubscriptionStatus.EXPIRED,
        currentPeriodEnd: new Date(Date.now() + dayMs),
        updatedAt: new Date(),
      },
    ]);

    await expect(service.isPremium('u1')).resolves.toBe(false);
  });

  it('keeps a canonical free Store state authoritative over a legacy lifetime row', async () => {
    const paymentState = {
      getSnapshot: jest.fn().mockResolvedValue({
        entitlement: { plan: 'free' },
        subscription: {
          provider: 'google',
          status: 'expired',
        },
      }),
    };
    const moduleRef = await Test.createTestingModule({
      providers: [
        EntitlementService,
        { provide: EntityManager, useValue: { find } },
        { provide: 'APP_CONFIG', useValue: config },
        { provide: PaymentStateService, useValue: paymentState },
      ],
    }).compile();
    const canonicalService = moduleRef.get(EntitlementService);
    find.mockResolvedValue([
      {
        planId: 'p_lifetime',
        status: SubscriptionStatus.ACTIVE,
        currentPeriodEnd: new Date(Date.now() + dayMs),
        updatedAt: new Date(),
      },
    ]);

    await expect(canonicalService.getTier('u1')).resolves.toBe('free');
    expect(paymentState.getSnapshot).toHaveBeenCalledWith('u1');
    expect(find).not.toHaveBeenCalled();
  });

  it('keeps a canceled subscription premium while still inside the paid period', async () => {
    find.mockResolvedValue([
      {
        status: SubscriptionStatus.CANCELED,
        currentPeriodEnd: new Date(Date.now() + dayMs),
        updatedAt: new Date(),
      },
    ]);

    await expect(service.isPremium('u1')).resolves.toBe(true);
  });

  it('caches isPremium within the TTL and only queries DB on a miss', async () => {
    find.mockResolvedValue([
      {
        status: SubscriptionStatus.ACTIVE,
        currentPeriodEnd: new Date(Date.now() + dayMs),
        updatedAt: new Date(),
      },
    ]);

    await service.isPremium('u1'); // DB hit
    await service.isPremium('u1'); // cache hit

    expect(find).toHaveBeenCalledTimes(1);
  });

  it('invalidate clears the cache so the next call re-queries the DB', async () => {
    find.mockResolvedValue([
      {
        status: SubscriptionStatus.ACTIVE,
        currentPeriodEnd: new Date(Date.now() + dayMs),
        updatedAt: new Date(),
      },
    ]);

    await service.isPremium('u1'); // DB hit (1)
    await service.invalidate('u1');
    await service.isPremium('u1'); // re-query after invalidation (2)

    expect(find).toHaveBeenCalledTimes(2);
  });

  it('F3: keeps a past_due subscription premium past currentPeriodEnd but inside grace', async () => {
    find.mockResolvedValue([
      {
        status: SubscriptionStatus.PAST_DUE,
        // currentPeriodEnd already in the past — was previously filtered out
        currentPeriodEnd: new Date(Date.now() - dayMs),
        updatedAt: new Date(Date.now() - 4 * dayMs),
      },
    ]);

    await expect(service.isPremium('u1')).resolves.toBe(true);
  });

  describe('getTier (HIGH-22 shared cache)', () => {
    it('returns free with no Plan lookup when there is no active subscription', async () => {
      find.mockResolvedValueOnce([]); // Subscription lookup only

      await expect(service.getTier('u1')).resolves.toBe('free');
      expect(find).toHaveBeenCalledTimes(1);
    });

    it('returns pro for an active subscription on a non-lifetime plan', async () => {
      const sub = {
        planId: 'p_monthly',
        status: SubscriptionStatus.ACTIVE,
        currentPeriodEnd: new Date(Date.now() + dayMs),
        updatedAt: new Date(),
      };
      find
        .mockResolvedValueOnce([sub]) // Subscription lookup
        .mockResolvedValueOnce([{ id: 'p_monthly', slug: 'monthly' }]); // Plan lookup

      await expect(service.getTier('u1')).resolves.toBe('pro');
    });

    it('returns lifetime for an active subscription on the lifetime plan', async () => {
      const sub = {
        planId: 'p_lifetime',
        status: SubscriptionStatus.ACTIVE,
        currentPeriodEnd: new Date(Date.now() + dayMs),
        updatedAt: new Date(),
      };
      find
        .mockResolvedValueOnce([sub])
        .mockResolvedValueOnce([{ id: 'p_lifetime', slug: 'lifetime' }]);

      await expect(service.getTier('u1')).resolves.toBe('lifetime');
    });

    it('reuses the subscription resolved by a prior isPremium() call — no second Subscription query', async () => {
      const sub = {
        planId: 'p_monthly',
        status: SubscriptionStatus.ACTIVE,
        currentPeriodEnd: new Date(Date.now() + dayMs),
        updatedAt: new Date(),
      };
      find
        .mockResolvedValueOnce([sub]) // Subscription lookup (isPremium)
        .mockResolvedValueOnce([{ id: 'p_monthly', slug: 'monthly' }]); // Plan lookup (getTier)

      await service.isPremium('u1');
      await service.getTier('u1');

      // Only 2 total calls: 1 Subscription lookup (shared) + 1 Plan lookup —
      // getTier did NOT re-query Subscription.
      expect(find).toHaveBeenCalledTimes(2);
    });

    it('caches the resolved tier itself — a repeat getTier() within the TTL costs zero DB round trips', async () => {
      const sub = {
        planId: 'p_monthly',
        status: SubscriptionStatus.ACTIVE,
        currentPeriodEnd: new Date(Date.now() + dayMs),
        updatedAt: new Date(),
      };
      find
        .mockResolvedValueOnce([sub])
        .mockResolvedValueOnce([{ id: 'p_monthly', slug: 'monthly' }]);

      await service.getTier('u1'); // 2 calls (Subscription + Plan)
      await service.getTier('u1'); // cached — 0 more calls

      expect(find).toHaveBeenCalledTimes(2);
    });
  });

  describe('resolveActiveSubscription (HIGH-28 lifetime priority)', () => {
    it('prefers the lifetime-plan subscription even when its currentPeriodEnd is earlier', async () => {
      const legacySub = {
        planId: 'p_legacy',
        status: SubscriptionStatus.ACTIVE,
        currentPeriodEnd: new Date(Date.now() + 30 * dayMs), // later end
        updatedAt: new Date(),
      };
      const lifetimeSub = {
        planId: 'p_lifetime',
        status: SubscriptionStatus.ACTIVE,
        currentPeriodEnd: new Date(Date.now() + dayMs), // earlier end
        updatedAt: new Date(),
      };
      find
        .mockResolvedValueOnce([legacySub, lifetimeSub]) // Subscription lookup
        .mockResolvedValueOnce([
          { id: 'p_legacy', slug: 'monthly' },
          { id: 'p_lifetime', slug: 'lifetime' },
        ]); // batched Plan lookup

      const resolved = await service.resolveActiveSubscription('u1');
      expect(resolved).toBe(lifetimeSub);
    });

    it('falls back to the highest currentPeriodEnd when neither active subscription is lifetime', async () => {
      const subA = {
        planId: 'pA',
        status: SubscriptionStatus.ACTIVE,
        currentPeriodEnd: new Date(Date.now() + dayMs),
        updatedAt: new Date(),
      };
      const subB = {
        planId: 'pB',
        status: SubscriptionStatus.ACTIVE,
        currentPeriodEnd: new Date(Date.now() + 10 * dayMs),
        updatedAt: new Date(),
      };
      find.mockResolvedValueOnce([subA, subB]).mockResolvedValueOnce([
        { id: 'pA', slug: 'monthly' },
        { id: 'pB', slug: 'yearly' },
      ]);

      const resolved = await service.resolveActiveSubscription('u1');
      expect(resolved).toBe(subB);
    });
  });
});
