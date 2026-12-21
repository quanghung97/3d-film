import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { SecurityModule } from '@common/security/security.module';
import { userSchema } from '@/modules/users/entities/user.entity';
import { birthDataSchema } from '@/modules/identity/entities/birth-data.entity';
import { IdentityModule } from '@/modules/identity/identity.module';
import { PaymentModule } from '@/modules/payment/payment.module';
import { LifeMapModule } from '@/modules/life-map/life-map.module';
import { UsersModule } from '@/modules/users/users.module';
import { AuthModule } from '@/modules/auth/auth.module';

import { userOnboardingSchema } from './entities/user-onboarding.entity';
import { interestSchema } from './entities/interest.entity';
import { consentSchema } from './entities/consent.entity';
import { OnboardingController } from './controllers/onboarding.controller';
import { OnboardingService } from './services/onboarding.service';
import { BirthPlaceSearchService } from './services/birth-place-search.service';
import { LegacyBirthTimeService } from './services/legacy-birth-time.service';

/**
 * F02 onboarding module. `identity` is a leaf module with no outgoing
 * dependency on `onboarding` (see IdentityModule's own doc comment) — this
 * import is one-way, zero cycle risk (backend-avoid-circular-dependencies).
 * `PaymentModule` exports `ENTITLEMENT_READER` and does not import
 * `onboarding`/`users`, so this import is safe too.
 */
@Module({
  imports: [
    // autoLoadEntities is on, so forFeature registers these concrete schemas.
    // userSchema/birthDataSchema are owned by users/identity respectively but
    // OnboardingService reads/writes them directly via EntityManager — same
    // re-registration pattern as AuthModule (see auth.module.ts).
    MikroOrmModule.forFeature([
      userOnboardingSchema,
      interestSchema,
      consentSchema,
      userSchema,
      birthDataSchema,
    ]),
    IdentityModule,
    PaymentModule,
    LifeMapModule,
    UsersModule,
    AuthModule,
    SecurityModule,
  ],
  controllers: [OnboardingController],
  providers: [
    OnboardingService,
    BirthPlaceSearchService,
    LegacyBirthTimeService,
  ],
  exports: [OnboardingService],
})
export class OnboardingModule {}
