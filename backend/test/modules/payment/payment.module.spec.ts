// @ts-nocheck
import { MODULE_METADATA } from '@nestjs/common/constants';

import { PaymentEntitlementModule } from '@/modules/payment/payment-entitlement.module';
import { PaymentModule } from '@/modules/payment/payment.module';
import { EntitlementService } from '@/modules/payment/services/entitlement.service';
import { ENTITLEMENT_READER } from '@common/security/entitlement-reader';

describe('PaymentEntitlementModule', () => {
  it('aliases the entitlement reader to the cache-owning service instance', () => {
    const providers = Reflect.getMetadata(
      MODULE_METADATA.PROVIDERS,
      PaymentEntitlementModule,
    );

    // `useExisting`, not `useClass`: the reader must resolve to the very
    // instance that owns the tier cache, or an invalidate() on one would
    // leave the other serving a stale tier.
    expect(providers).toContainEqual({
      provide: ENTITLEMENT_READER,
      useExisting: EntitlementService,
    });
  });

  it('exports the token, so importing this module is enough to inject it', () => {
    const exports = Reflect.getMetadata(
      MODULE_METADATA.EXPORTS,
      PaymentEntitlementModule,
    );

    expect(exports).toContain(ENTITLEMENT_READER);
  });
});

describe('PaymentModule', () => {
  it(
    're-exports the entitlement module, so a consumer importing the broader ' +
      'PaymentModule still reaches the token',
    () => {
      const exports = Reflect.getMetadata(
        MODULE_METADATA.EXPORTS,
        PaymentModule,
      );

      expect(exports).toContain(PaymentEntitlementModule);
    },
  );
});
