import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { IdentityModule } from '@/modules/identity/identity.module';
import { NotificationsModule } from '@/modules/notifications/notifications.module';
import { PaymentModule } from '@/modules/payment/payment.module';
import { VedicModule } from '@/modules/vedic/vedic.module';
import { I18nModule } from '@/i18n/i18n.module';
import { userSchema } from '@/modules/users/entities/user.entity';
import { userOnboardingSchema } from '@/modules/onboarding/entities/user-onboarding.entity';

import { interpretationSchema } from './entities/interpretation.entity';
import { ahaMomentSchema } from './entities/aha-moment.entity';
import { LifeMapService } from './services/life-map.service';
import { InterpretationController } from './controllers/interpretation.controller';

/**
 * F05 life-map module (API process only). Owns `interpretations` +
 * `aha_moments`. Reads User / UserOnboarding directly via EntityManager, so
 * their schemas are re-registered here (same pattern as onboarding/rectification
 * modules). `IdentityModule` (getOrHeal), `NotificationsModule`
 * (sendToUser), `PaymentModule` (ENTITLEMENT_READER), and `VedicModule`
 * (deepDive) are imported. Exports `LifeMapService` for Task 4 (home).
 */
@Module({
  imports: [
    MikroOrmModule.forFeature([
      interpretationSchema,
      ahaMomentSchema,
      userSchema,
      userOnboardingSchema,
    ]),
    IdentityModule,
    NotificationsModule,
    PaymentModule,
    VedicModule,
    I18nModule,
  ],
  controllers: [InterpretationController],
  providers: [LifeMapService],
  exports: [LifeMapService],
})
export class LifeMapModule {}
