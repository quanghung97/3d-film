// @ts-nocheck
import { jest } from '@jest/globals';
import { QuotaService } from '@/common/quota/quota.service';
import { User } from '@/modules/users/entities/user.entity';

async function loadPaymentStateService() {
  try {
    return await import('@/modules/payment/services/payment-state.service');
  } catch {
    return null;
  }
}

function canonicalSubscription(overrides = {}) {
  return {
    id: 'sub-1',
    provider: 'apple',
    lineageId: 'lineage-1',
    userId: 'user-1',
    currentProductId: 'com.geniport.astara.monthly',
    billingPeriod: 'monthly',
    status: 'active',
    currentPeriodStart: new Date('2026-09-01T00:00:00.000Z'),
    currentPeriodEnd: new Date('2026-10-01T00:00:00.000Z'),
    autoRenewing: true,
    pendingProductId: undefined,
    pendingEffectiveAt: undefined,
    storeSnapshotAt: new Date('2026-09-12T00:00:00.000Z'),
    isEntitling: true,
    ...overrides,
  };
}

/** Quota reader stub for the tests that assert Store projection only. */
function quotaStub(remaining = 1, limit = 1) {
  return { remaining: jest.fn().mockResolvedValue({ remaining, limit }) };
}

describe('PaymentStateService', () => {
  beforeEach(() => {
    jest.spyOn(Date, 'now').mockReturnValue(new Date('2026-09-02').getTime());
  });
  afterEach(() => {
    jest.restoreAllMocks();
  });

  it.each([
    ['ended', '2026-08-01', '2026-08-04'],
    ['ending exactly now', '2026-08-30', '2026-09-02'],
    ['not started', '2026-09-03', '2026-09-06'],
  ])(
    'does not expose a conversion identity for an %s trial despite stale active status',
    async (_, start, end) => {
      const { PaymentStateService } = await loadPaymentStateService();
      const em = {
        findOne: jest.fn().mockResolvedValue({ timezone: 'UTC' }),
        find: jest
          .fn()
          .mockResolvedValue([
            canonicalSubscription({
              trialStart: new Date(start),
              trialEnd: new Date(end),
            }),
          ]),
      };
      const result = await new PaymentStateService(em, quotaStub()).getSnapshot(
        'user-1',
      );
      expect(result.subscription).toMatchObject({
        isTrial: false,
        trialEndsAt: null,
        trialStartEventId: null,
      });
      expect(result.entitlement.plan).toBe('pro');
    },
  );

  it('returns a stable opaque trial event ID across replay and trial end extensions', async () => {
    const { PaymentStateService } = await loadPaymentStateService();
    const subscription = canonicalSubscription({
      trialStart: new Date('2026-09-01'),
      trialEnd: new Date('2026-09-04'),
    });
    const em = {
      findOne: jest.fn().mockResolvedValue({ timezone: 'UTC' }),
      find: jest.fn().mockResolvedValue([subscription]),
    };
    const service = new PaymentStateService(em, quotaStub());
    const first = (await service.getSnapshot('user-1')).subscription
      .trialStartEventId;
    expect(first).toMatch(/^[a-f0-9]{64}$/);
    subscription.trialEnd = new Date('2026-09-05');
    expect(
      (await service.getSnapshot('user-1')).subscription.trialStartEventId,
    ).toBe(first);
    subscription.trialStart = new Date('2026-10-01');
    subscription.trialEnd = new Date('2026-10-04');
    Date.now.mockReturnValue(new Date('2026-10-02').getTime());
    expect(
      (await service.getSnapshot('user-1')).subscription.trialStartEventId,
    ).not.toBe(first);
    subscription.isEntitling = false;
    expect(
      (await service.getSnapshot('user-1')).subscription.trialStartEventId,
    ).toBeNull();
  });

  it('returns the claimed subscription context while retaining account-wide entitlement', async () => {
    const { PaymentStateService } = await loadPaymentStateService();
    const em = {
      findOne: jest.fn().mockResolvedValue({ timezone: 'UTC' }),
      find: jest.fn().mockResolvedValue([
        canonicalSubscription({
          id: 'apple-trial',
          trialEnd: new Date('2026-09-04'),
        }),
        canonicalSubscription({
          id: 'google-paid',
          provider: 'google',
          storeSnapshotAt: null,
        }),
      ]),
    };
    const service = new PaymentStateService(em, quotaStub());
    const result = await service.getSnapshot('user-1', 'google-paid');
    expect(result.subscription).toMatchObject({
      provider: 'google',
      isTrial: false,
      trialEndsAt: null,
    });
    expect(result.entitlement.plan).toBe('pro');
    expect(
      (await service.getSnapshot('user-1', 'not-owned')).subscription,
    ).toBeNull();
  });

  it.each([
    ['active trial', 'active', true, '2026-09-04T00:00:00.000Z', true],
    ['expired trial', 'expired', false, '2026-09-04T00:00:00.000Z', false],
    ['revoked trial', 'revoked', false, '2026-09-04T00:00:00.000Z', false],
    ['paid subscription', 'active', true, null, false],
  ])(
    'exposes verified trial context for %s',
    async (_, status, isEntitling, trialEnd, expected) => {
      const { PaymentStateService } = await loadPaymentStateService();
      const em = {
        findOne: jest.fn().mockResolvedValue({ timezone: 'UTC' }),
        find: jest.fn().mockResolvedValue([
          canonicalSubscription({
            status,
            isEntitling,
            trialStart: trialEnd ? new Date('2026-09-01T00:00:00.000Z') : null,
            trialEnd: trialEnd ? new Date(trialEnd) : null,
          }),
        ]),
      };
      const result = await new PaymentStateService(em, quotaStub()).getSnapshot(
        'user-1',
      );
      expect(result.subscription).toMatchObject({
        isTrial: expected,
        trialEndsAt: expected ? trialEnd : null,
      });
    },
  );

  it('keeps entitlement pro when another owned lineage is freshly verified as entitling', async () => {
    const module = await loadPaymentStateService();
    expect(module).not.toBeNull();
    if (!module) return;

    const em = {
      findOne: jest.fn().mockResolvedValue({ timezone: 'UTC' }),
      find: jest.fn().mockResolvedValue([
        canonicalSubscription({
          id: 'expired',
          status: 'expired',
          isEntitling: false,
          storeSnapshotAt: new Date('2026-09-12T00:00:00.000Z'),
        }),
        canonicalSubscription({
          id: 'active',
          currentProductId: 'com.geniport.astara.annual',
          billingPeriod: 'yearly',
          isEntitling: true,
          storeSnapshotAt: new Date('2026-09-11T00:00:00.000Z'),
        }),
      ]),
    };
    const service = new module.PaymentStateService(em, quotaStub());

    const result = await service.getSnapshot('user-1');

    expect(result).toEqual({
      entitlement: { plan: 'pro' },
      subscription: {
        provider: 'apple',
        currentProductId: 'com.geniport.astara.monthly',
        billingPeriod: 'monthly',
        status: 'expired',
        currentPeriodStart: '2026-09-01T00:00:00.000Z',
        currentPeriodEnd: '2026-10-01T00:00:00.000Z',
        isTrial: false,
        trialEndsAt: null,
        trialStartEventId: null,
        autoRenewing: true,
        pendingProductId: null,
        pendingEffectiveAt: null,
      },
      conversationQuota: { remaining: 1, limit: 1 },
    });
  });

  it.each(['grace_period', 'billing_retry'])(
    'uses the verified isEntitling fact for %s instead of a local status or clock shortcut',
    async (status) => {
      const module = await loadPaymentStateService();
      expect(module).not.toBeNull();
      if (!module) return;

      const em = {
        findOne: jest.fn().mockResolvedValue({ timezone: 'UTC' }),
        find: jest.fn().mockResolvedValue([
          canonicalSubscription({
            status,
            isEntitling: true,
            currentPeriodEnd: new Date('2000-01-01T00:00:00.000Z'),
          }),
        ]),
      };
      const service = new module.PaymentStateService(em, quotaStub());

      const result = await service.getSnapshot('user-1');

      expect(result.entitlement).toEqual({ plan: 'pro' });
    },
  );

  it('returns free only when no owned canonical lineage carries a verified entitling fact', async () => {
    const module = await loadPaymentStateService();
    expect(module).not.toBeNull();
    if (!module) return;

    const em = {
      findOne: jest.fn().mockResolvedValue({ timezone: 'UTC' }),
      find: jest.fn().mockResolvedValue([
        canonicalSubscription({ status: 'revoked', isEntitling: false }),
        canonicalSubscription({
          id: 'retry',
          status: 'billing_retry',
          isEntitling: false,
        }),
      ]),
    };
    const service = new module.PaymentStateService(em, quotaStub());

    const result = await service.getSnapshot('user-1');

    expect(result.entitlement).toEqual({ plan: 'free' });
  });

  it('never exposes lineage, token, proof, transaction, or internal subscription IDs', async () => {
    const module = await loadPaymentStateService();
    expect(module).not.toBeNull();
    if (!module) return;

    const em = {
      findOne: jest.fn().mockResolvedValue({ timezone: 'UTC' }),
      find: jest.fn().mockResolvedValue([
        canonicalSubscription({
          providerSubscriptionId: 'internal-provider-id',
          latestTransactionId: 'transaction-id',
          storeSnapshotHash: 'hash',
          rawReceipt: 'proof',
        }),
      ]),
    };
    const service = new module.PaymentStateService(em, quotaStub());

    const result = await service.getSnapshot('user-1');

    expect(result.subscription).not.toHaveProperty('id');
    expect(result.subscription).not.toHaveProperty('lineageId');
    expect(result.subscription).not.toHaveProperty('providerSubscriptionId');
    expect(result.subscription).not.toHaveProperty('latestTransactionId');
    expect(result.subscription).not.toHaveProperty('storeSnapshotHash');
    expect(result.subscription).not.toHaveProperty('rawReceipt');
  });

  it('reports the caller conversation quota for the current period', async () => {
    const module = await loadPaymentStateService();
    expect(module).not.toBeNull();
    if (!module) return;

    const em = {
      find: jest.fn().mockResolvedValue([]),
      findOne: jest.fn().mockResolvedValue({ timezone: 'UTC' }),
    };
    const quota = {
      remaining: jest.fn().mockResolvedValue({ remaining: 0, limit: 1 }),
    };
    const service = new module.PaymentStateService(em, quota);

    const result = await service.getSnapshot('user-1');

    expect(quota.remaining).toHaveBeenCalledWith(
      { userId: 'user-1' },
      'conversation-daily',
      expect.any(Date),
      'UTC',
    );
    expect(result.conversationQuota).toEqual({ remaining: 0, limit: 1 });
  });

  it.each([
    ['Asia/Ho_Chi_Minh', '2026-10-21T01:00:00+07:00'],
    ['America/Los_Angeles', '2026-10-20T23:00:00-07:00'],
  ])(
    'reports a reserved chat from the same %s daily bucket across UTC midnight',
    async (timezone, instant) => {
      const module = await loadPaymentStateService();
      expect(module).not.toBeNull();
      if (!module) return;
      jest.useFakeTimers();
      jest.setSystemTime(new Date(instant));
      try {
        const counters = new Map<string, number>();
        const store = {
          incr: jest.fn(async (key) => {
            const count = (counters.get(key) ?? 0) + 1;
            counters.set(key, count);
            return count;
          }),
          get: jest.fn(async (key) => counters.get(key) ?? 0),
          expire: jest.fn().mockResolvedValue(undefined),
        };
        const quota = new QuotaService(store, {
          getTier: jest.fn().mockResolvedValue('free'),
        });
        const before = await quota.remaining(
          { userId: 'user-1' },
          'conversation-daily',
          new Date(),
          timezone,
        );
        await quota.checkAndReserve(
          { userId: 'user-1' },
          'conversation-daily',
          new Date(),
          timezone,
        );
        const em = {
          find: jest.fn().mockResolvedValue([]),
          findOne: jest.fn().mockResolvedValue({ timezone }),
        };
        const service = new module.PaymentStateService(em, quota);

        const result = await service.getSnapshot('user-1');

        expect(result.conversationQuota.remaining).toBe(before.remaining - 1);
        expect(em.findOne).toHaveBeenCalledWith(
          User,
          { id: 'user-1' },
          { fields: ['timezone'] },
        );
      } finally {
        jest.useRealTimers();
      }
    },
  );
});
