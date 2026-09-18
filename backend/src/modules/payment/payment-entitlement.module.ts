import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { ENTITLEMENT_READER } from '@common/security/entitlement-reader';

import { subscriptionSchema } from './entities/subscription.entity';
import { CanonicalEntitlementService } from './services/canonical-entitlement.service';
import { EntitlementService } from './services/entitlement.service';

@Module({
  imports: [
    MikroOrmModule.forFeature([
      subscriptionSchema,
    ]),
  ],
  providers: [
    CanonicalEntitlementService,
    EntitlementService,
    {
      provide: ENTITLEMENT_READER,
      useExisting: EntitlementService,
    },
  ],
  exports: [
    CanonicalEntitlementService,
    EntitlementService,
    ENTITLEMENT_READER,
  ],
})
export class PaymentEntitlementModule {}