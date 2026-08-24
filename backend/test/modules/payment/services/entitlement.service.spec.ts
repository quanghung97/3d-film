// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { EntitlementService } from '@/modules/payment/services/entitlement.service';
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
});
