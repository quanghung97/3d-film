import { Global, Module } from '@nestjs/common';

import { PaymentEntitlementModule } from '@/modules/payment/payment-entitlement.module';

import { QuotaService } from './quota.service';
import { QUOTA_STORE } from './quota-store';
import { QUOTA_READER } from './quota-reader';
import { PgQuotaStore } from './pg-quota-store';

@Global()
@Module({
  imports: [PaymentEntitlementModule],
  providers: [
    QuotaService,
    {
      provide: QUOTA_STORE,
      useClass: PgQuotaStore,
    },
    {
      provide: QUOTA_READER,
      useExisting: QuotaService,
    },
  ],
  exports: [
    QuotaService,
    QUOTA_READER,
  ],
})
export class QuotaModule {}