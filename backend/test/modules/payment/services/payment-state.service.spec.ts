// @ts-nocheck
import { jest } from '@jest/globals';

async function loadPaymentStateService() {
  try {
    return await import(
      '@/modules/payment/services/payment-state.service'
    );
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
    currentProductId: 'com.geniport.lifelight.monthly',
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

describe('PaymentStateService', () => {
  it('keeps entitlement pro when another owned lineage is freshly verified as entitling', async () => {
    const module = await loadPaymentStateService();
    expect(module).not.toBeNull();
    if (!module) return;

    const em = {
      find: jest.fn().mockResolvedValue([
        canonicalSubscription({
          id: 'expired',
          status: 'expired',
          isEntitling: false,
          storeSnapshotAt: new Date('2026-09-12T00:00:00.000Z'),
        }),
        canonicalSubscription({
          id: 'active',
          currentProductId: 'com.geniport.lifelight.annual',
          billingPeriod: 'yearly',
          isEntitling: true,
          storeSnapshotAt: new Date('2026-09-11T00:00:00.000Z'),
        }),
      ]),
    };
    const service = new module.PaymentStateService(em);

    const result = await service.getSnapshot('user-1');

    expect(result).toEqual({
      entitlement: { plan: 'pro' },
      subscription: {
        provider: 'apple',
        currentProductId: 'com.geniport.lifelight.monthly',
        billingPeriod: 'monthly',
        status: 'expired',
        currentPeriodStart: '2026-09-01T00:00:00.000Z',
        currentPeriodEnd: '2026-10-01T00:00:00.000Z',
        autoRenewing: true,
        pendingProductId: null,
        pendingEffectiveAt: null,
      },
    });
  });

  it.each(['grace_period', 'billing_retry'])(
    'uses the verified isEntitling fact for %s instead of a local status or clock shortcut',
    async (status) => {
      const module = await loadPaymentStateService();
      expect(module).not.toBeNull();
      if (!module) return;

      const em = {
        find: jest.fn().mockResolvedValue([
          canonicalSubscription({
            status,
            isEntitling: true,
            currentPeriodEnd: new Date('2000-01-01T00:00:00.000Z'),
          }),
        ]),
      };
      const service = new module.PaymentStateService(em);

      const result = await service.getSnapshot('user-1');

      expect(result.entitlement).toEqual({ plan: 'pro' });
    },
  );

  it('returns free only when no owned canonical lineage carries a verified entitling fact', async () => {
    const module = await loadPaymentStateService();
    expect(module).not.toBeNull();
    if (!module) return;

    const em = {
      find: jest.fn().mockResolvedValue([
        canonicalSubscription({ status: 'revoked', isEntitling: false }),
        canonicalSubscription({
          id: 'retry',
          status: 'billing_retry',
          isEntitling: false,
        }),
      ]),
    };
    const service = new module.PaymentStateService(em);

    const result = await service.getSnapshot('user-1');

    expect(result.entitlement).toEqual({ plan: 'free' });
  });

  it('never exposes lineage, token, proof, transaction, or internal subscription IDs', async () => {
    const module = await loadPaymentStateService();
    expect(module).not.toBeNull();
    if (!module) return;

    const em = {
      find: jest.fn().mockResolvedValue([
        canonicalSubscription({
          providerSubscriptionId: 'internal-provider-id',
          latestTransactionId: 'transaction-id',
          storeSnapshotHash: 'hash',
          rawReceipt: 'proof',
        }),
      ]),
    };
    const service = new module.PaymentStateService(em);

    const result = await service.getSnapshot('user-1');

    expect(result.subscription).not.toHaveProperty('id');
    expect(result.subscription).not.toHaveProperty('lineageId');
    expect(result.subscription).not.toHaveProperty('providerSubscriptionId');
    expect(result.subscription).not.toHaveProperty('latestTransactionId');
    expect(result.subscription).not.toHaveProperty('storeSnapshotHash');
    expect(result.subscription).not.toHaveProperty('rawReceipt');
  });
});
