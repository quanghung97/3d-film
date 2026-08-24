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
  let findOne: jest.Mock;

  const config = {
    payment: {
      environment: PaymentEnvironment.SANDBOX,
      gracePeriodDays: GRACE_DAYS,
    },
  } as unknown as AppConfig;

  const dayMs = 24 * 60 * 60 * 1000;

  beforeEach(async () => {
    findOne = jest.fn();

    const moduleRef = await Test.createTestingModule({
      providers: [
        EntitlementService,
        { provide: EntityManager, useValue: { findOne } },
        { provide: 'APP_CONFIG', useValue: config },
      ],
    }).compile();

    service = moduleRef.get(EntitlementService);
  });

  it('returns false for user with no subscription', async () => {
    findOne.mockResolvedValue(null);

    await expect(service.isPremium('u1')).resolves.toBe(false);
  });

  it('returns true for active subscription within period', async () => {
    findOne.mockResolvedValue({
      status: SubscriptionStatus.ACTIVE,
      currentPeriodEnd: new Date(Date.now() + dayMs),
      updatedAt: new Date(),
    });

    await expect(service.isPremium('u1')).resolves.toBe(true);
  });

  it('returns true for trialing subscription', async () => {
    findOne.mockResolvedValue({
      status: SubscriptionStatus.TRIALING,
      currentPeriodEnd: new Date(Date.now() + dayMs),
      updatedAt: new Date(),
    });

    await expect(service.isPremium('u1')).resolves.toBe(true);
  });

  it('keeps a past_due subscription premium INSIDE the configured grace window', async () => {
    findOne.mockResolvedValue({
      status: SubscriptionStatus.PAST_DUE,
      currentPeriodEnd: new Date(Date.now() + dayMs),
      updatedAt: new Date(Date.now() - 4 * dayMs),
    });

    await expect(service.isPremium('u1')).resolves.toBe(true);
  });

  it('drops premium once past the configured grace window', async () => {
    findOne.mockResolvedValue({
      status: SubscriptionStatus.PAST_DUE,
      currentPeriodEnd: new Date(Date.now() + dayMs),
      updatedAt: new Date(Date.now() - 6 * dayMs),
    });

    await expect(service.isPremium('u1')).resolves.toBe(false);
  });

  it('keeps a canceled subscription premium while its paid period is still running', async () => {
    findOne.mockResolvedValue({
      status: SubscriptionStatus.CANCELED,
      currentPeriodEnd: new Date(Date.now() + dayMs),
      updatedAt: new Date(),
    });

    await expect(service.isPremium('u1')).resolves.toBe(true);
  });

  it('returns false for expired subscription even if currentPeriodEnd is in future', async () => {
    findOne.mockResolvedValue({
      status: SubscriptionStatus.EXPIRED,
      currentPeriodEnd: new Date(Date.now() + dayMs),
      updatedAt: new Date(),
    });

    await expect(service.isPremium('u1')).resolves.toBe(false);
  });

  it('queries DB on every isPremium call (no cache)', async () => {
    findOne.mockResolvedValue({
      status: SubscriptionStatus.ACTIVE,
      currentPeriodEnd: new Date(Date.now() + dayMs),
      updatedAt: new Date(),
    });

    await service.isPremium('u1');
    await service.isPremium('u1');

    expect(findOne).toHaveBeenCalledTimes(2);
  });

  it('invalidate is a no-op (does not throw)', async () => {
    await expect(service.invalidate('u1')).resolves.toBeUndefined();
  });

  describe('getTier (entitlement-get-tier)', () => {
    it('returns free for a user with no active subscription', async () => {
      findOne.mockResolvedValueOnce(null);

      await expect(service.getTier('u1')).resolves.toBe('free');
    });

    it('returns pro for an active subscription on a non-lifetime plan', async () => {
      findOne
        .mockResolvedValueOnce({
          status: SubscriptionStatus.ACTIVE,
          currentPeriodEnd: new Date(Date.now() + dayMs),
          updatedAt: new Date(),
          planId: 'plan-pro',
        })
        .mockResolvedValueOnce({ id: 'plan-pro', slug: 'pro_monthly' });

      await expect(service.getTier('u1')).resolves.toBe('pro');
    });

    it('returns lifetime for an active subscription on the lifetime plan', async () => {
      findOne
        .mockResolvedValueOnce({
          status: SubscriptionStatus.ACTIVE,
          currentPeriodEnd: new Date(Date.now() + dayMs),
          updatedAt: new Date(),
          planId: 'plan-lifetime',
        })
        .mockResolvedValueOnce({ id: 'plan-lifetime', slug: 'lifetime' });

      await expect(service.getTier('u1')).resolves.toBe('lifetime');
    });

    it('fails safe to pro when the subscription plan row is missing', async () => {
      findOne
        .mockResolvedValueOnce({
          status: SubscriptionStatus.ACTIVE,
          currentPeriodEnd: new Date(Date.now() + dayMs),
          updatedAt: new Date(),
          planId: 'plan-missing',
        })
        .mockResolvedValueOnce(null);

      await expect(service.getTier('u1')).resolves.toBe('pro');
    });
  });
});
