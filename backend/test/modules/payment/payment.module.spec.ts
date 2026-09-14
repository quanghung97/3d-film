// @ts-nocheck
import { MODULE_METADATA } from '@nestjs/common/constants';

import { PaymentModule } from '@/modules/payment/payment.module';
import { EntitlementService } from '@/modules/payment/services/entitlement.service';
import { ENTITLEMENT_READER } from '@common/security/entitlement-reader';

describe('PaymentModule', () => {
  it('aliases the entitlement reader to the cache-owning service instance', () => {
    const providers = Reflect.getMetadata(
      MODULE_METADATA.PROVIDERS,
      PaymentModule,
    );

    expect(providers).toContainEqual({
      provide: ENTITLEMENT_READER,
      useExisting: EntitlementService,
    });
  });
});
