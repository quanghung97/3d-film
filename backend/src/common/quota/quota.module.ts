import { Global, Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { PaymentEntitlementModule } from '@/modules/payment/payment-entitlement.module';

import {
  quotaIdentityAliasSchema,
  quotaSubjectMergeSchema,
  quotaSubjectSchema,
} from './entities';
import { QuotaService } from './quota.service';
import { QUOTA_STORE } from './quota-store';
import { QUOTA_READER } from './quota-reader';
import { PgQuotaStore } from './pg-quota-store';
import { QuotaIdentityService } from './services';

@Global()
@Module({
  imports: [
    // QuotaService and QuotaIdentityService both inject EntityManager (subject
    // resolution, alias lookup, the merge policy). Without a forFeature here
    // Nest cannot resolve it and EVERY process fails to boot — a gap unit
    // tests cannot show, since they inject the EM directly.
    MikroOrmModule.forFeature([
      quotaSubjectSchema,
      quotaIdentityAliasSchema,
      quotaSubjectMergeSchema,
    ]),
    PaymentEntitlementModule,
  ],
  providers: [
    QuotaService,
    QuotaIdentityService,
    {
      provide: QUOTA_STORE,
      useClass: PgQuotaStore,
    },
    {
      provide: QUOTA_READER,
      useExisting: QuotaService,
    },
  ],
  exports: [QuotaService, QuotaIdentityService, QUOTA_READER],
})
export class QuotaModule {}
