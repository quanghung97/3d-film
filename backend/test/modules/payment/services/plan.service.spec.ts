// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';
import { AppException } from '@common/exceptions';

import { PlanService } from '@/modules/payment/services/plan.service';
import { Plan } from '@/modules/payment/entities/plan.entity';

describe('PlanService', () => {
  let service: PlanService;
  let find: jest.Mock;

  const plansFixture: Plan[] = [
    {
      id: 'p1',
      name: 'Monthly',
      priceMonthly: 9,
      priceYearly: 90,
      features: { core: true },
      slug: 'monthly',
      sortOrder: 1,
      productRefs: {
        apple: ['com.geniport.lifelight.monthly'],
        google: ['com.geniport.lifelight.monthly'],
      },
    } as Plan,
    {
      id: 'p2',
      name: 'Yearly',
      priceMonthly: 90,
      priceYearly: 900,
      features: { core: true, save: true },
      slug: 'yearly',
      sortOrder: 2,
      productRefs: {
        apple: ['com.geniport.lifelight.annual'],
        google: ['com.geniport.lifelight.annual'],
      },
    } as Plan,
  ];

  beforeEach(async () => {
    find = jest.fn();

    const moduleRef = await Test.createTestingModule({
      providers: [PlanService, { provide: EntityManager, useValue: { find } }],
    }).compile();

    service = moduleRef.get(PlanService);
  });

  describe('findAll', () => {
    it('fetches from DB on first call', async () => {
      find.mockResolvedValue(plansFixture);

      const result = await service.findAll();

      expect(result).toEqual(plansFixture);
      expect(find).toHaveBeenCalledWith(
        Plan,
        {},
        { orderBy: { sortOrder: 'ASC' } },
      );
    });

    it('returns in-process cached plans on second call within the TTL', async () => {
      find.mockResolvedValue(plansFixture);

      await service.findAll();
      find.mockClear();

      const result = await service.findAll();

      expect(result).toEqual(plansFixture);
      expect(find).not.toHaveBeenCalled();
    });

    it('#52: re-fetches from DB once the cache TTL has elapsed', async () => {
      const nowSpy = jest.spyOn(Date, 'now');
      find.mockResolvedValue(plansFixture);

      nowSpy.mockReturnValue(1_000_000);
      await service.findAll(); // DB hit — caches with expiresAt = 1_000_000 + TTL
      find.mockClear();

      // Still within the TTL window — cache hit, no re-query.
      nowSpy.mockReturnValue(1_000_000 + 60 * 1000);
      await service.findAll();
      expect(find).not.toHaveBeenCalled();

      // Past the TTL — must re-query.
      nowSpy.mockReturnValue(1_000_000 + 6 * 60 * 1000);
      await service.findAll();
      expect(find).toHaveBeenCalledTimes(1);

      nowSpy.mockRestore();
    });
  });

  describe('mapProductToPlan', () => {
    it('returns the plan matching the provider product ref', async () => {
      find.mockResolvedValue(plansFixture);

      const result = await service.mapProductToPlan(
        'apple',
        'com.geniport.lifelight.annual',
      );

      expect(result).toEqual(plansFixture[1]);
    });

    it('throws PAY-005 when no plan matches', async () => {
      find.mockResolvedValue([
        {
          ...plansFixture[0],
          productRefs: {
            apple: ['com.geniport.lifelight.monthly'],
            google: [],
          },
        },
      ]);

      await expect(
        service.mapProductToPlan('google', 'com.geniport.lifelight.monthly'),
      ).rejects.toMatchObject({ code: 'PAY-005' });
    });

    it.each([
      ['apple', 'com.geniport.lifelight.weekly'],
      ['google', 'lifetime_unlock'],
      ['apple', 'mock_product'],
    ])(
      'rejects a retired product even when a legacy catalog row contains %s/%s',
      async (provider, productRef) => {
        find.mockResolvedValue([
          {
            ...plansFixture[0],
            productRefs: { [provider]: [productRef] },
          },
        ]);

        await expect(
          service.mapProductToPlan(provider, productRef),
        ).rejects.toMatchObject({ code: 'PAY-001' });
      },
    );
  });
});
