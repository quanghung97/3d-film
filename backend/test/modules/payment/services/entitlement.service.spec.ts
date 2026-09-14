// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { EntitlementService } from '@/modules/payment/services/entitlement.service';
import { PaymentStateService } from '@/modules/payment/services/payment-state.service';

describe('EntitlementService', () => {
  it('does not grant entitlement from a legacy active Lifetime plan when no canonical reader is bound', async () => {
    const find = jest.fn();
    const moduleRef = await Test.createTestingModule({
      providers: [
        EntitlementService,
        { provide: EntityManager, useValue: { find } },
      ],
    }).compile();
    const service = moduleRef.get(EntitlementService);

    await expect(service.getTier('user-1')).resolves.toBe('free');
    expect(find).not.toHaveBeenCalled();
  });

  it('uses the canonical aggregate Store snapshot for Pro', async () => {
    const paymentState = {
      getSnapshot: jest.fn().mockResolvedValue({
        entitlement: { plan: 'pro' },
        subscription: {
          provider: 'apple',
          currentProductId: 'com.geniport.lifelight.monthly',
        },
      }),
    };
    const moduleRef = await Test.createTestingModule({
      providers: [
        EntitlementService,
        { provide: PaymentStateService, useValue: paymentState },
      ],
    }).compile();
    const service = moduleRef.get(EntitlementService);

    await expect(service.getTier('user-1')).resolves.toBe('pro');
    await expect(service.isPremium('user-1')).resolves.toBe(true);
    expect(paymentState.getSnapshot).toHaveBeenCalledTimes(1);
  });

  it('caches a canonical Free result until invalidated', async () => {
    const paymentState = {
      getSnapshot: jest.fn().mockResolvedValue({
        entitlement: { plan: 'free' },
        subscription: null,
      }),
    };
    const moduleRef = await Test.createTestingModule({
      providers: [
        EntitlementService,
        { provide: PaymentStateService, useValue: paymentState },
      ],
    }).compile();
    const service = moduleRef.get(EntitlementService);

    await expect(service.isPremium('user-1')).resolves.toBe(false);
    await expect(service.getTier('user-1')).resolves.toBe('free');
    expect(paymentState.getSnapshot).toHaveBeenCalledTimes(1);

    await service.invalidate('user-1');
    await service.getTier('user-1');
    expect(paymentState.getSnapshot).toHaveBeenCalledTimes(2);
  });
});
