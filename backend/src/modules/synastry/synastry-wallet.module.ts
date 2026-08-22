import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { synastryWalletSchema } from './entities/synastry-wallet.entity';
import { synastryProfileSchema } from './entities/synastry-profile.entity';
import { synastryTurnSchema } from './entities/synastry-turn.entity';
import { SynastryWalletService } from './services/synastry-wallet.service';

/**
 * Headless module for the synastry wallet pool + profile/lock transitions.
 *
 * Deliberately has NO controller so it can be imported by the API
 * (`SynastryModule`), the Worker (`JobModule`, for refund on reply failure),
 * and the Schedule process (`SynastrySubscriptionSyncTask`) without booting an
 * HTTP controller in the latter two. `IdentityModule` is intentionally NOT
 * imported here: `SynastryWalletService` uses `@Optional()` entitlement only,
 * so the Schedule process needs no payment dependency.
 */
@Module({
  imports: [
    MikroOrmModule.forFeature([
      synastryWalletSchema,
      synastryProfileSchema,
      synastryTurnSchema,
    ]),
  ],
  providers: [SynastryWalletService],
  exports: [SynastryWalletService],
})
export class SynastryWalletModule {}
