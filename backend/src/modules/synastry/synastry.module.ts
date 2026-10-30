import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { OutboxModule } from '@common/outbox';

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
 * lifecycle and exposes the JWT-protected routes. OutboxModule records the
 * durable preparation/reply command in the reservation transaction.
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
    OutboxModule,
  ],
  controllers: [SynastryController],
  providers: [SynastryService, SynastryStreamService],
  exports: [SynastryService, SynastryWalletModule],
})
export class SynastryModule {}
