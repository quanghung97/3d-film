// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';

import { CanonicalEntitlementService } from '@/modules/payment/services/canonical-entitlement.service';
import { EntitlementService } from '@/modules/payment/services/entitlement.service';

/**
 * Builds the service over a stubbed canonical reader — the sole source of
 * entitlement since legacy subscription/catalog rows stopped granting it.
 */
async function makeService(tier: 'free' | 'pro') {
  const canonical = { getTier: jest.fn().mockResolvedValue(tier) };
  const moduleRef = await Test.createTestingModule({
    providers: [
      EntitlementService,
      { provide: CanonicalEntitlementService, useValue: canonical },
    ],
  }).compile();
  return { canonical, service: moduleRef.get(EntitlementService) };
}

describe('EntitlementService', () => {
  it('reports the canonical Pro tier as premium', async () => {
    const { service, canonical } = await makeService('pro');

    await expect(service.getTier('user-1')).resolves.toBe('pro');
    await expect(service.isPremium('user-1')).resolves.toBe(true);
    // Both reads share one canonical lookup through the cache.
    expect(canonical.getTier).toHaveBeenCalledTimes(1);
  });

  it('reports the canonical Free tier as not premium', async () => {
    const { service } = await makeService('free');

    await expect(service.getTier('user-1')).resolves.toBe('free');
    await expect(service.isPremium('user-1')).resolves.toBe(false);
  });

  it('caches a result until invalidated, so a burst of checks costs one read', async () => {
    const { service, canonical } = await makeService('free');

    await service.getTier('user-1');
    await service.getTier('user-1');
    expect(canonical.getTier).toHaveBeenCalledTimes(1);

    await service.invalidate('user-1');
    await service.getTier('user-1');
    expect(canonical.getTier).toHaveBeenCalledTimes(2);
  });

  it("caches per user, so one user's tier never answers for another", async () => {
    const canonical = {
      getTier: jest
        .fn()
        .mockImplementation(async (userId: string) =>
          userId === 'pro-user' ? 'pro' : 'free',
        ),
    };
    const moduleRef = await Test.createTestingModule({
      providers: [
        EntitlementService,
        { provide: CanonicalEntitlementService, useValue: canonical },
      ],
    }).compile();
    const service = moduleRef.get(EntitlementService);

    await expect(service.getTier('pro-user')).resolves.toBe('pro');
    await expect(service.getTier('free-user')).resolves.toBe('free');
  });

  it('invalidate() with no user clears every cached tier', async () => {
    const { service, canonical } = await makeService('free');
    await service.getTier('user-1');
    await service.getTier('user-2');
    expect(canonical.getTier).toHaveBeenCalledTimes(2);

    await service.invalidate();

    await service.getTier('user-1');
    expect(canonical.getTier).toHaveBeenCalledTimes(3);
  });
});
