import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { SecurityModule } from '@common/security/security.module';
import { PaymentModule } from '@/modules/payment/payment.module';
import { birthDataSchema } from '@/modules/identity/entities/birth-data.entity';
import { consentSchema } from '@/modules/onboarding/entities/consent.entity';
import { interestSchema } from '@/modules/onboarding/entities/interest.entity';
import { userOnboardingSchema } from '@/modules/onboarding/entities/user-onboarding.entity';
import { userSchema } from './entities/user.entity';
import { userOAuthIdentitySchema } from './entities/user-oauth-identity.entity';
import { UsersController } from './controllers/users.controller';
import { ConfigController } from './controllers/config.controller';
import { AccountDeletionModule } from '@/modules/account-deletion/account-deletion.module';
import { UserMeController } from './controllers/user-me.controller';
import { UsersService } from './services/users.service';

@Module({
  imports: [
    // autoLoadEntities is on, so forFeature registers these concrete schemas.
    MikroOrmModule.forFeature([
      userSchema,
      userOAuthIdentitySchema,
      birthDataSchema,
      interestSchema,
      consentSchema,
      userOnboardingSchema,
    ]),
    // SecurityModule is @Global (JwtAuthGuard strategy); imported for clarity.
    SecurityModule,
    PaymentModule,
    // DELETE /users/me routes to the permanent deletion lifecycle.
    AccountDeletionModule,
  ],
  controllers: [UsersController, UserMeController, ConfigController],
  providers: [UsersService],
  exports: [UsersService],
})
export class UsersModule {}
