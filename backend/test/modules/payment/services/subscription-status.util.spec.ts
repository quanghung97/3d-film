// @ts-nocheck
import { isSubscriptionActive } from '@/modules/payment/services/subscription-status.util';
import { SubscriptionStatus } from '@/modules/payment/enums';
import type { Subscription } from '@/modules/payment/entities/subscription.entity';

describe('isSubscriptionActive', () => {
  const GRACE_DAYS = 5;
  const now = new Date('2026-08-26T00:00:00.000Z');
  const dayMs = 24 * 60 * 60 * 1000;

  it('returns false when there is no subscription', () => {
    expect(isSubscriptionActive(null, now, GRACE_DAYS)).toBe(false);
  });

  it('#53: an ACTIVE subscription past its own currentPeriodEnd is NOT active at read time', () => {
    const sub = {
      status: SubscriptionStatus.ACTIVE,
      currentPeriodEnd: new Date(now.getTime() - dayMs),
      updatedAt: now,
    } as Subscription;

    expect(isSubscriptionActive(sub, now, GRACE_DAYS)).toBe(false);
  });

  it('#53: a TRIALING subscription past its own currentPeriodEnd is NOT active at read time', () => {
    const sub = {
      status: SubscriptionStatus.TRIALING,
      currentPeriodEnd: new Date(now.getTime() - dayMs),
      updatedAt: now,
    } as Subscription;

    expect(isSubscriptionActive(sub, now, GRACE_DAYS)).toBe(false);
  });

  it('an ACTIVE subscription still inside its currentPeriodEnd is active', () => {
    const sub = {
      status: SubscriptionStatus.ACTIVE,
      currentPeriodEnd: new Date(now.getTime() + dayMs),
      updatedAt: now,
    } as Subscription;

    expect(isSubscriptionActive(sub, now, GRACE_DAYS)).toBe(true);
  });

  it('an ACTIVE subscription with a null currentPeriodEnd (Lifetime) is always active', () => {
    const sub = {
      status: SubscriptionStatus.ACTIVE,
      currentPeriodEnd: null,
      updatedAt: now,
    } as Subscription;

    expect(isSubscriptionActive(sub, now, GRACE_DAYS)).toBe(true);
  });

  it('keeps a past_due subscription active inside the grace window', () => {
    const sub = {
      status: SubscriptionStatus.PAST_DUE,
      currentPeriodEnd: new Date(now.getTime() + dayMs),
      updatedAt: new Date(now.getTime() - 4 * dayMs),
    } as Subscription;

    expect(isSubscriptionActive(sub, now, GRACE_DAYS)).toBe(true);
  });

  it('drops a past_due subscription once past the grace window', () => {
    const sub = {
      status: SubscriptionStatus.PAST_DUE,
      currentPeriodEnd: new Date(now.getTime() + dayMs),
      updatedAt: new Date(now.getTime() - 6 * dayMs),
    } as Subscription;

    expect(isSubscriptionActive(sub, now, GRACE_DAYS)).toBe(false);
  });

  it('keeps a canceled subscription active while still inside the paid period', () => {
    const sub = {
      status: SubscriptionStatus.CANCELED,
      currentPeriodEnd: new Date(now.getTime() + dayMs),
      updatedAt: now,
    } as Subscription;

    expect(isSubscriptionActive(sub, now, GRACE_DAYS)).toBe(true);
  });

  it('drops a canceled subscription once past its paid period', () => {
    const sub = {
      status: SubscriptionStatus.CANCELED,
      currentPeriodEnd: new Date(now.getTime() - dayMs),
      updatedAt: now,
    } as Subscription;

    expect(isSubscriptionActive(sub, now, GRACE_DAYS)).toBe(false);
  });

  it('returns false for an expired subscription regardless of currentPeriodEnd', () => {
    const sub = {
      status: SubscriptionStatus.EXPIRED,
      currentPeriodEnd: new Date(now.getTime() + dayMs),
      updatedAt: now,
    } as Subscription;

    expect(isSubscriptionActive(sub, now, GRACE_DAYS)).toBe(false);
  });
});
