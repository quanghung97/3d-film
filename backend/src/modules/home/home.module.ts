import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { LifeMapModule } from '@/modules/life-map/life-map.module';
import { VedicModule } from '@/modules/vedic/vedic.module';
import { PaymentModule } from '@/modules/payment/payment.module';
import { userSchema } from '@/modules/users/entities/user.entity';
import { userOnboardingSchema } from '@/modules/onboarding/entities/user-onboarding.entity';
import { birthDataSchema } from '@/modules/identity/entities/birth-data.entity';
import { IdentityModule } from '@/modules/identity/identity.module';

import { HomeService } from './services/home.service';
import { TransitNewsService } from './services/transit-news.service';
import { UpcomingTransitsService } from './services/upcoming-transits.service';
import { HomeController } from './controllers/home.controller';
import { UpcomingTransitCacheService } from './services/upcoming-transit-cache.service';
import { homeUpcomingTransitCacheSchema } from './entities/home-upcoming-transit-cache.entity';

/**
 * F10 home module (API process only). Persists Home upcoming responses in
 * home_upcoming_transit_caches. Transit-news reads
 * panchanga directly and the hero only flips the `life_map_home_visited` flag on
 * the existing `users` row. Registers `user`/`user_onboarding` schemas for
 * direct reads, imports `LifeMapModule` (LifeMapService), `VedicModule`
 * (VedicRestClient, already @Global), and `PaymentModule` (ENTITLEMENT_READER).
 */
@Module({
  imports: [
    MikroOrmModule.forFeature([
      userSchema,
      userOnboardingSchema,
      birthDataSchema,
      homeUpcomingTransitCacheSchema,
    ]),
    LifeMapModule,
    IdentityModule,
    VedicModule,
    PaymentModule,
  ],
  controllers: [HomeController],
  providers: [
    HomeService,
    TransitNewsService,
    UpcomingTransitsService,
    UpcomingTransitCacheService,
  ],
  exports: [HomeService],
})
export class HomeModule {}
