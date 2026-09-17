import { Global, Module } from '@nestjs/common';
import { PaymentModule } from '@/modules/payment/payment.module';
import { QuotaService } from './quota.service';
import { QUOTA_STORE } from './quota-store';
import { QUOTA_READER } from './quota-reader';
import { PgQuotaStore } from './pg-quota-store';

// Imports PaymentModule so `QuotaService`'s `@Optional() @Inject(ENTITLEMENT_READER)`
// actually resolves to `EntitlementService` instead of silently landing null
// (ENTITLEMENT_READER is provided by PaymentModule, not exported anywhere
// else) — without this every quota check fell back to free-tier limits.
// No circular dependency: PaymentModule does not import QuotaModule.
@Global()
@Module({
  imports: [PaymentModule],
  providers: [
    QuotaService,
    { provide: QUOTA_STORE, useClass: PgQuotaStore },
    // Global module, so a feature can inject QUOTA_READER for a display-only
    // remaining count without importing QuotaModule and closing the cycle
    // back through PaymentModule.
    { provide: QUOTA_READER, useExisting: QuotaService },
  ],
  exports: [QuotaService, QUOTA_READER],
})
export class QuotaModule {}
