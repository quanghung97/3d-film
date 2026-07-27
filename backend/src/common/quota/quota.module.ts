import { Global, Module } from '@nestjs/common';
import { QuotaService } from './quota.service';
import { QUOTA_STORE } from './quota-store';
import { PgQuotaStore } from './pg-quota-store';

@Global()
@Module({
  providers: [QuotaService, { provide: QUOTA_STORE, useClass: PgQuotaStore }],
  exports: [QuotaService],
})
export class QuotaModule {}
