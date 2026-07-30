// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { SubscriptionExpiryTask } from '@/schedule/tasks/subscription-expiry.task';
import { SubscriptionStatus } from '@/modules/payment/enums';
import { mockPinoLoggers } from '../../config/logger-stub';

describe('SubscriptionExpiryTask', () => {
  let task: SubscriptionExpiryTask;
  let lockExecute: jest.Mock;
  let nativeUpdate: jest.Mock;
  let transactional: jest.Mock;

  beforeEach(async () => {
    lockExecute = jest.fn();
    nativeUpdate = jest.fn();

    const tx = {
      nativeUpdate,
      getConnection: () => ({ execute: lockExecute }),
      getTransactionContext: () => undefined,
    };
    transactional = jest.fn((cb: (tx: typeof tx) => Promise<void>) => cb(tx));

    const em = { transactional };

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

  it('acquires lock and expires subscriptions', async () => {
    lockExecute.mockResolvedValue([{ locked: true }]);
    nativeUpdate.mockResolvedValueOnce(3).mockResolvedValueOnce(1);

    await task.handleExpiry();

    expect(nativeUpdate).toHaveBeenCalledTimes(2);
  });

  it('skips when lock is held by another pod', async () => {
    lockExecute.mockResolvedValue([{ locked: false }]);

    await task.handleExpiry();

    expect(nativeUpdate).not.toHaveBeenCalled();
  });

  it('gracefully handles lock acquisition failure', async () => {
    lockExecute.mockRejectedValue(new Error('Connection error'));

    await expect(task.handleExpiry()).resolves.toBeUndefined();
    expect(nativeUpdate).not.toHaveBeenCalled();
  });
});
