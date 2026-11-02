import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { VedicModule } from '@/modules/vedic/vedic.module';
import { PaymentModule } from '@/modules/payment/payment.module';
import { userSchema } from '@/modules/users/entities/user.entity';
import { userOnboardingSchema } from '@/modules/onboarding/entities/user-onboarding.entity';
import { birthDataSchema } from '@/modules/identity/entities/birth-data.entity';
import { IdentityModule } from '@/modules/identity/identity.module';

import { HomeService } from './services/home.service';
import { UpcomingTransitsService } from './services/upcoming-transits.service';
import { HomeController } from './controllers/home.controller';
import { UpcomingTransitCacheService } from './services/upcoming-transit-cache.service';
import { homeUpcomingTransitCacheSchema } from './entities/home-upcoming-transit-cache.entity';

/**
 * F10 Home API routes. Upcoming responses persist in
 * home_upcoming_transit_caches; chart and tab reads use the existing user,
 * onboarding, and birth-data records.
 */
@Module({
  imports: [
    MikroOrmModule.forFeature([
      userSchema,
      userOnboardingSchema,
      birthDataSchema,
      homeUpcomingTransitCacheSchema,
    ]),
    IdentityModule,
    VedicModule,
    PaymentModule,
  ],
  controllers: [HomeController],
  providers: [
    HomeService,
    UpcomingTransitsService,
    UpcomingTransitCacheService,
  ],
  exports: [HomeService],
})
export class HomeModule {}
