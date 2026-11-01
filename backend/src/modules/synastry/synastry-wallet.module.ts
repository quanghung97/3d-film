import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';
import { SYNASTRY_ENTITLEMENT_TRANSITION } from '@common/security/synastry-entitlement-transition';
import { PaymentEntitlementModule } from '../payment/payment-entitlement.module';

import { synastryWalletSchema } from './entities/synastry-wallet.entity';
import { synastryProfileSchema } from './entities/synastry-profile.entity';
import { synastryTurnSchema } from './entities/synastry-turn.entity';
import { synastryEntitlementBalanceSchema } from './entities/synastry-entitlement-balance.entity';
import { SynastryWalletService } from './services/synastry-wallet.service';

/**
 * Headless module for the synastry wallet pool + profile/lock transitions.
 *
 * Deliberately has NO controller so it can be imported by the API
 * (`SynastryModule`), the Worker (`JobModule`, for refund on reply failure),
 * and the Schedule process (`SynastrySubscriptionSyncTask`) without booting an
 * HTTP controller in the latter two. The headless PaymentEntitlementModule
 * supplies the canonical entitlement reader without importing payment flows.
 */
@Module({
  imports: [
    PaymentEntitlementModule,
    MikroOrmModule.forFeature([
      synastryWalletSchema,
      synastryProfileSchema,
      synastryTurnSchema,
      synastryEntitlementBalanceSchema,
    ]),
  ],
  providers: [
    SynastryWalletService,
    {
      provide: SYNASTRY_ENTITLEMENT_TRANSITION,
      useExisting: SynastryWalletService,
    },
  ],
  exports: [SynastryWalletService, SYNASTRY_ENTITLEMENT_TRANSITION],
})
export class SynastryWalletModule {}
