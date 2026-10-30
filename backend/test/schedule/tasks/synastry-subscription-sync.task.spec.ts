// @ts-nocheck
import { jest } from '@jest/globals';

import { SynastrySubscriptionSyncTask } from '@/modules/synastry/schedules/synastry-subscription-sync.task';
import { SubscriptionStatus } from '@/modules/payment/enums';
import { Subscription } from '@/modules/payment/entities/subscription.entity';
import { Plan } from '@/modules/payment/entities/plan.entity';

/**
 * `batches` — an array of Subscription-page arrays returned in order for
 * successive `tx.find(Subscription, ...)` calls (cursor pagination, HIGH-21);
 * a single-page test just needs one array (the loop stops once a page comes
 * back shorter than the batch size / empty).
 */
function makeTx(batches: any[][], plans: any[] = []) {
  let call = 0;
  return {
    find: jest.fn().mockImplementation((entity: any, where: any) => {
      if (entity === Subscription) {
        const page = batches[call] ?? [];
        call++;
        return Promise.resolve(page);
      }
      if (entity === Plan) {
        const ids: string[] = where?.id?.$in ?? [];
        return Promise.resolve(plans.filter((p) => ids.includes(p.id)));
      }
      return Promise.resolve([]);
    }),
    getConnection: jest.fn().mockReturnValue({
      execute: jest.fn().mockResolvedValue(undefined),
    }),
    getTransactionContext: jest.fn().mockReturnValue(undefined),
  };
}

function makeEmForTask(tx: any) {
  const forked = {
    transactional: jest.fn().mockImplementation(async (cb: any) => cb(tx)),
  };
  return { fork: jest.fn().mockReturnValue(forked) };
}

describe('SynastrySubscriptionSyncTask', () => {
  let logger: any;
  let wallet: any;

  beforeEach(() => {
    jest.clearAllMocks();
    logger = {
      warn: jest.fn(),
      error: jest.fn(),
      info: jest.fn(),
      debug: jest.fn(),
    };
    wallet = {
      applyRepurchaseUnlock: jest.fn().mockResolvedValue(undefined),
      applyYearlyTopup: jest.fn().mockResolvedValue(undefined),
      applyDropLock: jest.fn().mockResolvedValue(undefined),
    };
  });

  function build(subscriptions: any[], plans: any[] = []) {
    const tx = makeTx([subscriptions], plans);
    const em = makeEmForTask(tx);
    return {
      task: new SynastrySubscriptionSyncTask(logger, em as any, wallet),
      tx,
    };
  }

  it('HIGH-23: takes the advisory xact lock before scanning', async () => {
    const { task, tx } = build([]);
    await task.handleSync();
    expect(tx.getConnection().execute).toHaveBeenCalledWith(
      'select pg_advisory_xact_lock(?, ?)',
      expect.any(Array),
      'all',
      undefined,
    );
  });

  it('HIGH-18: yearly active subscription (by plan slug) grants the +4 top-up and unlocks content', async () => {
    const plan = { id: 'pl1', slug: 'yearly' };
    const sub = {
      id: 's1',
      userId: 'u1',
      planId: 'pl1',
      status: SubscriptionStatus.ACTIVE,
      lineageId: 'lineage-1',
    };
    const { task } = build([sub], [plan]);

    await task.handleSync();

    expect(wallet.applyRepurchaseUnlock).toHaveBeenCalledWith(
      'u1',
      'lineage-1',
    );
    expect(wallet.applyYearlyTopup).toHaveBeenCalledWith('u1', 'lineage-1');
    expect(wallet.applyDropLock).not.toHaveBeenCalled();
  });

  it('monthly active subscription (plan slug ≠ yearly) unlocks content but does NOT top up', async () => {
    const plan = { id: 'pl1', slug: 'monthly' };
    const sub = {
      id: 's1',
      userId: 'u1',
      planId: 'pl1',
      status: SubscriptionStatus.ACTIVE,
      lineageId: 'lineage-1',
    };
    const { task } = build([sub], [plan]);

    await task.handleSync();

    expect(wallet.applyRepurchaseUnlock).toHaveBeenCalledWith(
      'u1',
      'lineage-1',
    );
    expect(wallet.applyYearlyTopup).not.toHaveBeenCalled();
  });

  it('HIGH-18: a promo-priced yearly plan (priceYearly >= 12x monthly) is NOT misclassified when its slug is not yearly', async () => {
    const plan = {
      id: 'pl1',
      slug: 'monthly',
      priceMonthly: 10,
      priceYearly: 130, // would have tripped the old price heuristic
    };
    const sub = {
      id: 's1',
      userId: 'u1',
      planId: 'pl1',
      status: SubscriptionStatus.ACTIVE,
      lineageId: 'lineage-1',
    };
    const { task } = build([sub], [plan]);

    await task.handleSync();

    expect(wallet.applyYearlyTopup).not.toHaveBeenCalled();
  });

  it('expired subscription drops the lock (no unlock, no top-up)', async () => {
    const sub = {
      id: 's1',
      userId: 'u1',
      planId: 'pl1',
      status: SubscriptionStatus.EXPIRED,
      lineageId: 'lineage-1',
    };
    const { task } = build([sub], [{ id: 'pl1', slug: 'yearly' }]);

    await task.handleSync();

    expect(wallet.applyDropLock).toHaveBeenCalledWith('u1');
    expect(wallet.applyRepurchaseUnlock).not.toHaveBeenCalled();
    expect(wallet.applyYearlyTopup).not.toHaveBeenCalled();
  });

  it('delegates the yearly anniversary gate to the wallet service (C2 — per-lineage, not pre-checked here)', async () => {
    const plan = { id: 'pl1', slug: 'yearly' };
    const sub = {
      id: 's1',
      userId: 'u1',
      planId: 'pl1',
      status: SubscriptionStatus.ACTIVE,
      lineageId: 'lineage-1',
    };
    const { task } = build([sub], [plan]);

    await task.handleSync();

    // The task no longer pre-checks a wallet timestamp — it always calls
    // applyYearlyTopup for an active yearly sub; the per-lineage gate lives
    // in SynastryWalletService.applyYearlyTopup (see its own spec).
    expect(wallet.applyYearlyTopup).toHaveBeenCalledWith('u1', 'lineage-1');
    expect(wallet.applyRepurchaseUnlock).toHaveBeenCalledWith(
      'u1',
      'lineage-1',
    );
  });

  it('resolves an unset lineageId to undefined rather than throwing', async () => {
    const plan = { id: 'pl1', slug: 'yearly' };
    const sub = {
      id: 's1',
      userId: 'u1',
      planId: 'pl1',
      status: SubscriptionStatus.ACTIVE,
      // No lineageId set — Free/legacy row; must not crash the task.
    };
    const { task } = build([sub], [plan]);

    await task.handleSync();

    expect(wallet.applyRepurchaseUnlock).toHaveBeenCalledWith('u1', undefined);
  });

  it('HIGH-21: pages through multiple batches, preloading Plan once per batch (no N+1)', async () => {
    const planA = { id: 'plA', slug: 'yearly' };
    const planB = { id: 'plB', slug: 'monthly' };
    const batch1 = [
      {
        id: 's1',
        userId: 'u1',
        planId: 'plA',
        status: SubscriptionStatus.ACTIVE,
        lineageId: 'lineage-1',
      },
      {
        id: 's2',
        userId: 'u2',
        planId: 'plB',
        status: SubscriptionStatus.ACTIVE,
        lineageId: 'lineage-2',
      },
    ];
    const batch2 = [
      {
        id: 's3',
        userId: 'u3',
        planId: 'plA',
        status: SubscriptionStatus.EXPIRED,
        lineageId: 'lineage-3',
      },
    ];
    const tx = makeTx([batch1, batch2, []], [planA, planB]);
    const em = makeEmForTask(tx);
    const task = new SynastrySubscriptionSyncTask(logger, em as any, wallet);

    await task.handleSync();

    // Every subscription across both pages was processed.
    expect(wallet.applyRepurchaseUnlock).toHaveBeenCalledWith(
      'u1',
      'lineage-1',
    );
    expect(wallet.applyRepurchaseUnlock).toHaveBeenCalledWith(
      'u2',
      'lineage-2',
    );
    expect(wallet.applyDropLock).toHaveBeenCalledWith('u3');
    expect(wallet.applyYearlyTopup).toHaveBeenCalledWith('u1', 'lineage-1');
    expect(wallet.applyYearlyTopup).not.toHaveBeenCalledWith('u2', 'lineage-2');

    // Subscription pages were fetched 3 times (batch1, batch2, empty terminator);
    // Plan lookups happened once per non-empty batch (2), never once per row.
    const subCalls = tx.find.mock.calls.filter(
      (c: any) => c[0] === Subscription,
    );
    const planCalls = tx.find.mock.calls.filter((c: any) => c[0] === Plan);
    expect(subCalls).toHaveLength(3);
    expect(planCalls).toHaveLength(2);
  });
});
