import { Global, Module } from '@nestjs/common';
import { PaymentModule } from '@/modules/payment/payment.module';
import { QuotaService } from './quota.service';
import { QUOTA_STORE } from './quota-store';
import { PgQuotaStore } from './pg-quota-store';

// Imports PaymentModule so `QuotaService`'s `@Optional() @Inject(ENTITLEMENT_READER)`
// actually resolves to `EntitlementService` instead of silently landing null
// (ENTITLEMENT_READER is provided by PaymentModule, not exported anywhere
// else) — without this every quota check fell back to free-tier limits.
// No circular dependency: PaymentModule does not import QuotaModule.
@Global()
@Module({
  imports: [PaymentModule],
  providers: [QuotaService, { provide: QUOTA_STORE, useClass: PgQuotaStore }],
  exports: [QuotaService],
})
export class QuotaModule {}
