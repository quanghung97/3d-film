// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { SubscriptionExpiryTask } from '@/modules/payment/schedules/subscription-expiry.task';
import { mockPinoLoggers } from '../../config/logger-stub';

describe('SubscriptionExpiryTask', () => {
  let task: SubscriptionExpiryTask;
  let nativeUpdate: jest.Mock;
  let transactional: jest.Mock;

  beforeEach(async () => {
    nativeUpdate = jest.fn();

    const tx = { nativeUpdate };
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

    expect(nativeUpdate).toHaveBeenCalledTimes(2);
  });
});
