import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { IdentityModule } from '@/modules/identity/identity.module';

import { synastryWalletSchema } from './entities/synastry-wallet.entity';
import { synastryProfileSchema } from './entities/synastry-profile.entity';
import { synastryTurnSchema } from './entities/synastry-turn.entity';
import { synastryStreamEventSchema } from './entities/synastry-stream-event.entity';
import { SynastryWalletModule } from './synastry-wallet.module';
import { SynastryService } from './services/synastry.service';
import { SynastryStreamService } from './services/synastry-stream.service';
import { SynastryController } from './controllers/synastry.controller';

/**
 * F11 "Vedic Partner" API module. Owns the SYNASTRY_PROFILE / SYNASTRY_TURN
 * lifecycle and exposes the JWT-protected routes. Reuses `IdentityModule` for
 * `getOrHeal()` and the global `VedicModule` (VedicRestClient) / `SqsModule`
 * (JobDispatcher).
 */
@Module({
  imports: [
    MikroOrmModule.forFeature([
      synastryWalletSchema,
      synastryProfileSchema,
      synastryTurnSchema,
      synastryStreamEventSchema,
    ]),
    SynastryWalletModule,
    IdentityModule,
  ],
  controllers: [SynastryController],
  providers: [SynastryService, SynastryStreamService],
  exports: [SynastryService, SynastryWalletModule],
})
export class SynastryModule {}
