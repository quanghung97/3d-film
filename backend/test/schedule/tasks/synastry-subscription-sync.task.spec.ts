// @ts-nocheck
import { jest } from '@jest/globals';

import { SynastrySubscriptionSyncTask } from '@/modules/synastry/schedules/synastry-subscription-sync.task';
import { SubscriptionStatus } from '@/modules/payment/enums';
import { Subscription } from '@/modules/payment/entities/subscription.entity';
import { Plan } from '@/modules/payment/entities/plan.entity';

function makeTx(subscriptions: any[], plan?: any) {
  return {
    find: jest.fn().mockResolvedValue(subscriptions),
    findOne: jest
      .fn()
      .mockImplementation((e: any) =>
        e === Plan ? Promise.resolve(plan ?? null) : Promise.resolve(null),
      ),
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
      ensureWallet: jest.fn().mockResolvedValue({ lastTopupAt: null }),
      applyRepurchaseUnlock: jest.fn().mockResolvedValue(undefined),
      applyYearlyTopup: jest.fn().mockResolvedValue(undefined),
      applyDropLock: jest.fn().mockResolvedValue(undefined),
    };
  });

  function build(subscriptions: any[], plan?: any) {
    const tx = makeTx(subscriptions, plan);
    const em = makeEmForTask(tx);
    return {
      task: new SynastrySubscriptionSyncTask(logger, em as any, wallet),
      tx,
    };
  }

  it('yearly active subscription grants the +4 top-up and unlocks content', async () => {
    const plan = { priceMonthly: 10, priceYearly: 100 }; // 120 > 100 → yearly
    const sub = {
      userId: 'u1',
      planId: 'pl1',
      status: SubscriptionStatus.ACTIVE,
    };
    const { task } = build([sub], plan);

    await task.handleSync();

    expect(wallet.applyRepurchaseUnlock).toHaveBeenCalledWith('u1');
    expect(wallet.ensureWallet).toHaveBeenCalledWith('u1');
    expect(wallet.applyYearlyTopup).toHaveBeenCalledWith('u1');
    expect(wallet.applyDropLock).not.toHaveBeenCalled();
  });

  it('monthly active subscription unlocks content but does NOT top up', async () => {
    const plan = { priceMonthly: 10, priceYearly: 0 }; // not yearly
    const sub = {
      userId: 'u1',
      planId: 'pl1',
      status: SubscriptionStatus.ACTIVE,
    };
    const { task } = build([sub], plan);

    await task.handleSync();

    expect(wallet.applyRepurchaseUnlock).toHaveBeenCalledWith('u1');
    expect(wallet.applyYearlyTopup).not.toHaveBeenCalled();
  });

  it('expired subscription drops the lock (no unlock, no top-up)', async () => {
    const sub = {
      userId: 'u1',
      planId: 'pl1',
      status: SubscriptionStatus.EXPIRED,
    };
    const { task } = build([sub], { priceMonthly: 10, priceYearly: 100 });

    await task.handleSync();

    expect(wallet.applyDropLock).toHaveBeenCalledWith('u1');
    expect(wallet.applyRepurchaseUnlock).not.toHaveBeenCalled();
    expect(wallet.applyYearlyTopup).not.toHaveBeenCalled();
  });

  it('does not top up if the yearly anniversary has not yet passed', async () => {
    const plan = { priceMonthly: 10, priceYearly: 100 };
    const sub = {
      userId: 'u1',
      planId: 'pl1',
      status: SubscriptionStatus.ACTIVE,
    };
    wallet.ensureWallet.mockResolvedValue({ lastTopupAt: new Date() }); // recent
    const { task } = build([sub], plan);

    await task.handleSync();

    expect(wallet.applyYearlyTopup).not.toHaveBeenCalled();
    expect(wallet.applyRepurchaseUnlock).toHaveBeenCalledWith('u1');
  });
});
