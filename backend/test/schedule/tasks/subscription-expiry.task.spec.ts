// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { SubscriptionExpiryTask } from '@/modules/payment/schedules/subscription-expiry.task';
import { mockPinoLoggers } from '../../config/logger-stub';

describe('SubscriptionExpiryTask', () => {
  let task: SubscriptionExpiryTask;
  let nativeUpdate: jest.Mock;
  let find: jest.Mock;
  let transactional: jest.Mock;

  beforeEach(async () => {
    nativeUpdate = jest.fn();
    find = jest.fn().mockResolvedValue([]); // default: no affected users

    const tx = { nativeUpdate, find };
    transactional = jest.fn((cb: (tx: typeof tx) => Promise<void>) => cb(tx));

    const forkedEm = { transactional };
    const em = { fork: () => forkedEm };

    const moduleRef = await Test.createTestingModule({
      providers: [
        SubscriptionExpiryTask,
        { provide: EntityManager, useValue: em },
        {
          provide: 'APP_CONFIG',
          useValue: { payment: { gracePeriodDays: 5 } },
        },
        ...mockPinoLoggers('SubscriptionExpiryTask'),
      ],
    }).compile();

    task = moduleRef.get(SubscriptionExpiryTask);
  });

  it('expires subscriptions', async () => {
    nativeUpdate.mockResolvedValueOnce(3).mockResolvedValueOnce(1);

    await task.handleExpiry();

    // 2 Subscription status flips (active-group, past_due-group). No User
    // nativeUpdate call because `find` (capture + remaining-check) returned [].
    expect(nativeUpdate).toHaveBeenCalledTimes(2);
  });

  // HIGH-27: preferredInterpretationLength must be capped back to 'brief'
  // for a user who no longer holds any active subscription after this run.
  it('caps preferredInterpretationLength to brief for a user with no remaining active subscription', async () => {
    nativeUpdate.mockResolvedValueOnce(1).mockResolvedValueOnce(0); // Subscription flips
    find
      .mockResolvedValueOnce([{ userId: 'u1' }]) // capture: expiring active
      .mockResolvedValueOnce([]) // capture: expiring past_due
      .mockResolvedValueOnce([]); // remaining subscriptions for u1 — none left
    nativeUpdate.mockResolvedValueOnce(1); // User cap nativeUpdate

    await task.handleExpiry();

    expect(nativeUpdate).toHaveBeenCalledTimes(3);
    const userCapCall = nativeUpdate.mock.calls[2];
    expect(userCapCall[1]).toMatchObject({ id: { $in: ['u1'] } });
    expect(userCapCall[2]).toEqual({ preferredInterpretationLength: 'brief' });
  });

  it('does NOT cap when the user still holds another active subscription', async () => {
    nativeUpdate.mockResolvedValueOnce(1).mockResolvedValueOnce(0);
    find
      .mockResolvedValueOnce([{ userId: 'u1' }]) // capture: expiring active
      .mockResolvedValueOnce([]) // capture: expiring past_due
      .mockResolvedValueOnce([
        // u1's remaining subscription (e.g. a second, still-active row)
        {
          userId: 'u1',
          status: 'active',
          updatedAt: new Date(),
          currentPeriodEnd: new Date(Date.now() + 86400000),
        },
      ]);

    await task.handleExpiry();

    // Only the 2 Subscription status flips — no User nativeUpdate call.
    expect(nativeUpdate).toHaveBeenCalledTimes(2);
  });
});
