// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';
import { SynastryWalletModule } from '@/modules/synastry/synastry-wallet.module';
import { SynastryWalletService } from '@/modules/synastry/services/synastry-wallet.service';
import { CanonicalEntitlementService } from '@/modules/payment/services/canonical-entitlement.service';

describe('SynastryWalletModule entitlement wiring', () => {
  it('resolves Pro through the canonical entitlement provider', async () => {
    const canonical = { getTier: jest.fn().mockResolvedValue('pro') };
    const module = await Test.createTestingModule({
      imports: [SynastryWalletModule],
    })
      .useMocker((token) => {
        if (token === EntityManager || token?.name === 'EntityManager') return { getRepository: () => ({}) };
      })
      .overrideProvider(CanonicalEntitlementService)
      .useValue(canonical)
      .compile();
    try {
      const service = module.get(SynastryWalletService);
      expect(await service['tier']('pro-user')).toBe('pro');
      expect(canonical.getTier).toHaveBeenCalledWith('pro-user');
    } finally {
      await module.close();
    }
  });
});
