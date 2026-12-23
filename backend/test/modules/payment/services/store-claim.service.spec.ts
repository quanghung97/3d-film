// @ts-nocheck
import { jest } from '@jest/globals';
import { LockMode } from '@mikro-orm/postgresql';
import { createHmac } from 'crypto';

import { Subscription } from '@/modules/payment/entities/subscription.entity';
import { SubscriptionLineage } from '@/modules/payment/entities/subscription-lineage.entity';
import { SubscriptionOwnershipEvent } from '@/modules/payment/entities/subscription-ownership-event.entity';
import { SubscriptionTransactionEvent } from '@/modules/payment/entities/subscription-transaction-event.entity';
import { SubscriptionGoogleTokenAlias } from '@/modules/payment/entities/subscription-google-token-alias.entity';
import { WebhookEvent } from '@/modules/payment/entities/webhook-event.entity';

async function loadStoreClaimService() {
  try {
    return await import('@/modules/payment/services/store-claim.service');
  } catch {
    return null;
  }
}

function verifiedSnapshot(overrides = {}) {
  return {
    provider: 'apple',
    providerSubscriptionId: 'original-transaction-1',
    providerLineageKey: 'original-transaction-1',
    productRef: 'com.geniport.astara.monthly',
    currentProductId: 'com.geniport.astara.monthly',
    billingPeriod: 'monthly',
    status: 'active',
    isEntitling: true,
    currentPeriodStart: new Date('2026-09-01T00:00:00.000Z'),
    currentPeriodEnd: new Date('2026-10-01T00:00:00.000Z'),
    autoRenewing: true,
    pendingProductId: null,
    pendingEffectiveAt: null,
    latestTransactionId: 'transaction-1',
    storeSnapshotAt: new Date('2026-09-12T00:00:00.000Z'),
    storeSnapshotId: 'snapshot-1',
    storeSnapshotHash: 'a'.repeat(64),
    revokedAt: null,
    revocationReason: null,
    isTrial: false,
    inAppOwnershipType: null,
    googleTokenAliases: [],
    ...overrides,
  };
}

function buildHarness({
  lineage = null,
  lineagesById = {},
  projection = null,
  aliases = [],
  snapshot,
  lineageIdOnCreate = 'lineage-1',
} = {}) {
  const persisted = [];
  let createdLineage;
  const tx = {
    findOne: jest.fn(async (entity, where) => {
      if (entity === SubscriptionLineage) {
        if (typeof where?.id === 'string') {
          return (
            lineagesById[where.id] ??
            (createdLineage?.id === where.id ? createdLineage : lineage)
          );
        }
        return lineage;
      }
      if (entity === Subscription) return projection;
      if (entity === SubscriptionGoogleTokenAlias) return aliases[0] ?? null;
      return null;
    }),
    find: jest.fn(async (entity, where) => {
      if (entity === SubscriptionGoogleTokenAlias) {
        const condition = where?.purchaseTokenHash;
        if (typeof condition === 'string') {
          return aliases.filter(
            (alias) => alias.purchaseTokenHash === condition,
          );
        }
        const hashes = condition?.$in;
        return hashes
          ? aliases.filter((alias) => hashes.includes(alias.purchaseTokenHash))
          : aliases;
      }
      return [];
    }),
    create: jest.fn((entity, data) => {
      const id =
        entity === SubscriptionLineage
          ? lineageIdOnCreate
          : entity === Subscription
            ? 'subscription-1'
            : 'event-1';
      const created = { ...(id ? { id } : {}), ...data };
      if (entity === SubscriptionLineage) createdLineage = created;
      return created;
    }),
    persist: jest.fn((value) => {
      if (Array.isArray(value)) persisted.push(...value);
      else persisted.push(value);
      return tx;
    }),
    flush: jest.fn(),
  };
  const em = {
    transactional: jest.fn(async (callback) => callback(tx)),
  };
  const registry = {
    resolveStore: jest.fn().mockReturnValue({
      verifyPurchase: jest.fn().mockResolvedValue(snapshot),
      refetchStoreSubscription: jest.fn().mockResolvedValue(snapshot),
    }),
  };
  const planService = {
    mapProductToPlan: jest.fn().mockResolvedValue({ id: 'plan-1' }),
  };
  const paymentState = {
    getSnapshot: jest.fn().mockResolvedValue({
      entitlement: { plan: snapshot?.isEntitling ? 'pro' : 'free' },
      subscription: null,
    }),
  };
  const entitlement = { invalidate: jest.fn().mockResolvedValue(undefined) };
  const synastryTransition = {
    apply: jest.fn().mockResolvedValue(undefined),
  };

  return {
    em,
    tx,
    persisted,
    registry,
    planService,
    paymentState,
    entitlement,
    synastryTransition,
  };
}

function claimDto() {
  return {
    provider: 'apple',
    productRef: 'com.geniport.astara.monthly',
    receiptData: 'opaque-proof',
    orderId: 'correlation-only',
  };
}

function storeWebhookEvent(overrides = {}) {
  return {
    provider: 'apple',
    eventId: 'store-event-1',
    eventType: 'renewed',
    providerSubscriptionId: 'original-transaction-1',
    occurredAt: new Date('2026-09-13T00:00:00.000Z'),
    ...overrides,
  };
}

function rollBackPersistedOnFailure(harness) {
  harness.em.transactional.mockImplementation(async (callback) => {
    const persistedAtStart = harness.persisted.length;
    try {
      return await callback(harness.tx);
    } catch (error) {
      harness.persisted.splice(persistedAtStart);
      throw error;
    }
  });
}

describe('StoreClaimService', () => {
  it.each(['production', 'sandbox', undefined])(
    'returns proof-specific attribution metadata (%s)',
    async (environment) => {
      const { StoreClaimService } = await loadStoreClaimService();
      const snapshot = verifiedSnapshot({
        verifiedPurchaseEnvironment: environment,
      });
      const harness = buildHarness({ snapshot });
      harness.paymentState.getSnapshot.mockResolvedValue({
        entitlement: { plan: 'pro' },
        subscription: {
          provider: snapshot.provider,
          status: snapshot.status,
          currentProductId: snapshot.currentProductId,
          currentPeriodStart: snapshot.currentPeriodStart.toISOString(),
          currentPeriodEnd: snapshot.currentPeriodEnd.toISOString(),
          isTrial: false,
        },
      });
      const service = new StoreClaimService(
        harness.em,
        harness.registry,
        harness.planService,
        harness.paymentState,
        harness.entitlement,
      );
      const result = await service.claim('user-1', {
        provider: 'apple',
        productRef: snapshot.currentProductId,
        receiptData: 'verified-proof',
      });
      expect(result.verifiedPurchaseEnvironment).toBe(environment ?? null);
      if (environment)
        expect(result.verifiedPurchaseEventId).toMatch(/^[a-f0-9]{64}$/);
      else expect(result.verifiedPurchaseEventId).toBeNull();
    },
  );

  it('suppresses attribution when Google refetch contradicts the direct environment', async () => {
    const { StoreClaimService } = await loadStoreClaimService();
    const snapshot = verifiedSnapshot({
      provider: 'google',
      storeSnapshotAt: null,
      verifiedPurchaseEnvironment: 'production',
      googleTokenAliases: [
        { purchaseToken: 'current-verified-token', isCurrent: true },
      ],
    });
    const harness = buildHarness({ snapshot });
    harness.registry
      .resolveStore()
      .refetchStoreSubscription.mockResolvedValue({
        ...snapshot,
        verifiedPurchaseEnvironment: 'sandbox',
      });
    const service = new StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      { encryption: { key: 'test-key' } },
    );
    const result = await service.claim('new-owner', {
      ...claimDto(),
      provider: 'google',
    });
    expect(result.snapshot.entitlement.plan).toBe('pro');
    expect(result.verifiedPurchaseEnvironment).toBeNull();
    expect(result.verifiedPurchaseEventId).toBeNull();
  });

  it('does not authorize attribution merely from an existing Pro snapshot', async () => {
    const { StoreClaimService } = await loadStoreClaimService();
    const snapshot = verifiedSnapshot({
      verifiedPurchaseEnvironment: 'production',
    });
    const harness = buildHarness({ snapshot });
    const service = new StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );
    const result = await service.claim('user-1', claimDto());
    expect(result.snapshot.entitlement.plan).toBe('pro');
    expect(result.verifiedPurchaseEventId).toBeNull();
  });

  it.each(['claim', 'webhook'])(
    '%s writes the verified trial period when creating a fresh projection',
    async (path) => {
      const { StoreClaimService } = await loadStoreClaimService();
      const snapshot = verifiedSnapshot({ isTrial: true });
      const harness = buildHarness({ snapshot });
      const service = new StoreClaimService(
        harness.em,
        harness.registry,
        harness.planService,
        harness.paymentState,
        harness.entitlement,
      );
      if (path === 'claim') await service.claim('owner-1', claimDto());
      else
        await service.processStoreWebhook(
          'apple',
          storeWebhookEvent({ eventType: 'purchased' }),
          async () => snapshot,
        );
      expect(
        harness.persisted.find((item) => item.planId === 'plan-1'),
      ).toMatchObject({
        trialStart: snapshot.currentPeriodStart,
        trialEnd: snapshot.currentPeriodEnd,
      });
    },
  );

  it.each(['claim', 'webhook'])(
    '%s persists trial dates and retains consumed-trial history on a paid renewal',
    async (path) => {
      const { StoreClaimService } = await loadStoreClaimService();
      const trial = verifiedSnapshot({ isTrial: true });
      const projection = {
        id: 'subscription-1',
        userId: 'owner-1',
        ...verifiedSnapshot({
          storeSnapshotAt: new Date('2026-09-11'),
          storeSnapshotHash: 'b'.repeat(64),
        }),
      };
      const harness = buildHarness({
        lineage: {
          id: 'lineage-1',
          provider: 'apple',
          providerLineageKey: trial.providerLineageKey,
          currentOwnerUserId: 'owner-1',
        },
        projection,
        snapshot: trial,
      });
      const service = new StoreClaimService(
        harness.em,
        harness.registry,
        harness.planService,
        harness.paymentState,
        harness.entitlement,
      );
      const submit = (snapshot, eventId) =>
        path === 'claim'
          ? (harness.registry
              .resolveStore()
              .verifyPurchase.mockResolvedValue(snapshot),
            service.claim('owner-1', claimDto()))
          : service.processStoreWebhook(
              'apple',
              storeWebhookEvent({ eventId }),
              async () => snapshot,
            );

      await submit(trial, 'trial-event');
      if (path === 'claim')
        expect(harness.paymentState.getSnapshot).toHaveBeenCalledWith(
          'owner-1',
          projection.id,
        );
      expect(projection.trialStart).toEqual(trial.currentPeriodStart);
      expect(projection.trialEnd).toEqual(trial.currentPeriodEnd);

      await submit(
        verifiedSnapshot({
          isTrial: false,
          currentPeriodStart: new Date('2026-10-01'),
          currentPeriodEnd: new Date('2026-11-01'),
          storeSnapshotAt: new Date('2026-10-01'),
          storeSnapshotHash: 'c'.repeat(64),
          storeSnapshotId: 'paid-renewal',
          latestTransactionId: 'paid-renewal',
        }),
        'paid-event',
      );
      expect(projection.trialStart).toEqual(trial.currentPeriodStart);
      expect(projection.trialEnd).toBeNull();
    },
  );

  it.each(['claim', 'webhook'])(
    '%s delivers verified annual renewal once and ignores replay/out-of-order state',
    async (path) => {
      const { StoreClaimService } = await loadStoreClaimService();
      const prior = verifiedSnapshot({
        billingPeriod: 'yearly',
        currentProductId: 'com.geniport.astara.annual',
        productRef: 'com.geniport.astara.annual',
        currentPeriodStart: new Date('2025-09-01'),
        currentPeriodEnd: new Date('2026-09-01'),
      });
      const next = verifiedSnapshot({
        ...prior,
        currentPeriodStart: new Date('2026-09-01'),
        currentPeriodEnd: new Date('2027-09-01'),
        latestTransactionId: 'annual-renewal-2',
        storeSnapshotAt: new Date('2026-09-13'),
        storeSnapshotHash: 'b'.repeat(64),
        storeSnapshotId: 'renewal-2',
      });
      const projection = { id: 'subscription-1', userId: 'owner-1', ...prior };
      const harness = buildHarness({
        lineage: {
          id: 'lineage-1',
          provider: 'apple',
          providerLineageKey: prior.providerLineageKey,
          currentOwnerUserId: 'owner-1',
        },
        projection,
        snapshot: next,
      });
      const service = new StoreClaimService(
        harness.em,
        harness.registry,
        harness.planService,
        harness.paymentState,
        harness.entitlement,
        undefined,
        harness.synastryTransition,
      );
      const submit = (snapshot, eventId) =>
        path === 'claim'
          ? (harness.registry
              .resolveStore()
              .verifyPurchase.mockResolvedValue(snapshot),
            service.claim('owner-1', {
              ...claimDto(),
              productRef: 'com.geniport.astara.annual',
            }))
          : service.processStoreWebhook(
              'apple',
              storeWebhookEvent({ eventId }),
              async () => snapshot,
            );
      await submit(next, 'renewal-event');
      expect(harness.synastryTransition.apply).toHaveBeenCalledTimes(1);
      expect(harness.synastryTransition.apply).toHaveBeenLastCalledWith(
        harness.tx,
        expect.objectContaining({
          lineageId: 'lineage-1',
          nextOwnerId: 'owner-1',
          previousEntitling: true,
          nextEntitling: true,
          yearlyRenewalPeriodStart: next.currentPeriodStart,
        }),
      );
      await submit(next, 'same-state-new-delivery');
      expect(harness.synastryTransition.apply).toHaveBeenCalledTimes(1);
      if (path === 'claim')
        await expect(submit(prior, 'old')).rejects.toBeDefined();
      else
        expect(await submit(prior, 'old')).toEqual({ status: 'ignored_stale' });
      expect(harness.synastryTransition.apply).toHaveBeenCalledTimes(1);
    },
  );

  it.each(['claim', 'webhook'])(
    '%s never labels monthly renewal or upgrade as annual refill',
    async (path) => {
      const { StoreClaimService } = await loadStoreClaimService();
      for (const [priorPeriod, nextPeriod] of [
        ['monthly', 'monthly'],
        ['monthly', 'yearly'],
      ]) {
        const prior = verifiedSnapshot({ billingPeriod: priorPeriod });
        const next = verifiedSnapshot({
          billingPeriod: nextPeriod,
          currentPeriodStart: new Date('2026-10-01'),
          currentPeriodEnd: new Date('2027-10-01'),
          storeSnapshotAt: new Date('2026-10-02'),
          storeSnapshotId: 'new',
          storeSnapshotHash: 'b'.repeat(64),
          latestTransactionId: 'new',
        });
        const harness = buildHarness({
          lineage: {
            id: 'lineage-1',
            provider: 'apple',
            providerLineageKey: prior.providerLineageKey,
            currentOwnerUserId: 'owner-1',
          },
          projection: { id: 'subscription-1', userId: 'owner-1', ...prior },
          snapshot: next,
        });
        const service = new StoreClaimService(
          harness.em,
          harness.registry,
          harness.planService,
          harness.paymentState,
          harness.entitlement,
          undefined,
          harness.synastryTransition,
        );
        if (path === 'claim') await service.claim('owner-1', claimDto());
        else
          await service.processStoreWebhook(
            'apple',
            storeWebhookEvent(),
            async () => next,
          );
        expect(harness.synastryTransition.apply).toHaveBeenCalledTimes(1);
        expect(
          harness.synastryTransition.apply.mock.calls[0][1],
        ).not.toHaveProperty('yearlyRenewalPeriodStart');
      }
    },
  );

  it('initial annual claim activates entitlement without a renewal refill', async () => {
    const { StoreClaimService } = await loadStoreClaimService();
    const harness = buildHarness({
      snapshot: verifiedSnapshot({ billingPeriod: 'yearly' }),
    });
    const service = new StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      undefined,
      harness.synastryTransition,
    );
    await service.claim('owner-1', claimDto());
    expect(harness.synastryTransition.apply).toHaveBeenCalledTimes(1);
    expect(
      harness.synastryTransition.apply.mock.calls[0][1],
    ).not.toHaveProperty('yearlyRenewalPeriodStart');
  });
  it.each([
    ['yearly', 'yearly', false, 'active', true],
    ['monthly', 'yearly', false, 'active', false],
    ['yearly', 'monthly', false, 'active', false],
    ['yearly', 'yearly', true, 'active', false],
    ['yearly', 'yearly', false, 'billing_retry', false],
    ['yearly', 'yearly', false, 'revoked', false],
  ])(
    'only successful paid annual renewal qualifies: %s to %s trial=%s status=%s',
    async (priorPeriod, nextPeriod, isTrial, status, expected) => {
      const { StoreClaimService } = await loadStoreClaimService();
      const harness = buildHarness({ snapshot: verifiedSnapshot() });
      const service = new StoreClaimService(
        harness.em,
        harness.registry,
        harness.planService,
        harness.paymentState,
        harness.entitlement,
        undefined,
        harness.synastryTransition,
      );
      const previous = {
        billingPeriod: priorPeriod,
        currentPeriodStart: new Date('2025-09-01'),
        currentPeriodEnd: new Date('2026-09-01'),
        latestTransactionId: 'old',
      };
      const next = verifiedSnapshot({
        billingPeriod: nextPeriod,
        currentPeriodStart: new Date('2026-09-01'),
        currentPeriodEnd: new Date('2027-09-01'),
        latestTransactionId: 'new',
        isTrial,
        status,
      });
      expect(Boolean(service.yearlyRenewalPeriod(previous, next))).toBe(
        expected,
      );
      expect(service.yearlyRenewalPeriod(null, next)).toBeUndefined();
      expect(
        service.yearlyRenewalPeriod(
          { ...previous, currentPeriodStart: next.currentPeriodStart },
          next,
        ),
      ).toBeUndefined();
      expect(
        service.yearlyRenewalPeriod(
          { ...previous, latestTransactionId: 'new' },
          next,
        ),
      ).toBeUndefined();
    },
  );
  it('accepts a Google claim without a client-selected base plan and persists the verified plan', async () => {
    const module = await loadStoreClaimService();
    if (!module) return;
    const harness = buildHarness({
      snapshot: verifiedSnapshot({
        provider: 'google',
        productRef: 'com.geniport.astara.annual',
        currentProductId: 'com.geniport.astara.annual',
        billingPeriod: 'yearly',
        providerLineageKey: 'google-lineage',
        storeSnapshotAt: null,
        googleTokenAliases: [
          { purchaseToken: 'opaque-proof', isCurrent: true },
        ],
      }),
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      { encryption: { key: 'test-google-claim-key' } },
      harness.synastryTransition,
    );

    const result = await service.claim('owner-1', {
      provider: 'google',
      receiptData: 'opaque-proof',
    });

    expect(harness.registry.resolveStore().verifyPurchase).toHaveBeenCalledWith(
      expect.objectContaining({ receiptData: 'opaque-proof' }),
    );
    expect(harness.planService.mapProductToPlan).toHaveBeenCalledWith(
      'google',
      'com.geniport.astara.annual',
    );
    expect(result.productRef).toBe('com.geniport.astara.annual');
  });

  it('passes the Free→Pro claim transition to the port inside the projection transaction', async () => {
    const module = await loadStoreClaimService();
    if (!module) return;
    const projection = {
      id: 'subscription-1',
      userId: 'owner-1',
      isEntitling: false,
      storeSnapshotHash: 'old-hash',
    };
    const lineage = {
      id: 'lineage-1',
      provider: 'apple',
      providerLineageKey: 'original-transaction-1',
      currentOwnerUserId: 'owner-1',
    };
    const harness = buildHarness({
      lineage,
      projection,
      snapshot: verifiedSnapshot({ storeSnapshotHash: 'new-hash' }),
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      undefined,
      harness.synastryTransition,
    );

    await service.claim('owner-1', claimDto());

    expect(harness.synastryTransition.apply).toHaveBeenCalledWith(
      harness.tx,
      expect.objectContaining({
        previousOwnerId: 'owner-1',
        previousEntitling: false,
        nextOwnerId: 'owner-1',
        nextEntitling: true,
      }),
    );
  });

  it('passes Pro→Free claim deactivation to the port', async () => {
    const module = await loadStoreClaimService();
    if (!module) return;
    const harness = buildHarness({
      lineage: {
        id: 'lineage-1',
        provider: 'apple',
        providerLineageKey: 'original-transaction-1',
        currentOwnerUserId: 'owner-1',
      },
      projection: {
        id: 'subscription-1',
        userId: 'owner-1',
        isEntitling: true,
        storeSnapshotHash: 'old-hash',
      },
      snapshot: verifiedSnapshot({
        isEntitling: false,
        status: 'expired',
        storeSnapshotHash: 'free-hash',
      }),
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      undefined,
      harness.synastryTransition,
    );

    await service.claim('owner-1', claimDto());

    expect(harness.synastryTransition.apply).toHaveBeenCalledWith(
      harness.tx,
      expect.objectContaining({
        previousOwnerId: 'owner-1',
        previousEntitling: true,
        nextOwnerId: 'owner-1',
        nextEntitling: false,
      }),
    );
  });

  it('does not invoke the transition port for a foreign claim rejected by a live non-entitling owner (no automatic transfer)', async () => {
    const module = await loadStoreClaimService();
    if (!module) return;
    const harness = buildHarness({
      lineage: {
        id: 'lineage-1',
        provider: 'apple',
        providerLineageKey: 'original-transaction-1',
        currentOwnerUserId: 'old-owner',
      },
      projection: {
        id: 'subscription-1',
        userId: 'old-owner',
        isEntitling: false,
        storeSnapshotHash: 'old-hash',
      },
      snapshot: verifiedSnapshot({ storeSnapshotHash: 'transfer-hash' }),
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      undefined,
      harness.synastryTransition,
    );

    await expect(service.claim('new-owner', claimDto())).rejects.toMatchObject({
      code: 'PAY-002',
      status: 409,
    });

    expect(harness.synastryTransition.apply).not.toHaveBeenCalled();
    expect(harness.persisted).toHaveLength(0);
  });

  it('invokes the transition port for an applied webhook snapshot', async () => {
    const module = await loadStoreClaimService();
    if (!module) return;
    const harness = buildHarness({
      lineage: {
        id: 'lineage-1',
        provider: 'apple',
        providerLineageKey: 'original-transaction-1',
        currentOwnerUserId: 'owner-1',
      },
      projection: {
        id: 'subscription-1',
        userId: 'owner-1',
        isEntitling: false,
        storeSnapshotHash: 'old-hash',
      },
      snapshot: verifiedSnapshot({ storeSnapshotHash: 'webhook-hash' }),
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      undefined,
      harness.synastryTransition,
    );

    await service.processStoreWebhook(
      'apple',
      storeWebhookEvent(),
      harness.registry.resolveStore().refetchStoreSubscription,
    );

    expect(harness.synastryTransition.apply).toHaveBeenCalledWith(
      harness.tx,
      expect.objectContaining({
        previousOwnerId: 'owner-1',
        previousEntitling: false,
        nextOwnerId: 'owner-1',
        nextEntitling: true,
      }),
    );
  });

  it('rolls back payment persistence when the transition port fails', async () => {
    const module = await loadStoreClaimService();
    if (!module) return;
    const harness = buildHarness({ snapshot: verifiedSnapshot() });
    harness.synastryTransition.apply.mockRejectedValueOnce(
      new Error('synastry transition failed'),
    );
    rollBackPersistedOnFailure(harness);
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      undefined,
      harness.synastryTransition,
    );

    await expect(service.claim('new-owner', claimDto())).rejects.toThrow(
      'synastry transition failed',
    );
    expect(harness.persisted).toHaveLength(0);
    expect(harness.synastryTransition.apply).toHaveBeenCalledWith(
      harness.tx,
      expect.any(Object),
    );
  });

  it('does not invoke the transition or persist payment rows for a claim no-op', async () => {
    const module = await loadStoreClaimService();
    if (!module) return;
    const snapshot = verifiedSnapshot();
    const harness = buildHarness({
      lineage: {
        id: 'lineage-1',
        provider: 'apple',
        providerLineageKey: 'original-transaction-1',
        currentOwnerUserId: 'owner-1',
      },
      projection: {
        id: 'subscription-1',
        userId: 'owner-1',
        isEntitling: true,
        storeSnapshotHash: snapshot.storeSnapshotHash,
        storeSnapshotAt: snapshot.storeSnapshotAt,
      },
      snapshot,
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      undefined,
      harness.synastryTransition,
    );

    await service.claim('owner-1', claimDto());

    expect(harness.synastryTransition.apply).not.toHaveBeenCalled();
    expect(harness.persisted).toHaveLength(0);
  });

  it('does not invoke the transition or persist payment rows for a stale claim', async () => {
    const module = await loadStoreClaimService();
    if (!module) return;
    const harness = buildHarness({
      lineage: {
        id: 'lineage-1',
        provider: 'apple',
        providerLineageKey: 'original-transaction-1',
        currentOwnerUserId: 'owner-1',
      },
      projection: {
        id: 'subscription-1',
        userId: 'owner-1',
        isEntitling: true,
        storeSnapshotHash: 'stored-hash',
        storeSnapshotAt: new Date('2026-09-20T00:00:00.000Z'),
      },
      snapshot: verifiedSnapshot({
        storeSnapshotHash: 'stale-hash',
        storeSnapshotAt: new Date('2026-09-19T00:00:00.000Z'),
      }),
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      undefined,
      harness.synastryTransition,
    );

    await expect(service.claim('owner-1', claimDto())).rejects.toMatchObject({
      code: 'PAY-001',
    });
    expect(harness.synastryTransition.apply).not.toHaveBeenCalled();
    expect(harness.persisted).toHaveLength(0);
  });

  it('binds ownership onto an unowned lineage from an entitling snapshot older than the retained webhook projection (C3 restore-after-deletion)', async () => {
    const module = await loadStoreClaimService();
    if (!module) return;
    const lineage = {
      id: 'lineage-1',
      provider: 'apple',
      providerLineageKey: 'original-transaction-1',
      currentOwnerUserId: null,
    };
    const projection = {
      id: 'subscription-1',
      lineageId: 'lineage-1',
      userId: null,
      isEntitling: true,
      storeSnapshotHash: 'retained-webhook-hash',
      storeSnapshotAt: new Date('2026-09-20T00:00:00.000Z'),
    };
    const snapshot = verifiedSnapshot({
      isEntitling: true,
      storeSnapshotHash: 'restore-claim-hash',
      storeSnapshotAt: new Date('2026-09-10T00:00:00.000Z'),
    });
    const harness = buildHarness({ lineage, projection, snapshot });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );

    const result = await service.claim('restoring-owner', claimDto());

    expect(lineage.currentOwnerUserId).toBe('restoring-owner');
    expect(harness.persisted).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          eventType: 'initial_claim',
          toUserId: 'restoring-owner',
        }),
      ]),
    );
    // The ownership audit row legitimately carries the claiming snapshot's
    // hash (which proof triggered the binding); only the ledger/projection
    // writes must be skipped for a stale comparison.
    expect(
      harness.persisted.some((item) => item.normalizedState !== undefined),
    ).toBe(false);
    expect(projection.storeSnapshotHash).toBe('retained-webhook-hash');
    expect(projection.storeSnapshotAt).toEqual(
      new Date('2026-09-20T00:00:00.000Z'),
    );
    expect(harness.entitlement.invalidate).toHaveBeenCalledWith(
      'restoring-owner',
    );
    expect(result.userId).toBe('restoring-owner');
  });

  it('does not bind ownership onto an unowned lineage for a stale non-entitling snapshot (F08 REQ-SUBS-007)', async () => {
    const module = await loadStoreClaimService();
    if (!module) return;
    const lineage = {
      id: 'lineage-1',
      provider: 'apple',
      providerLineageKey: 'original-transaction-1',
      currentOwnerUserId: null,
    };
    const projection = {
      id: 'subscription-1',
      lineageId: 'lineage-1',
      userId: null,
      isEntitling: false,
      storeSnapshotHash: 'retained-webhook-hash',
      storeSnapshotAt: new Date('2026-09-20T00:00:00.000Z'),
    };
    const snapshot = verifiedSnapshot({
      isEntitling: false,
      status: 'expired',
      storeSnapshotHash: 'expired-claim-hash',
      storeSnapshotAt: new Date('2026-09-10T00:00:00.000Z'),
    });
    const harness = buildHarness({ lineage, projection, snapshot });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );

    const result = await service.claim('restoring-owner', claimDto());

    expect(lineage.currentOwnerUserId).toBeNull();
    expect(
      harness.persisted.filter(
        (item) =>
          item.eventType === 'initial_claim' ||
          item.eventType === 'ownership_transfer',
      ),
    ).toHaveLength(0);
    expect(harness.entitlement.invalidate).not.toHaveBeenCalled();
    expect(result.snapshot.entitlement).toEqual({ plan: 'free' });
  });

  it('still rejects a stale snapshot with PAY-001 when the lineage has a live owner, even for a foreign claimer (fix did not widen)', async () => {
    const module = await loadStoreClaimService();
    if (!module) return;
    const harness = buildHarness({
      lineage: {
        id: 'lineage-1',
        provider: 'apple',
        providerLineageKey: 'original-transaction-1',
        currentOwnerUserId: 'live-owner',
      },
      projection: {
        id: 'subscription-1',
        lineageId: 'lineage-1',
        userId: 'live-owner',
        isEntitling: true,
        storeSnapshotHash: 'stored-hash',
        storeSnapshotAt: new Date('2026-09-20T00:00:00.000Z'),
      },
      snapshot: verifiedSnapshot({
        storeSnapshotHash: 'stale-hash',
        storeSnapshotAt: new Date('2026-09-10T00:00:00.000Z'),
      }),
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );

    await expect(
      service.claim('foreign-claimer', claimDto()),
    ).rejects.toMatchObject({ code: 'PAY-001', status: 503 });
    expect(harness.persisted).toHaveLength(0);
    expect(harness.entitlement.invalidate).not.toHaveBeenCalled();
  });

  it('keeps rejecting a same-owner stale re-claim with PAY-001 and never records a duplicate ownership event (idempotent)', async () => {
    const module = await loadStoreClaimService();
    if (!module) return;
    const harness = buildHarness({
      lineage: {
        id: 'lineage-1',
        provider: 'apple',
        providerLineageKey: 'original-transaction-1',
        currentOwnerUserId: 'owner-1',
      },
      projection: {
        id: 'subscription-1',
        lineageId: 'lineage-1',
        userId: 'owner-1',
        isEntitling: true,
        storeSnapshotHash: 'stored-hash',
        storeSnapshotAt: new Date('2026-09-20T00:00:00.000Z'),
      },
      snapshot: verifiedSnapshot({
        storeSnapshotHash: 'stale-hash',
        storeSnapshotAt: new Date('2026-09-10T00:00:00.000Z'),
      }),
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );

    await expect(service.claim('owner-1', claimDto())).rejects.toMatchObject({
      code: 'PAY-001',
    });
    await expect(service.claim('owner-1', claimDto())).rejects.toMatchObject({
      code: 'PAY-001',
    });

    expect(
      harness.persisted.filter(
        (item) =>
          item.eventType === 'initial_claim' ||
          item.eventType === 'ownership_transfer',
      ),
    ).toHaveLength(0);
  });

  it.each(['2026-09-12', '2026-09-20'])(
    'restores the same Apple transaction without overwriting renewal state at %s',
    async (storedDate) => {
      const module = await loadStoreClaimService();
      expect(module).not.toBeNull();
      const snapshot = verifiedSnapshot();
      const projection = {
        ...snapshot,
        id: 'subscription-1',
        userId: 'owner-1',
        productRef: snapshot.currentProductId,
        autoRenewing: false,
        storeSnapshotHash: 'webhook-hash',
        storeSnapshotAt: new Date(storedDate),
      };
      const harness = buildHarness({
        lineage: {
          id: 'lineage-1',
          provider: 'apple',
          providerLineageKey: snapshot.providerLineageKey,
          currentOwnerUserId: 'owner-1',
        },
        projection,
        snapshot,
      });
      const service = new module.StoreClaimService(
        harness.em,
        harness.registry,
        harness.planService,
        harness.paymentState,
        harness.entitlement,
      );
      await expect(service.claim('owner-1', claimDto())).resolves.toBeDefined();
      expect(projection.autoRenewing).toBe(false);
      expect(projection.storeSnapshotHash).toBe('webhook-hash');
      expect(harness.persisted).toHaveLength(0);
    },
  );

  it.each([false, true])(
    'preserves webhook-first renewal/revocation state on repeated restore (revoked=%s)',
    async (revoked) => {
      const module = await loadStoreClaimService();
      expect(module).not.toBeNull();
      const snapshot = verifiedSnapshot();
      const projection = {
        ...snapshot,
        id: 'subscription-1',
        userId: 'owner-1',
        productRef: snapshot.currentProductId,
      };
      const harness = buildHarness({
        lineage: {
          id: 'lineage-1',
          provider: 'apple',
          providerLineageKey: snapshot.providerLineageKey,
          currentOwnerUserId: 'owner-1',
        },
        projection,
        snapshot,
      });
      const service = new module.StoreClaimService(
        harness.em,
        harness.registry,
        harness.planService,
        harness.paymentState,
        harness.entitlement,
        undefined,
        harness.synastryTransition,
      );
      const webhook = verifiedSnapshot({
        autoRenewing: false,
        storeSnapshotHash: 'webhook',
        storeSnapshotAt: new Date('2026-09-20'),
        ...(revoked
          ? {
              isEntitling: false,
              status: 'revoked',
              revokedAt: new Date('2026-09-19'),
            }
          : {}),
      });
      await service.processStoreWebhook(
        'apple',
        storeWebhookEvent(),
        async () => webhook,
      );
      harness.persisted.length = 0;
      harness.synastryTransition.apply.mockClear();
      if (revoked)
        harness.paymentState.getSnapshot.mockResolvedValue({
          entitlement: { plan: 'free' },
          subscription: null,
        });
      const result = await service.claim('owner-1', claimDto());
      await service.claim('owner-1', claimDto());
      expect(projection.autoRenewing).toBe(false);
      expect(projection.isEntitling).toBe(!revoked);
      expect(result.snapshot.entitlement.plan).toBe(revoked ? 'free' : 'pro');
      expect(harness.persisted).toHaveLength(0);
      expect(harness.synastryTransition.apply).not.toHaveBeenCalled();
      await expect(
        service.claim('foreign-owner', claimDto()),
      ).rejects.toMatchObject({ code: 'PAY-002' });
      snapshot.latestTransactionId = 'unrelated-old-transaction';
      await expect(service.claim('owner-1', claimDto())).rejects.toMatchObject({
        code: 'PAY-001',
      });
    },
  );

  it('creates an unowned lineage, projection, and atomic initial-claim/audit events from a fresh entitling Store snapshot', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const harness = buildHarness({ snapshot: verifiedSnapshot() });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );

    const result = await service.claim('new-owner', claimDto());

    expect(harness.registry.resolveStore).toHaveBeenCalledWith('apple');
    expect(
      harness.registry.resolveStore.mock.results[0].value.verifyPurchase,
    ).toHaveBeenCalledWith({
      receiptData: 'opaque-proof',
      productRef: 'com.geniport.astara.monthly',
      orderId: 'correlation-only',
    });
    expect(harness.persisted).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          provider: 'apple',
          providerLineageKey: 'original-transaction-1',
          currentOwnerUserId: 'new-owner',
        }),
        expect.objectContaining({
          eventType: 'initial_claim',
          toUserId: 'new-owner',
        }),
        expect.objectContaining({
          storeSnapshotHash: 'a'.repeat(64),
          normalizedState: expect.not.objectContaining({
            rawReceipt: expect.anything(),
          }),
        }),
      ]),
    );
    expect(harness.entitlement.invalidate).toHaveBeenCalledWith('new-owner');
    expect(result.snapshot).toEqual({
      entitlement: { plan: 'pro' },
      subscription: null,
    });
  });

  it('persists a FAMILY_SHARED ownership type on the ledger row from a claim (C5)', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const harness = buildHarness({
      snapshot: verifiedSnapshot({ inAppOwnershipType: 'FAMILY_SHARED' }),
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );

    await service.claim('new-owner', claimDto());

    expect(harness.persisted).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          eventType: 'purchase',
          inAppOwnershipType: 'FAMILY_SHARED',
        }),
      ]),
    );
  });

  it('persists a PURCHASED ownership type on the ledger row from a claim', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const harness = buildHarness({
      snapshot: verifiedSnapshot({ inAppOwnershipType: 'PURCHASED' }),
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );

    await service.claim('new-owner', claimDto());

    expect(harness.persisted).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          eventType: 'purchase',
          inAppOwnershipType: 'PURCHASED',
        }),
      ]),
    );
  });

  it('persists a null ownership type on the ledger row for a Google claim (C5)', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const snapshot = verifiedSnapshot({
      provider: 'google',
      storeSnapshotAt: null,
      inAppOwnershipType: null,
      googleTokenAliases: [
        { purchaseToken: 'current-verified-token', isCurrent: true },
      ],
    });
    const harness = buildHarness({ snapshot });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      { encryption: { key: 'test-encryption-key' } },
    );

    await service.claim('new-owner', { ...claimDto(), provider: 'google' });

    expect(harness.persisted).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          eventType: 'purchase',
          inAppOwnershipType: null,
        }),
      ]),
    );
  });

  it('finds the existing projection by the composite lineage_id+provider key under a write lock, not a bare scalar', async () => {
    // Subscription.lineageId is a composite m:1 relation (joinColumns:
    // ['lineage_id', 'provider']) — passing a bare string as the filter value
    // makes MikroORM try to build an anonymous composite-type comparison,
    // which Postgres rejects ("input of anonymous composite types is not
    // implemented"). A restore against an existing lineage must always hit
    // this path. The read must also take PESSIMISTIC_WRITE, matching the
    // webhook path, so correctness does not rest on the lineage lock alone.
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const snapshot = verifiedSnapshot();
    const lineage = {
      id: 'lineage-1',
      provider: snapshot.provider,
      providerLineageKey: snapshot.providerLineageKey,
      currentOwnerUserId: 'owner-1',
    };
    const projection = {
      id: 'subscription-1',
      isEntitling: true,
      storeSnapshotHash: 'a'.repeat(64),
      storeSnapshotAt: snapshot.storeSnapshotAt,
    };
    const harness = buildHarness({ snapshot, lineage, projection });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );

    await service.claim('owner-1', claimDto());

    expect(harness.tx.findOne).toHaveBeenCalledWith(
      Subscription,
      { lineageId: { id: lineage.id, provider: lineage.provider } },
      { lockMode: LockMode.PESSIMISTIC_WRITE },
    );
  });

  it('invokes the Store verifier with its adapter receiver', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const snapshot = verifiedSnapshot();
    const harness = buildHarness({ snapshot });
    const adapter = {
      verifyStorePurchase: jest.fn(function (input) {
        expect(this).toBe(adapter);
        return Promise.resolve(snapshot);
      }),
    };
    harness.registry.resolveStore.mockReturnValue(adapter);
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );

    await service.claim('new-owner', claimDto());

    expect(adapter.verifyStorePurchase).toHaveBeenCalledWith({
      receiptData: 'opaque-proof',
      productRef: 'com.geniport.astara.monthly',
      orderId: 'correlation-only',
    });
  });

  it('assigns a UUID to a fresh lineage before using it in Store records', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const snapshot = verifiedSnapshot({
      provider: 'google',
      storeSnapshotAt: null,
      googleTokenAliases: [
        { purchaseToken: 'current-verified-token', isCurrent: true },
      ],
    });
    const harness = buildHarness({
      snapshot,
      lineageIdOnCreate: null,
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      { encryption: { key: 'test-encryption-key' } },
    );

    await service.claim('new-owner', { ...claimDto(), provider: 'google' });

    const lineage = harness.persisted.find(
      (item) => item.providerLineageKey === snapshot.providerLineageKey,
    );
    expect(lineage.id).toMatch(
      /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i,
    );
    expect(
      harness.persisted.find(
        (item) => item.purchaseToken === 'current-verified-token',
      ).lineageId,
    ).toBe(lineage.id);
  });

  it('locks a new Google lineage before performing the serialized Store refetch', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const encryptionKey = 'test-encryption-key';
    const snapshot = verifiedSnapshot({
      provider: 'google',
      storeSnapshotAt: null,
      providerLineageKey: 'google-lineage-key',
      googleTokenAliases: [
        { purchaseToken: 'current-google-token', isCurrent: true },
      ],
    });
    const harness = buildHarness({
      snapshot,
      lineage: null,
      projection: null,
    });
    const order: string[] = [];
    let createdLineage;
    harness.tx.create.mockImplementation((entity, data) => {
      if (entity !== SubscriptionLineage) return { id: 'event-1', ...data };
      createdLineage = { ...data, id: 'lineage-new' };
      return createdLineage;
    });
    harness.tx.persist.mockImplementation((value) => {
      order.push('persist');
      if (Array.isArray(value)) harness.persisted.push(...value);
      else harness.persisted.push(value);
      return harness.tx;
    });
    harness.tx.flush.mockImplementation(async () => {
      order.push('flush');
    });
    harness.tx.findOne.mockImplementation(async (entity, where, options) => {
      if (entity !== SubscriptionLineage) return null;
      if (where?.id === 'lineage-new') {
        order.push(
          options?.lockMode === LockMode.PESSIMISTIC_WRITE ? 'lock' : 'find',
        );
        return createdLineage;
      }
      return null;
    });
    const adapter = {
      verifyStorePurchase: jest.fn().mockResolvedValue(snapshot),
      refetchStoreSubscription: jest.fn(async () => {
        order.push('refetch');
        return snapshot;
      }),
    };
    harness.registry.resolveStore.mockReturnValue(adapter);
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      { encryption: { key: encryptionKey } },
    );

    await service.claim('new-owner', {
      ...claimDto(),
      provider: 'google',
      receiptData: 'current-google-token',
    });

    expect(order.indexOf('persist')).toBeLessThan(order.indexOf('refetch'));
    expect(order.indexOf('lock')).toBeLessThan(order.indexOf('refetch'));
  });

  it('is idempotent for an already-owned equal verified snapshot without another ownership or transaction event', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const snapshot = verifiedSnapshot();
    const harness = buildHarness({
      snapshot,
      lineage: {
        id: 'lineage-1',
        provider: 'apple',
        providerLineageKey: snapshot.providerLineageKey,
        currentOwnerUserId: 'owner-1',
      },
      projection: {
        id: 'subscription-1',
        lineageId: 'lineage-1',
        userId: 'owner-1',
        isEntitling: true,
        storeSnapshotAt: snapshot.storeSnapshotAt,
        storeSnapshotHash: snapshot.storeSnapshotHash,
      },
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );

    await service.claim('owner-1', claimDto());

    expect(
      harness.persisted.filter(
        (item) =>
          item.eventType === 'initial_claim' ||
          item.eventType === 'ownership_transfer',
      ),
    ).toHaveLength(0);
    expect(
      harness.persisted.filter(
        (item) => item.storeSnapshotHash === snapshot.storeSnapshotHash,
      ),
    ).toHaveLength(0);
  });

  it('rejects a fresh entitling claim held by a foreign active owner with PAY-002 and zero mutation', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const snapshot = verifiedSnapshot();
    const harness = buildHarness({
      snapshot,
      lineage: {
        id: 'lineage-1',
        provider: 'apple',
        providerLineageKey: snapshot.providerLineageKey,
        currentOwnerUserId: 'old-owner',
      },
      projection: {
        id: 'subscription-1',
        lineageId: 'lineage-1',
        userId: 'old-owner',
        isEntitling: true,
        storeSnapshotAt: new Date('2026-09-11T00:00:00.000Z'),
      },
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );

    await expect(service.claim('new-owner', claimDto())).rejects.toMatchObject({
      code: 'PAY-002',
      status: 409,
    });
    expect(harness.persisted).toHaveLength(0);
    expect(harness.tx.flush).not.toHaveBeenCalled();
    expect(harness.entitlement.invalidate).not.toHaveBeenCalled();
  });

  it('rejects a foreign entitling claim with PAY-002 even when the live owner is no longer entitling (CR-20260929-strict-purchase-ownership: no automatic transfer between live accounts)', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const snapshot = verifiedSnapshot();
    const lineage = {
      id: 'lineage-1',
      provider: 'apple',
      providerLineageKey: snapshot.providerLineageKey,
      currentOwnerUserId: 'old-owner',
    };
    const harness = buildHarness({
      snapshot,
      lineage,
      projection: {
        id: 'subscription-1',
        lineageId: 'lineage-1',
        userId: 'old-owner',
        isEntitling: false,
        storeSnapshotAt: new Date('2026-08-01T00:00:00.000Z'),
      },
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );

    await expect(service.claim('new-owner', claimDto())).rejects.toMatchObject({
      code: 'PAY-002',
      status: 409,
    });

    expect(lineage.currentOwnerUserId).toBe('old-owner');
    expect(harness.persisted).toHaveLength(0);
    expect(harness.tx.flush).not.toHaveBeenCalled();
    expect(harness.entitlement.invalidate).not.toHaveBeenCalled();
  });

  it.each(['expired', 'revoked'])(
    'rejects a foreign %s-snapshot claim against a live owner with PAY-002, without transfer or entitlement grant',
    async (status) => {
      const module = await loadStoreClaimService();
      expect(module).not.toBeNull();
      if (!module) return;

      const snapshot = verifiedSnapshot({
        status,
        isEntitling: false,
        revokedAt: new Date('2026-09-12T00:00:00.000Z'),
        revocationReason: 'store',
      });
      const lineage = {
        id: 'lineage-1',
        provider: 'apple',
        providerLineageKey: snapshot.providerLineageKey,
        currentOwnerUserId: 'old-owner',
      };
      const harness = buildHarness({
        snapshot,
        lineage,
        projection: {
          id: 'subscription-1',
          lineageId: 'lineage-1',
          userId: 'old-owner',
          isEntitling: true,
          storeSnapshotAt: new Date('2026-09-11T00:00:00.000Z'),
        },
      });
      const service = new module.StoreClaimService(
        harness.em,
        harness.registry,
        harness.planService,
        harness.paymentState,
        harness.entitlement,
      );

      await expect(
        service.claim('new-owner', claimDto()),
      ).rejects.toMatchObject({ code: 'PAY-002', status: 409 });

      expect(lineage.currentOwnerUserId).toBe('old-owner');
      expect(
        harness.persisted.filter(
          (item) =>
            item.eventType === 'initial_claim' ||
            item.eventType === 'ownership_transfer',
        ),
      ).toHaveLength(0);
    },
  );

  it('serializes concurrent claim attempts around the lineage lock to one owner and one ownership event', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const snapshot = verifiedSnapshot();
    const lineage = {
      id: 'lineage-1',
      provider: 'apple',
      providerLineageKey: snapshot.providerLineageKey,
      currentOwnerUserId: undefined,
    };
    const harness = buildHarness({ snapshot, lineage, projection: null });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );

    const attempts = await Promise.allSettled([
      service.claim('owner-a', claimDto()),
      service.claim('owner-b', claimDto()),
    ]);

    expect(lineage.currentOwnerUserId).toMatch(/owner-a|owner-b/);
    expect(
      harness.persisted.filter(
        (item) =>
          item.eventType === 'initial_claim' ||
          item.eventType === 'ownership_transfer',
      ),
    ).toHaveLength(1);
    expect(harness.tx.findOne).toHaveBeenCalledWith(
      SubscriptionLineage,
      expect.any(Object),
      expect.objectContaining({ lockMode: LockMode.PESSIMISTIC_WRITE }),
    );
    expect(
      attempts.filter((attempt) => attempt.status === 'fulfilled'),
    ).toHaveLength(1);
  });

  it('persists verified Google current and linked token aliases without placing token material in the immutable snapshot ledger', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const snapshot = verifiedSnapshot({
      provider: 'google',
      storeSnapshotAt: null,
      providerSubscriptionId: 'GPA.1234',
      providerLineageKey: 'older-verified-token',
      googleTokenAliases: [
        { purchaseToken: 'current-verified-token', isCurrent: true },
        { purchaseToken: 'older-verified-token', isCurrent: false },
      ],
    });
    const harness = buildHarness({ snapshot });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      { encryption: { key: 'test-encryption-key' } },
    );

    await service.claim('owner-1', {
      ...claimDto(),
      provider: 'google',
    });

    expect(harness.persisted).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          purchaseToken: 'current-verified-token',
          purchaseTokenHash: expect.stringMatching(/^[a-f0-9]{64}$/),
        }),
        expect.objectContaining({
          purchaseToken: 'older-verified-token',
          purchaseTokenHash: expect.stringMatching(/^[a-f0-9]{64}$/),
        }),
        expect.objectContaining({
          normalizedState: expect.not.objectContaining({
            purchaseToken: expect.anything(),
            linkedPurchaseToken: expect.anything(),
          }),
        }),
      ]),
    );
  });

  it('applies a changed Google state with the same expiry from the fresh Store read under the lineage lock', async () => {
    const initialSnapshot = verifiedSnapshot({
      provider: 'google',
      autoRenewing: true,
      storeSnapshotAt: null,
      storeSnapshotHash: 'a'.repeat(64),
    });
    const freshSnapshot = verifiedSnapshot({
      provider: 'google',
      autoRenewing: false,
      status: 'grace_period',
      storeSnapshotAt: null,
      storeSnapshotHash: 'b'.repeat(64),
    });
    const projection = {
      id: 'subscription-1',
      lineageId: 'lineage-1',
      userId: 'owner-1',
      isEntitling: true,
      autoRenewing: true,
      storeSnapshotAt: initialSnapshot.storeSnapshotAt,
      storeSnapshotHash: initialSnapshot.storeSnapshotHash,
    };
    const harness = buildHarness({
      snapshot: initialSnapshot,
      projection,
      lineage: {
        id: 'lineage-1',
        provider: 'google',
        providerLineageKey: initialSnapshot.providerLineageKey,
        currentOwnerUserId: 'owner-1',
      },
    });
    const adapter = {
      verifyStorePurchase: jest.fn().mockResolvedValue(initialSnapshot),
      refetchStoreSubscription: jest.fn().mockResolvedValue(freshSnapshot),
    };
    harness.registry.resolveStore.mockReturnValue(adapter);
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      { encryption: { key: 'test-encryption-key' } },
    );

    await service.claim('owner-1', { ...claimDto(), provider: 'google' });

    expect(adapter.refetchStoreSubscription).toHaveBeenCalledWith(
      'opaque-proof',
    );
    expect(projection.autoRenewing).toBe(false);
    expect(projection.status).toBe('grace_period');
    expect(projection.storeSnapshotAt).toBeNull();
    const appliedEvents = harness.persisted.filter(
      (item) =>
        item.normalizedState &&
        item.storeSnapshotHash === freshSnapshot.storeSnapshotHash,
    );
    expect(appliedEvents).toHaveLength(1);
    expect(appliedEvents[0].storeSnapshotAt).toBeNull();
  });

  it('rejects a foreign Google claim on a live-owned lineage with PAY-002 after refetching the locked Store read (no automatic transfer)', async () => {
    const initialSnapshot = verifiedSnapshot({
      provider: 'google',
      storeSnapshotAt: null,
      isEntitling: true,
      storeSnapshotHash: 'a'.repeat(64),
    });
    const freshSnapshot = verifiedSnapshot({
      provider: 'google',
      storeSnapshotAt: null,
      status: 'expired',
      isEntitling: false,
      storeSnapshotHash: 'b'.repeat(64),
    });
    const lineage = {
      id: 'lineage-1',
      provider: 'google',
      storeSnapshotAt: null,
      providerLineageKey: initialSnapshot.providerLineageKey,
      currentOwnerUserId: 'former-owner',
    };
    const projection = {
      id: 'subscription-1',
      lineageId: lineage.id,
      userId: 'former-owner',
      isEntitling: false,
      status: 'expired',
      storeSnapshotAt: freshSnapshot.storeSnapshotAt,
      storeSnapshotHash: freshSnapshot.storeSnapshotHash,
    };
    const harness = buildHarness({
      snapshot: initialSnapshot,
      projection,
      lineage,
    });
    const adapter = {
      verifyStorePurchase: jest.fn().mockResolvedValue(initialSnapshot),
      refetchStoreSubscription: jest.fn().mockResolvedValue(freshSnapshot),
    };
    harness.registry.resolveStore.mockReturnValue(adapter);
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      { encryption: { key: 'test-encryption-key' } },
    );

    await expect(
      service.claim('new-owner', { ...claimDto(), provider: 'google' }),
    ).rejects.toMatchObject({ code: 'PAY-002', status: 409 });

    expect(adapter.refetchStoreSubscription).toHaveBeenCalledWith(
      'opaque-proof',
    );
    expect(lineage.currentOwnerUserId).toBe('former-owner');
    expect(
      harness.persisted.filter(
        (item) =>
          item.eventType === 'initial_claim' ||
          item.eventType === 'ownership_transfer',
      ),
    ).toHaveLength(0);
    expect(
      harness.persisted.filter((item) => item.normalizedState),
    ).toHaveLength(0);
  });

  it('resolves an old verified Google token alias to its locked canonical lineage before a newer provider-lineage fallback', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const encryptionKey = 'test-encryption-key';
    const oldPurchaseToken = 'old-verified-token';
    const oldPurchaseTokenHash = createHmac('sha256', encryptionKey)
      .update(oldPurchaseToken)
      .digest('hex');
    const snapshot = verifiedSnapshot({
      provider: 'google',
      storeSnapshotAt: null,
      providerSubscriptionId: 'GPA.5678',
      providerLineageKey: 'newer-provider-lineage-key',
      googleTokenAliases: [
        { purchaseToken: 'current-verified-token', isCurrent: true },
        { purchaseToken: oldPurchaseToken, isCurrent: false },
      ],
    });
    const canonicalLineage = {
      id: 'canonical-lineage',
      provider: 'google',
      storeSnapshotAt: null,
      providerLineageKey: oldPurchaseToken,
      currentOwnerUserId: 'owner-1',
    };
    const harness = buildHarness({
      snapshot,
      lineage: canonicalLineage,
      aliases: [
        {
          id: 'google-token-alias-1',
          lineageId: canonicalLineage.id,
          purchaseTokenHash: oldPurchaseTokenHash,
          purchaseToken: oldPurchaseToken,
          firstSeenAt: new Date('2026-09-01T00:00:00.000Z'),
          lastSeenAt: new Date('2026-09-01T00:00:00.000Z'),
        },
      ],
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      { encryption: { key: encryptionKey } },
    );

    await service.claim('owner-1', {
      ...claimDto(),
      provider: 'google',
    });

    expect(harness.tx.find).toHaveBeenCalledWith(SubscriptionGoogleTokenAlias, {
      purchaseTokenHash: {
        $in: expect.arrayContaining([oldPurchaseTokenHash]),
      },
    });
    expect(harness.tx.findOne).toHaveBeenCalledWith(
      SubscriptionLineage,
      { id: canonicalLineage.id },
      { lockMode: LockMode.PESSIMISTIC_WRITE },
    );
    expect(harness.tx.findOne).not.toHaveBeenCalledWith(
      SubscriptionLineage,
      {
        provider: 'google',
        providerLineageKey: snapshot.providerLineageKey,
      },
      { lockMode: LockMode.PESSIMISTIC_WRITE },
    );
  });

  it('fails closed without mutation when verified Google aliases resolve to distinct lineages', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const encryptionKey = 'test-encryption-key';
    const firstPurchaseToken = 'first-verified-token';
    const secondPurchaseToken = 'second-verified-token';
    const firstPurchaseTokenHash = createHmac('sha256', encryptionKey)
      .update(firstPurchaseToken)
      .digest('hex');
    const secondPurchaseTokenHash = createHmac('sha256', encryptionKey)
      .update(secondPurchaseToken)
      .digest('hex');
    const firstAlias = {
      id: 'google-token-alias-a',
      lineageId: 'lineage-a',
      purchaseTokenHash: firstPurchaseTokenHash,
      purchaseToken: firstPurchaseToken,
      firstSeenAt: new Date('2026-09-01T00:00:00.000Z'),
      lastSeenAt: new Date('2026-09-01T00:00:00.000Z'),
    };
    const secondAlias = {
      id: 'google-token-alias-b',
      lineageId: 'lineage-b',
      purchaseTokenHash: secondPurchaseTokenHash,
      purchaseToken: secondPurchaseToken,
      firstSeenAt: new Date('2026-09-01T00:00:00.000Z'),
      lastSeenAt: new Date('2026-09-01T00:00:00.000Z'),
    };
    const firstAliasLastSeenAt = firstAlias.lastSeenAt;
    const secondAliasLastSeenAt = secondAlias.lastSeenAt;
    const snapshot = verifiedSnapshot({
      provider: 'google',
      storeSnapshotAt: null,
      providerSubscriptionId: 'GPA.9999',
      providerLineageKey: 'current-provider-lineage-key',
      googleTokenAliases: [
        { purchaseToken: firstPurchaseToken, isCurrent: true },
        { purchaseToken: secondPurchaseToken, isCurrent: false },
      ],
    });
    const harness = buildHarness({
      snapshot,
      aliases: [secondAlias, firstAlias],
      lineagesById: {
        'lineage-a': {
          id: 'lineage-a',
          provider: 'google',
          providerLineageKey: 'first-provider-lineage-key',
          currentOwnerUserId: 'owner-1',
        },
        'lineage-b': {
          id: 'lineage-b',
          provider: 'google',
          providerLineageKey: 'second-provider-lineage-key',
          currentOwnerUserId: 'owner-1',
        },
      },
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      { encryption: { key: encryptionKey } },
    );

    await expect(
      service.claim('owner-1', { ...claimDto(), provider: 'google' }),
    ).rejects.toMatchObject({ code: 'PAY-001', status: 400 });

    expect(harness.tx.findOne).toHaveBeenNthCalledWith(
      1,
      SubscriptionLineage,
      { id: 'lineage-a' },
      { lockMode: LockMode.PESSIMISTIC_WRITE },
    );
    expect(harness.tx.findOne).toHaveBeenNthCalledWith(
      2,
      SubscriptionLineage,
      { id: 'lineage-b' },
      { lockMode: LockMode.PESSIMISTIC_WRITE },
    );
    expect(firstAlias.lineageId).toBe('lineage-a');
    expect(secondAlias.lineageId).toBe('lineage-b');
    expect(firstAlias.lastSeenAt).toBe(firstAliasLastSeenAt);
    expect(secondAlias.lastSeenAt).toBe(secondAliasLastSeenAt);
    expect(firstAlias.lastSeenAsCurrentAt).toBeUndefined();
    expect(secondAlias.lastSeenAsCurrentAt).toBeUndefined();
    expect(harness.tx.create).not.toHaveBeenCalled();
    expect(harness.tx.persist).not.toHaveBeenCalled();
    expect(harness.tx.flush).not.toHaveBeenCalled();
    expect(harness.entitlement.invalidate).not.toHaveBeenCalled();
  });

  it('retries a concurrent first-lineage uniqueness violation once and re-locks the lineage', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const snapshot = verifiedSnapshot();
    const canonicalLineage = {
      id: 'lineage-1',
      provider: snapshot.provider,
      providerLineageKey: snapshot.providerLineageKey,
      currentOwnerUserId: undefined,
    };
    const harness = buildHarness({ snapshot });
    let transactionAttempt = 0;
    harness.em.transactional.mockImplementation(async (callback) => {
      transactionAttempt += 1;
      return callback(harness.tx);
    });
    harness.tx.findOne.mockImplementation(async (entity) => {
      if (entity === SubscriptionLineage) {
        return transactionAttempt === 1 ? null : canonicalLineage;
      }
      if (entity === Subscription) return null;
      return null;
    });
    harness.tx.flush
      .mockRejectedValueOnce(
        Object.assign(new Error('duplicate subscription lineage'), {
          code: '23505',
          constraint: 'subscription_lineages_provider_lineage_key_unique',
        }),
      )
      .mockResolvedValueOnce(undefined);
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );

    const result = await service.claim('owner-1', claimDto());

    const lineageLookups = harness.tx.findOne.mock.calls.filter(
      ([entity, where]) =>
        entity === SubscriptionLineage &&
        where.provider === snapshot.provider &&
        where.providerLineageKey === snapshot.providerLineageKey,
    );
    expect(harness.em.transactional).toHaveBeenCalledTimes(2);
    expect(lineageLookups).toHaveLength(2);
    expect(lineageLookups).toEqual(
      expect.arrayContaining([
        [
          SubscriptionLineage,
          {
            provider: snapshot.provider,
            providerLineageKey: snapshot.providerLineageKey,
          },
          { lockMode: LockMode.PESSIMISTIC_WRITE },
        ],
      ]),
    );
    expect(result.id).toBe('subscription-1');
    expect(harness.entitlement.invalidate).toHaveBeenCalledWith('owner-1');
  });

  it('retries a concurrent Google alias uniqueness violation once through the winning lineage', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const encryptionKey = 'test-encryption-key';
    const purchaseToken = 'current-verified-token';
    const purchaseTokenHash = createHmac('sha256', encryptionKey)
      .update(purchaseToken)
      .digest('hex');
    const snapshot = verifiedSnapshot({
      provider: 'google',
      storeSnapshotAt: null,
      providerSubscriptionId: 'GPA.9999',
      providerLineageKey: 'losing-provider-lineage-key',
      googleTokenAliases: [{ purchaseToken, isCurrent: true }],
    });
    const winningLineage = {
      id: 'winning-lineage',
      provider: 'google',
      storeSnapshotAt: null,
      providerLineageKey: 'winning-provider-lineage-key',
      currentOwnerUserId: undefined,
    };
    const winningAlias = {
      id: 'winning-alias',
      lineageId: winningLineage.id,
      purchaseTokenHash,
      purchaseToken,
      firstSeenAt: new Date('2026-09-01T00:00:00.000Z'),
      lastSeenAt: new Date('2026-09-01T00:00:00.000Z'),
    };
    const harness = buildHarness({ snapshot });
    let transactionAttempt = 0;
    harness.em.transactional.mockImplementation(async (callback) => {
      transactionAttempt += 1;
      const persistedAtStart = harness.persisted.length;
      try {
        return await callback(harness.tx);
      } catch (error) {
        harness.persisted.splice(persistedAtStart);
        throw error;
      }
    });
    harness.tx.find.mockImplementation(async (entity) => {
      if (entity === SubscriptionGoogleTokenAlias) {
        return transactionAttempt === 1 ? [] : [winningAlias];
      }
      return [];
    });
    harness.tx.findOne.mockImplementation(async (entity, where) => {
      if (entity === SubscriptionLineage) {
        if (where.id === winningLineage.id) return winningLineage;
        return null;
      }
      if (entity === Subscription) return null;
      return null;
    });
    harness.tx.flush
      .mockRejectedValueOnce(
        Object.assign(new Error('duplicate Google token alias'), {
          code: '23505',
          constraint:
            'subscription_google_token_aliases_purchase_token_hash_unique',
        }),
      )
      .mockResolvedValueOnce(undefined);
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      { encryption: { key: encryptionKey } },
    );

    const result = await service.claim('owner-1', {
      ...claimDto(),
      provider: 'google',
    });

    expect(harness.em.transactional).toHaveBeenCalledTimes(2);
    expect(harness.tx.findOne).toHaveBeenCalledWith(
      SubscriptionLineage,
      { id: winningLineage.id },
      { lockMode: LockMode.PESSIMISTIC_WRITE },
    );
    expect(winningLineage.currentOwnerUserId).toBe('owner-1');
    expect(
      harness.persisted.filter((item) => item.eventType === 'initial_claim'),
    ).toHaveLength(1);
    expect(result.id).toBe('subscription-1');
    expect(harness.entitlement.invalidate).toHaveBeenCalledWith('owner-1');
  });

  it('claims the webhook and applies only a newer verified Store snapshot in one transaction', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const snapshot = verifiedSnapshot({
      storeSnapshotAt: new Date('2026-09-13T00:00:00.000Z'),
      storeSnapshotHash: 'b'.repeat(64),
      latestTransactionId: 'transaction-2',
    });
    const projection = {
      id: 'subscription-1',
      lineageId: 'lineage-1',
      userId: 'owner-1',
      planId: 'plan-1',
      provider: 'apple',
      providerSubscriptionId: 'orig-tx-1',
      isEntitling: true,
      storeSnapshotAt: null,
      storeSnapshotHash: 'a'.repeat(64),
    };
    const harness = buildHarness({
      snapshot,
      lineage: {
        id: 'lineage-1',
        provider: 'apple',
        providerLineageKey: snapshot.providerLineageKey,
        currentOwnerUserId: 'owner-1',
      },
      projection,
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );

    const result = await service.processStoreWebhook(
      'apple',
      {
        provider: 'apple',
        eventId: 'apple-notification-1',
        eventType: 'renewed',
        providerSubscriptionId: snapshot.providerLineageKey,
        occurredAt: new Date('2026-09-13T00:00:00.000Z'),
      },
      async () => snapshot,
    );

    expect(result).toEqual({ status: 'ok' });
    expect(projection.storeSnapshotHash).toBe('b'.repeat(64));
    expect(harness.persisted).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          provider: 'apple',
          eventId: 'apple-notification-1',
          outcome: 'applied',
        }),
        expect.objectContaining({
          lineageId: 'lineage-1',
          storeSnapshotHash: 'b'.repeat(64),
          eventType: 'renewal',
        }),
      ]),
    );
    expect(harness.tx.create).toHaveBeenCalledWith(
      WebhookEvent,
      expect.objectContaining({ eventId: 'apple-notification-1' }),
    );
  });

  it('locks the existing projection by the composite lineage_id+provider key during a webhook claim', async () => {
    // Same composite-relation requirement as the mobile-triggered claim path
    // (see the equivalent test above) — the webhook path has its own
    // findOne(Subscription, { lineageId: ... }) call site.
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const snapshot = verifiedSnapshot({
      storeSnapshotAt: new Date('2026-09-13T00:00:00.000Z'),
      storeSnapshotHash: 'b'.repeat(64),
    });
    const lineage = {
      id: 'lineage-1',
      provider: 'apple',
      providerLineageKey: snapshot.providerLineageKey,
      currentOwnerUserId: 'owner-1',
    };
    const projection = {
      id: 'subscription-1',
      isEntitling: true,
      storeSnapshotAt: null,
      storeSnapshotHash: 'a'.repeat(64),
    };
    const harness = buildHarness({ snapshot, lineage, projection });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );

    await service.processStoreWebhook(
      'apple',
      {
        provider: 'apple',
        eventId: 'apple-notification-composite-key',
        eventType: 'renewed',
        providerSubscriptionId: snapshot.providerLineageKey,
        occurredAt: new Date('2026-09-13T00:00:00.000Z'),
      },
      async () => snapshot,
    );

    expect(harness.tx.findOne).toHaveBeenCalledWith(
      Subscription,
      { lineageId: { id: lineage.id, provider: lineage.provider } },
      { lockMode: LockMode.PESSIMISTIC_WRITE },
    );
  });

  it('locks the durable lineage from the authenticated Apple signal before refetching Store state', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const snapshot = verifiedSnapshot({
      storeSnapshotAt: new Date('2026-09-13T00:00:00.000Z'),
      storeSnapshotHash: 'b'.repeat(64),
    });
    const lineage = {
      id: 'lineage-1',
      provider: 'apple',
      providerLineageKey: snapshot.providerLineageKey,
      currentOwnerUserId: 'owner-1',
    };
    const projection = {
      id: 'subscription-1',
      lineageId: lineage.id,
      userId: 'owner-1',
      storeSnapshotAt: null,
      storeSnapshotHash: 'a'.repeat(64),
    };
    const harness = buildHarness({ snapshot, lineage, projection });
    const order: string[] = [];
    harness.tx.findOne.mockImplementation(async (entity, where) => {
      if (entity === SubscriptionLineage) {
        order.push(`lineage:${where.providerLineageKey}`);
        return lineage;
      }
      if (entity === Subscription) return projection;
      return null;
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );
    const refetch = jest.fn(async () => {
      order.push('refetch');
      return snapshot;
    });

    await expect(
      service.processStoreWebhook(
        'apple',
        storeWebhookEvent({ eventId: 'apple-ordering' }),
        refetch,
      ),
    ).resolves.toEqual({ status: 'ok' });

    expect(order).toEqual([
      `lineage:${snapshot.providerLineageKey}`,
      'refetch',
    ]);
    expect(harness.tx.findOne).toHaveBeenCalledWith(
      SubscriptionLineage,
      {
        provider: 'apple',
        providerLineageKey: snapshot.providerLineageKey,
      },
      { lockMode: LockMode.PESSIMISTIC_WRITE },
    );
  });

  it('resolves and locks the Google token alias lineage before refetching Store state', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const encryptionKey = 'test-encryption-key';
    const purchaseToken = 'verified-current-token';
    const snapshot = verifiedSnapshot({
      provider: 'google',
      storeSnapshotAt: null,
      providerLineageKey: 'google-lineage-key',
      storeSnapshotHash: 'b'.repeat(64),
      googleTokenAliases: [{ purchaseToken, isCurrent: true }],
    });
    const lineage = {
      id: 'lineage-1',
      provider: 'google',
      storeSnapshotAt: null,
      providerLineageKey: 'google-lineage-key',
      currentOwnerUserId: 'owner-1',
    };
    const projection = {
      id: 'subscription-1',
      lineageId: lineage.id,
      userId: 'owner-1',
      storeSnapshotAt: null,
      storeSnapshotHash: 'a'.repeat(64),
    };
    const tokenHash = createHmac('sha256', encryptionKey)
      .update(purchaseToken)
      .digest('hex');
    const harness = buildHarness({
      snapshot,
      lineage,
      projection,
      aliases: [{ lineageId: lineage.id, purchaseTokenHash: tokenHash }],
    });
    const order: string[] = [];
    const aliases = [{ lineageId: lineage.id, purchaseTokenHash: tokenHash }];
    harness.tx.find.mockImplementation(async (entity, where) => {
      if (entity !== SubscriptionGoogleTokenAlias) return [];
      order.push('alias');
      const condition = where.purchaseTokenHash;
      const hashes =
        typeof condition === 'string' ? [condition] : condition.$in;
      return aliases.filter((alias) =>
        hashes.includes(alias.purchaseTokenHash),
      );
    });
    harness.tx.findOne.mockImplementation(async (entity, where) => {
      if (entity === SubscriptionLineage) {
        order.push(`lineage:${where.id}`);
        return lineage;
      }
      if (entity === Subscription) return projection;
      return null;
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      { encryption: { key: encryptionKey } },
    );
    const refetch = jest.fn(async () => {
      order.push('refetch');
      return snapshot;
    });

    await expect(
      service.processStoreWebhook(
        'google',
        storeWebhookEvent({
          provider: 'google',
          eventId: 'google-ordering',
          providerSubscriptionId: purchaseToken,
        }),
        refetch,
      ),
    ).resolves.toEqual({ status: 'ok' });

    expect(order.indexOf('alias')).toBeLessThan(order.indexOf('refetch'));
    expect(order.indexOf(`lineage:${lineage.id}`)).toBeLessThan(
      order.indexOf('refetch'),
    );
  });

  it('persists a newly verified Google token alias when a webhook applies a fresh snapshot', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const encryptionKey = 'test-encryption-key';
    const oldPurchaseToken = 'old-verified-token';
    const oldPurchaseTokenHash = createHmac('sha256', encryptionKey)
      .update(oldPurchaseToken)
      .digest('hex');
    const snapshot = verifiedSnapshot({
      provider: 'google',
      storeSnapshotAt: null,
      providerSubscriptionId: 'GPA.1234',
      providerLineageKey: 'google-lineage',
      storeSnapshotHash: 'b'.repeat(64),
      googleTokenAliases: [
        { purchaseToken: 'new-current-token', isCurrent: true },
        { purchaseToken: oldPurchaseToken, isCurrent: false },
      ],
    });
    const oldAlias = {
      id: 'google-token-alias-1',
      lineageId: 'lineage-1',
      purchaseTokenHash: oldPurchaseTokenHash,
      purchaseToken: oldPurchaseToken,
      firstSeenAt: new Date('2026-09-01T00:00:00.000Z'),
      lastSeenAt: new Date('2026-09-01T00:00:00.000Z'),
    };
    const harness = buildHarness({
      snapshot,
      aliases: [oldAlias],
      lineage: {
        id: 'lineage-1',
        provider: 'google',
        providerLineageKey: 'google-lineage',
        currentOwnerUserId: 'owner-1',
      },
      projection: {
        id: 'subscription-1',
        lineageId: 'lineage-1',
        userId: 'owner-1',
        storeSnapshotAt: null,
        storeSnapshotHash: 'a'.repeat(64),
      },
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      { encryption: { key: encryptionKey } },
    );

    await service.processStoreWebhook(
      'google',
      {
        provider: 'google',
        eventId: 'pubsub-message-1',
        eventType: 'renewed',
        providerSubscriptionId: oldPurchaseToken,
        occurredAt: new Date('2026-09-13T00:00:00.000Z'),
      },
      async () => snapshot,
    );

    expect(harness.persisted).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          lineageId: 'lineage-1',
          purchaseToken: 'new-current-token',
          lastSeenAsCurrentAt: expect.any(Date),
        }),
      ]),
    );
    expect(oldAlias.lastSeenAt).toEqual(expect.any(Date));
  });

  it('persists a newly verified Google token alias when the canonical state is unchanged', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const encryptionKey = 'test-encryption-key';
    const oldPurchaseToken = 'old-verified-token';
    const newPurchaseToken = 'new-current-token';
    const oldPurchaseTokenHash = createHmac('sha256', encryptionKey)
      .update(oldPurchaseToken)
      .digest('hex');
    const snapshot = verifiedSnapshot({
      provider: 'google',
      storeSnapshotAt: null,
      providerSubscriptionId: 'GPA.1234',
      providerLineageKey: 'google-lineage',
      storeSnapshotHash: 'a'.repeat(64),
      googleTokenAliases: [
        { purchaseToken: newPurchaseToken, isCurrent: true },
        { purchaseToken: oldPurchaseToken, isCurrent: false },
      ],
    });
    const oldAlias = {
      id: 'google-token-alias-1',
      lineageId: 'lineage-1',
      purchaseTokenHash: oldPurchaseTokenHash,
      purchaseToken: oldPurchaseToken,
      firstSeenAt: new Date('2026-09-01T00:00:00.000Z'),
      lastSeenAt: new Date('2026-09-01T00:00:00.000Z'),
    };
    const harness = buildHarness({
      snapshot,
      aliases: [oldAlias],
      lineage: {
        id: 'lineage-1',
        provider: 'google',
        providerLineageKey: 'google-lineage',
        currentOwnerUserId: 'owner-1',
      },
      projection: {
        id: 'subscription-1',
        lineageId: 'lineage-1',
        storeSnapshotAt: null,
        storeSnapshotHash: snapshot.storeSnapshotHash,
      },
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      { encryption: { key: encryptionKey } },
    );

    await expect(
      service.processStoreWebhook(
        'google',
        storeWebhookEvent({
          provider: 'google',
          eventId: 'google-alias-noop',
          providerSubscriptionId: oldPurchaseToken,
        }),
        async () => snapshot,
      ),
    ).resolves.toEqual({ status: 'ignored_noop' });

    expect(harness.persisted).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          lineageId: 'lineage-1',
          purchaseToken: newPurchaseToken,
          lastSeenAsCurrentAt: expect.any(Date),
        }),
      ]),
    );
  });

  it('rolls back the webhook claim and returns retryable PAY-001 when verified Google aliases resolve to multiple lineages', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const encryptionKey = 'test-encryption-key';
    const firstToken = 'first-verified-token';
    const secondToken = 'second-verified-token';
    const snapshot = verifiedSnapshot({
      provider: 'google',
      storeSnapshotAt: null,
      providerSubscriptionId: 'GPA.ambiguous',
      providerLineageKey: firstToken,
      googleTokenAliases: [
        { purchaseToken: firstToken, isCurrent: true },
        { purchaseToken: secondToken, isCurrent: false },
      ],
    });
    const harness = buildHarness({
      snapshot,
      lineagesById: {
        'lineage-a': {
          id: 'lineage-a',
          provider: 'google',
          providerLineageKey: firstToken,
          currentOwnerUserId: undefined,
        },
      },
      aliases: [
        {
          id: 'alias-a',
          lineageId: 'lineage-a',
          purchaseTokenHash: createHmac('sha256', encryptionKey)
            .update(firstToken)
            .digest('hex'),
        },
        {
          id: 'alias-b',
          lineageId: 'lineage-b',
          purchaseTokenHash: createHmac('sha256', encryptionKey)
            .update(secondToken)
            .digest('hex'),
        },
      ],
    });
    rollBackPersistedOnFailure(harness);
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      { encryption: { key: encryptionKey } },
    );
    const refetch = jest.fn().mockResolvedValue(snapshot);

    await expect(
      service.processStoreWebhook(
        'google',
        storeWebhookEvent({
          provider: 'google',
          eventId: 'pubsub-ambiguous-aliases',
          providerSubscriptionId: firstToken,
        }),
        refetch,
      ),
    ).rejects.toMatchObject({ code: 'PAY-001', status: 503 });

    expect(refetch).toHaveBeenCalledTimes(1);
    expect(harness.persisted).toHaveLength(0);
    expect(harness.entitlement.invalidate).not.toHaveBeenCalled();
  });

  it('treats a duplicate provider event as a no-op before refetching or writing a ledger row', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const snapshot = verifiedSnapshot();
    const harness = buildHarness({ snapshot });
    rollBackPersistedOnFailure(harness);
    harness.tx.flush.mockRejectedValueOnce(
      Object.assign(new Error('duplicate webhook'), {
        code: '23505',
        constraint: 'webhook_event_provider_event_id_unique',
      }),
    );
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );
    const refetch = jest.fn().mockResolvedValue(snapshot);

    await expect(
      service.processStoreWebhook('apple', storeWebhookEvent(), refetch),
    ).resolves.toEqual({ status: 'already_processed' });

    expect(refetch).not.toHaveBeenCalled();
    expect(harness.persisted).toHaveLength(0);
  });

  it('rolls back an event claim and exposes an unexpected transactional failure as retryable PAY-001/503', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const snapshot = verifiedSnapshot();
    const harness = buildHarness({ snapshot });
    rollBackPersistedOnFailure(harness);
    harness.tx.flush.mockRejectedValueOnce(new Error('database unavailable'));
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );

    await expect(
      service.processStoreWebhook(
        'apple',
        storeWebhookEvent({ eventId: 'apple-retryable-failure' }),
        jest.fn().mockResolvedValue(snapshot),
      ),
    ).rejects.toMatchObject({ code: 'PAY-001', status: 503 });

    expect(harness.persisted).toHaveLength(0);
    expect(harness.entitlement.invalidate).not.toHaveBeenCalled();
  });

  it('records a stale webhook outcome without appending a snapshot ledger row', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const snapshot = verifiedSnapshot({
      storeSnapshotAt: new Date('2026-09-12T00:00:00.000Z'),
      storeSnapshotHash: 'a'.repeat(64),
    });
    const projection = {
      id: 'subscription-1',
      lineageId: 'lineage-1',
      userId: 'owner-1',
      storeSnapshotAt: new Date('2026-09-13T00:00:00.000Z'),
      storeSnapshotHash: 'b'.repeat(64),
    };
    const harness = buildHarness({
      snapshot,
      projection,
      lineage: {
        id: 'lineage-1',
        provider: 'apple',
        providerLineageKey: snapshot.providerLineageKey,
        currentOwnerUserId: 'owner-1',
      },
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );

    await expect(
      service.processStoreWebhook(
        'apple',
        storeWebhookEvent({ eventId: 'apple-stale-event' }),
        jest.fn().mockResolvedValue(snapshot),
      ),
    ).resolves.toEqual({ status: 'ignored_stale' });

    expect(
      harness.persisted.filter((item) => item.normalizedState),
    ).toHaveLength(0);
  });

  it('records an equal timestamp and matching snapshot hash as a no-op', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const snapshot = verifiedSnapshot();
    const harness = buildHarness({
      snapshot,
      projection: {
        id: 'subscription-1',
        lineageId: 'lineage-1',
        userId: 'owner-1',
        storeSnapshotAt: snapshot.storeSnapshotAt,
        storeSnapshotHash: snapshot.storeSnapshotHash,
      },
      lineage: {
        id: 'lineage-1',
        provider: 'apple',
        providerLineageKey: snapshot.providerLineageKey,
        currentOwnerUserId: 'owner-1',
      },
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );
    const refetch = jest.fn().mockResolvedValue(snapshot);

    await expect(
      service.processStoreWebhook(
        'apple',
        storeWebhookEvent({ eventId: 'apple-equal-hash' }),
        refetch,
      ),
    ).resolves.toEqual({ status: 'ignored_noop' });

    expect(refetch).toHaveBeenCalledTimes(1);
    expect(
      harness.persisted.filter((item) => item.normalizedState),
    ).toHaveLength(0);
  });

  it('treats a newer Apple signed marker with unchanged canonical state as a no-op', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const snapshot = verifiedSnapshot({
      storeSnapshotAt: new Date('2026-09-13T00:00:00.000Z'),
      storeSnapshotHash: 'a'.repeat(64),
    });
    const harness = buildHarness({
      snapshot,
      projection: {
        id: 'subscription-1',
        lineageId: 'lineage-1',
        userId: 'owner-1',
        storeSnapshotAt: new Date('2026-09-12T00:00:00.000Z'),
        storeSnapshotId: 'snapshot-older',
        storeSnapshotHash: snapshot.storeSnapshotHash,
      },
      lineage: {
        id: 'lineage-1',
        provider: 'apple',
        providerLineageKey: snapshot.providerLineageKey,
        currentOwnerUserId: 'owner-1',
      },
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );

    await expect(
      service.processStoreWebhook(
        'apple',
        storeWebhookEvent({ eventId: 'apple-newer-marker-same-state' }),
        jest.fn().mockResolvedValue(snapshot),
      ),
    ).resolves.toEqual({ status: 'ignored_noop' });

    expect(
      harness.persisted.filter((item) => item.normalizedState),
    ).toHaveLength(0);
    expect(harness.persisted).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          id: 'subscription-1',
          storeSnapshotAt: snapshot.storeSnapshotAt,
          storeSnapshotId: snapshot.storeSnapshotId,
        }),
      ]),
    );
  });

  it('advances an Apple signed marker without a duplicate ledger row during direct claim', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const snapshot = verifiedSnapshot({
      storeSnapshotAt: new Date('2026-09-13T00:00:00.000Z'),
      storeSnapshotHash: 'a'.repeat(64),
    });
    const projection = {
      id: 'subscription-1',
      lineageId: 'lineage-1',
      userId: 'owner-1',
      isEntitling: true,
      storeSnapshotAt: new Date('2026-09-12T00:00:00.000Z'),
      storeSnapshotId: 'snapshot-older',
      storeSnapshotHash: snapshot.storeSnapshotHash,
    };
    const harness = buildHarness({
      snapshot,
      projection,
      lineage: {
        id: 'lineage-1',
        provider: 'apple',
        providerLineageKey: snapshot.providerLineageKey,
        currentOwnerUserId: 'owner-1',
      },
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );

    await service.claim('owner-1', claimDto());

    expect(projection.storeSnapshotAt).toEqual(snapshot.storeSnapshotAt);
    expect(projection.storeSnapshotId).toBe(snapshot.storeSnapshotId);
    expect(
      harness.persisted.filter((item) => item.normalizedState),
    ).toHaveLength(0);
  });

  it('refetches a delayed Google signal and leaves the already-current canonical state untouched', async () => {
    const encryptionKey = 'test-encryption-key';
    const purchaseToken = 'delayed-google-token';
    const snapshot = verifiedSnapshot({
      provider: 'google',
      storeSnapshotAt: null,
      status: 'grace_period',
      isEntitling: true,
      autoRenewing: false,
      storeSnapshotHash: 'b'.repeat(64),
      googleTokenAliases: [{ purchaseToken, isCurrent: true }],
    });
    const projection = {
      id: 'subscription-1',
      lineageId: 'lineage-1',
      userId: 'owner-1',
      status: 'grace_period',
      isEntitling: true,
      autoRenewing: false,
      storeSnapshotAt: snapshot.storeSnapshotAt,
      storeSnapshotHash: snapshot.storeSnapshotHash,
    };
    const harness = buildHarness({
      snapshot,
      projection,
      lineage: {
        id: 'lineage-1',
        provider: 'google',
        providerLineageKey: snapshot.providerLineageKey,
        currentOwnerUserId: 'owner-1',
      },
      aliases: [
        {
          lineageId: 'lineage-1',
          purchaseTokenHash: createHmac('sha256', encryptionKey)
            .update(purchaseToken)
            .digest('hex'),
        },
      ],
    });
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      { encryption: { key: encryptionKey } },
    );
    const refetch = jest.fn().mockResolvedValue(snapshot);

    await expect(
      service.processStoreWebhook(
        'google',
        storeWebhookEvent({
          provider: 'google',
          eventId: 'delayed-google-event',
          providerSubscriptionId: purchaseToken,
        }),
        refetch,
      ),
    ).resolves.toEqual({ status: 'ignored_noop' });

    expect(refetch).toHaveBeenCalledTimes(1);
    expect(projection.storeSnapshotAt).toBeNull();
    expect(projection).toMatchObject({
      status: 'grace_period',
      autoRenewing: false,
      storeSnapshotHash: snapshot.storeSnapshotHash,
    });
    expect(
      harness.persisted.filter((item) => item.normalizedState),
    ).toHaveLength(0);
  });

  it('records null Google snapshot time on the webhook evidence for an applied Store state', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const encryptionKey = 'test-encryption-key';
    const purchaseToken = 'google-webhook-token';
    const snapshot = verifiedSnapshot({
      provider: 'google',
      storeSnapshotAt: null,
      storeSnapshotHash: 'b'.repeat(64),
      googleTokenAliases: [{ purchaseToken, isCurrent: true }],
    });
    const harness = buildHarness({
      snapshot,
      lineage: {
        id: 'lineage-1',
        provider: 'google',
        providerLineageKey: snapshot.providerLineageKey,
        currentOwnerUserId: 'owner-1',
      },
      projection: {
        id: 'subscription-1',
        lineageId: 'lineage-1',
        userId: 'owner-1',
        storeSnapshotAt: null,
        storeSnapshotHash: 'a'.repeat(64),
      },
      aliases: [
        {
          lineageId: 'lineage-1',
          purchaseTokenHash: createHmac('sha256', encryptionKey)
            .update(purchaseToken)
            .digest('hex'),
        },
      ],
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
      { encryption: { key: encryptionKey } },
    );

    await expect(
      service.processStoreWebhook(
        'google',
        storeWebhookEvent({
          provider: 'google',
          eventId: 'google-null-marker',
          providerSubscriptionId: purchaseToken,
        }),
        jest.fn().mockResolvedValue(snapshot),
      ),
    ).resolves.toEqual({ status: 'ok' });

    expect(harness.persisted).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          eventId: 'google-null-marker',
          storeSnapshotAt: null,
          outcome: 'applied',
        }),
        expect.objectContaining({
          normalizedState: expect.any(Object),
          storeSnapshotAt: null,
          storeSnapshotHash: snapshot.storeSnapshotHash,
        }),
      ]),
    );
  });

  it('rolls back an unresolved equal-marker Apple state for a provider retry', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const snapshot = verifiedSnapshot({
      status: 'expired',
      isEntitling: false,
      storeSnapshotHash: 'b'.repeat(64),
      currentPeriodEnd: new Date('2026-09-12T00:00:00.000Z'),
    });
    const projection = {
      id: 'subscription-1',
      lineageId: 'lineage-1',
      userId: 'owner-1',
      status: 'active',
      isEntitling: true,
      storeSnapshotAt: snapshot.storeSnapshotAt,
      storeSnapshotHash: 'a'.repeat(64),
      currentPeriodEnd: new Date('2026-10-01T00:00:00.000Z'),
    };
    const harness = buildHarness({
      snapshot,
      projection,
      lineage: {
        id: 'lineage-1',
        provider: 'apple',
        providerLineageKey: snapshot.providerLineageKey,
        currentOwnerUserId: 'owner-1',
      },
    });
    rollBackPersistedOnFailure(harness);
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );
    const refetch = jest.fn().mockResolvedValue(snapshot);

    await expect(
      service.processStoreWebhook(
        'apple',
        storeWebhookEvent({ eventId: 'apple-equal-conflict' }),
        refetch,
      ),
    ).rejects.toMatchObject({ code: 'PAY-001', status: 503 });

    expect(refetch).toHaveBeenCalledTimes(2);
    expect(projection).toMatchObject({
      status: 'active',
      isEntitling: true,
      storeSnapshotHash: 'a'.repeat(64),
    });
    expect(harness.persisted).toHaveLength(0);
  });

  it('preserves a newer projection current product, pending change, period, and status when a delayed Store event arrives', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const snapshot = verifiedSnapshot({
      currentProductId: 'com.geniport.astara.monthly',
      billingPeriod: 'monthly',
      status: 'active',
      pendingProductId: null,
      pendingEffectiveAt: null,
      currentPeriodEnd: new Date('2026-10-01T00:00:00.000Z'),
      storeSnapshotAt: new Date('2026-09-12T00:00:00.000Z'),
      storeSnapshotHash: 'a'.repeat(64),
    });
    const projection = {
      id: 'subscription-1',
      lineageId: 'lineage-1',
      userId: 'owner-1',
      currentProductId: 'com.geniport.astara.annual',
      billingPeriod: 'yearly',
      status: 'grace_period',
      pendingProductId: 'com.geniport.astara.monthly',
      pendingEffectiveAt: new Date('2026-10-13T00:00:00.000Z'),
      currentPeriodEnd: new Date('2027-09-13T00:00:00.000Z'),
      storeSnapshotAt: new Date('2026-09-13T00:00:00.000Z'),
      storeSnapshotHash: 'b'.repeat(64),
    };
    const harness = buildHarness({
      snapshot,
      projection,
      lineage: {
        id: 'lineage-1',
        provider: 'apple',
        providerLineageKey: snapshot.providerLineageKey,
        currentOwnerUserId: 'owner-1',
      },
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );

    await service.processStoreWebhook(
      'apple',
      storeWebhookEvent({ eventId: 'apple-delayed-event' }),
      jest.fn().mockResolvedValue(snapshot),
    );

    expect(projection).toMatchObject({
      currentProductId: 'com.geniport.astara.annual',
      billingPeriod: 'yearly',
      status: 'grace_period',
      pendingProductId: 'com.geniport.astara.monthly',
      pendingEffectiveAt: new Date('2026-10-13T00:00:00.000Z'),
      currentPeriodEnd: new Date('2027-09-13T00:00:00.000Z'),
      storeSnapshotHash: 'b'.repeat(64),
    });
    expect(
      harness.persisted.filter((item) => item.normalizedState),
    ).toHaveLength(0);
  });

  it('writes exactly one immutable ledger row for an applied snapshot despite a later replay with a new provider event id', async () => {
    const module = await loadStoreClaimService();
    expect(module).not.toBeNull();
    if (!module) return;

    const snapshot = verifiedSnapshot({
      storeSnapshotAt: new Date('2026-09-13T00:00:00.000Z'),
      storeSnapshotHash: 'b'.repeat(64),
    });
    const harness = buildHarness({
      snapshot,
      projection: {
        id: 'subscription-1',
        lineageId: 'lineage-1',
        userId: 'owner-1',
        storeSnapshotAt: new Date('2026-09-12T00:00:00.000Z'),
        storeSnapshotHash: 'a'.repeat(64),
      },
      lineage: {
        id: 'lineage-1',
        provider: 'apple',
        providerLineageKey: snapshot.providerLineageKey,
        currentOwnerUserId: 'owner-1',
      },
    });
    const service = new module.StoreClaimService(
      harness.em,
      harness.registry,
      harness.planService,
      harness.paymentState,
      harness.entitlement,
    );

    await service.processStoreWebhook(
      'apple',
      storeWebhookEvent({ eventId: 'apple-applied-once' }),
      jest.fn().mockResolvedValue(snapshot),
    );
    await service.processStoreWebhook(
      'apple',
      storeWebhookEvent({ eventId: 'apple-replay-new-event-id' }),
      jest.fn().mockResolvedValue(snapshot),
    );

    expect(
      harness.persisted.filter(
        (item) =>
          item.normalizedState &&
          item.storeSnapshotHash === snapshot.storeSnapshotHash,
      ),
    ).toHaveLength(1);
  });

  describe('orphaned first-purchase recovery (C6)', () => {
    it('recovers an orphaned Apple purchase from a SUBSCRIBED webhook as an unowned lineage + projection', async () => {
      const module = await loadStoreClaimService();
      expect(module).not.toBeNull();
      if (!module) return;

      const snapshot = verifiedSnapshot();
      const harness = buildHarness({ snapshot });
      const service = new module.StoreClaimService(
        harness.em,
        harness.registry,
        harness.planService,
        harness.paymentState,
        harness.entitlement,
      );

      const result = await service.processStoreWebhook(
        'apple',
        storeWebhookEvent({
          eventType: 'purchased',
          eventId: 'apple-orphan-recovery-1',
        }),
        async () => snapshot,
      );

      expect(result).toEqual({ status: 'ok' });
      expect(harness.persisted).toEqual(
        expect.arrayContaining([
          expect.objectContaining({
            provider: 'apple',
            providerLineageKey: snapshot.providerLineageKey,
          }),
          expect.objectContaining({
            eventType: 'purchase',
            latestTransactionId: snapshot.latestTransactionId,
          }),
          expect.objectContaining({
            eventId: 'apple-orphan-recovery-1',
            outcome: 'applied',
          }),
        ]),
      );
      const recoveredLineage = harness.persisted.find(
        (item) => item.providerLineageKey === snapshot.providerLineageKey,
      );
      const recoveredProjection = harness.persisted.find(
        (item) => item.planId === 'plan-1',
      );
      expect(recoveredLineage.currentOwnerUserId).toBeUndefined();
      expect(recoveredProjection.userId).toBeUndefined();
      expect(harness.entitlement.invalidate).not.toHaveBeenCalled();
    });

    it('does not recover an orphaned Google purchase — Google has no verified inline webhook snapshot', async () => {
      const module = await loadStoreClaimService();
      expect(module).not.toBeNull();
      if (!module) return;

      const snapshot = verifiedSnapshot({
        provider: 'google',
        storeSnapshotAt: null,
      });
      const harness = buildHarness({ snapshot });
      const service = new module.StoreClaimService(
        harness.em,
        harness.registry,
        harness.planService,
        harness.paymentState,
        harness.entitlement,
        { encryption: { key: 'test-encryption-key' } },
      );

      const result = await service.processStoreWebhook(
        'google',
        storeWebhookEvent({
          provider: 'google',
          eventType: 'purchased',
          eventId: 'google-orphan-not-recovered',
          providerSubscriptionId: 'some-purchase-token',
        }),
        async () => snapshot,
      );

      expect(result).toEqual({ status: 'ignored_no_lineage' });
      expect(
        harness.persisted.filter(
          (item) => item.providerLineageKey || item.normalizedState,
        ),
      ).toHaveLength(0);
    });

    it('binds a recovered orphaned Apple lineage to the restoring user and grants Pro on a subsequent legitimate restore', async () => {
      const module = await loadStoreClaimService();
      expect(module).not.toBeNull();
      if (!module) return;

      const snapshot = verifiedSnapshot();
      const orphanHarness = buildHarness({ snapshot });
      const orphanService = new module.StoreClaimService(
        orphanHarness.em,
        orphanHarness.registry,
        orphanHarness.planService,
        orphanHarness.paymentState,
        orphanHarness.entitlement,
      );

      await orphanService.processStoreWebhook(
        'apple',
        storeWebhookEvent({
          eventType: 'purchased',
          eventId: 'apple-orphan-recovery-2',
        }),
        async () => snapshot,
      );
      const recoveredLineage = orphanHarness.persisted.find(
        (item) => item.providerLineageKey === snapshot.providerLineageKey,
      );
      const recoveredProjection = orphanHarness.persisted.find(
        (item) => item.planId === 'plan-1',
      );
      expect(recoveredLineage.currentOwnerUserId).toBeUndefined();

      const restoreHarness = buildHarness({
        lineage: recoveredLineage,
        projection: recoveredProjection,
        snapshot,
      });
      const restoreService = new module.StoreClaimService(
        restoreHarness.em,
        restoreHarness.registry,
        restoreHarness.planService,
        restoreHarness.paymentState,
        restoreHarness.entitlement,
      );

      const result = await restoreService.claim('real-user', claimDto());

      expect(recoveredLineage.currentOwnerUserId).toBe('real-user');
      expect(restoreHarness.entitlement.invalidate).toHaveBeenCalledWith(
        'real-user',
      );
      expect(result.snapshot).toEqual({
        entitlement: { plan: 'pro' },
        subscription: null,
      });
    });

    it('is idempotent for a duplicate delivery of an orphan-recovering webhook (no second lineage, no duplicate ledger row)', async () => {
      const module = await loadStoreClaimService();
      expect(module).not.toBeNull();
      if (!module) return;

      const snapshot = verifiedSnapshot();
      const harness = buildHarness({ snapshot });
      const service = new module.StoreClaimService(
        harness.em,
        harness.registry,
        harness.planService,
        harness.paymentState,
        harness.entitlement,
      );
      const event = storeWebhookEvent({
        eventType: 'purchased',
        eventId: 'apple-orphan-duplicate',
      });

      const first = await service.processStoreWebhook(
        'apple',
        event,
        async () => snapshot,
      );
      expect(first).toEqual({ status: 'ok' });

      harness.tx.flush.mockRejectedValueOnce(
        Object.assign(new Error('duplicate webhook'), {
          code: '23505',
          constraint: 'webhook_event_provider_event_id_unique',
        }),
      );
      const second = await service.processStoreWebhook(
        'apple',
        event,
        async () => snapshot,
      );

      expect(second).toEqual({ status: 'already_processed' });
      expect(
        harness.persisted.filter(
          (item) => item.providerLineageKey === snapshot.providerLineageKey,
        ),
      ).toHaveLength(1);
      expect(
        harness.persisted.filter((item) => item.eventType === 'purchase'),
      ).toHaveLength(1);
    });
  });

  describe('releaseLineageOwner (CR-20260929-strict-purchase-ownership manual recovery)', () => {
    it('releases an owned lineage: owner becomes null, a manual_release audit row is written, and the prior owner cache is invalidated', async () => {
      const module = await loadStoreClaimService();
      expect(module).not.toBeNull();
      if (!module) return;

      const lineage = {
        id: 'lineage-1',
        provider: 'apple',
        providerLineageKey: 'original-transaction-1',
        currentOwnerUserId: 'owner-1',
      };
      const projection = {
        id: 'subscription-1',
        lineageId: 'lineage-1',
        userId: 'owner-1',
        storeSnapshotId: 'snapshot-99',
        storeSnapshotHash: 'b'.repeat(64),
      };
      const harness = buildHarness({ lineage, projection });
      const service = new module.StoreClaimService(
        harness.em,
        harness.registry,
        harness.planService,
        harness.paymentState,
        harness.entitlement,
      );

      await service.releaseLineageOwner('lineage-1');

      expect(lineage.currentOwnerUserId).toBeNull();
      expect(harness.persisted).toEqual(
        expect.arrayContaining([
          expect.objectContaining({
            eventType: 'manual_release',
            fromUserId: 'owner-1',
            toUserId: null,
            storeSnapshotId: 'snapshot-99',
            storeSnapshotHash: 'b'.repeat(64),
          }),
        ]),
      );
      expect(harness.tx.flush).toHaveBeenCalled();
      expect(harness.entitlement.invalidate).toHaveBeenCalledWith('owner-1');
      expect(harness.entitlement.invalidate).toHaveBeenCalledTimes(1);
    });

    it('releases an owned lineage that has no projection without violating the NOT NULL audit columns', async () => {
      // Reachable: the C3 path binds ownership from a stale-but-entitling
      // snapshot without applying it, so an owned lineage can have no
      // projection row. `store_snapshot_id`/`store_snapshot_hash` are NOT
      // NULL, so the audit insert must supply a marker rather than undefined.
      const module = await loadStoreClaimService();
      expect(module).not.toBeNull();
      if (!module) return;

      const lineage = {
        id: 'lineage-1',
        provider: 'apple',
        providerLineageKey: 'original-transaction-1',
        currentOwnerUserId: 'owner-1',
      };
      const harness = buildHarness({ lineage, projection: null });
      const service = new module.StoreClaimService(
        harness.em,
        harness.registry,
        harness.planService,
        harness.paymentState,
        harness.entitlement,
      );

      await service.releaseLineageOwner('lineage-1');

      expect(lineage.currentOwnerUserId).toBeNull();
      const audit = harness.persisted.find(
        (row: any) => row?.eventType === 'manual_release',
      );
      expect(audit).toBeDefined();
      expect(audit.storeSnapshotId).toBeTruthy();
      expect(audit.storeSnapshotHash).toBeTruthy();
      expect(String(audit.storeSnapshotHash).length).toBeLessThanOrEqual(64);
      expect(harness.entitlement.invalidate).toHaveBeenCalledWith('owner-1');
    });

    it('is idempotent no-op on an already-unowned lineage: no audit row, no cache-wide invalidation', async () => {
      const module = await loadStoreClaimService();
      expect(module).not.toBeNull();
      if (!module) return;

      const lineage = {
        id: 'lineage-1',
        provider: 'apple',
        providerLineageKey: 'original-transaction-1',
        currentOwnerUserId: null,
      };
      const harness = buildHarness({ lineage, projection: null });
      const service = new module.StoreClaimService(
        harness.em,
        harness.registry,
        harness.planService,
        harness.paymentState,
        harness.entitlement,
      );

      await service.releaseLineageOwner('lineage-1');

      expect(lineage.currentOwnerUserId).toBeNull();
      expect(harness.persisted).toHaveLength(0);
      expect(harness.entitlement.invalidate).not.toHaveBeenCalled();
    });

    it('completes the two-step recovery: release then a different account restores through the verified claim path', async () => {
      const module = await loadStoreClaimService();
      expect(module).not.toBeNull();
      if (!module) return;

      const lineage = {
        id: 'lineage-1',
        provider: 'apple',
        providerLineageKey: 'original-transaction-1',
        currentOwnerUserId: 'old-owner',
      };
      const releaseHarness = buildHarness({
        lineage,
        projection: {
          id: 'subscription-1',
          lineageId: 'lineage-1',
          userId: 'old-owner',
          storeSnapshotId: 'snapshot-1',
          storeSnapshotHash: 'c'.repeat(64),
        },
      });
      const releaseService = new module.StoreClaimService(
        releaseHarness.em,
        releaseHarness.registry,
        releaseHarness.planService,
        releaseHarness.paymentState,
        releaseHarness.entitlement,
      );

      await releaseService.releaseLineageOwner('lineage-1');

      expect(lineage.currentOwnerUserId).toBeNull();
      expect(releaseHarness.entitlement.invalidate).toHaveBeenCalledWith(
        'old-owner',
      );

      const restoreSnapshot = verifiedSnapshot();
      const restoreHarness = buildHarness({
        lineage,
        projection: {
          id: 'subscription-1',
          lineageId: 'lineage-1',
          userId: null,
          isEntitling: false,
          storeSnapshotHash: 'stale-projection-hash',
        },
        snapshot: restoreSnapshot,
      });
      const restoreService = new module.StoreClaimService(
        restoreHarness.em,
        restoreHarness.registry,
        restoreHarness.planService,
        restoreHarness.paymentState,
        restoreHarness.entitlement,
      );

      await restoreService.claim('new-owner', claimDto());

      expect(lineage.currentOwnerUserId).toBe('new-owner');
      expect(
        restoreHarness.persisted.filter(
          (item) => item.eventType === 'initial_claim',
        ),
      ).toHaveLength(1);
    });
  });
});
