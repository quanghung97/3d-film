import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { SecurityModule } from '@common/security/security.module';
import { PaymentModule } from '@/modules/payment/payment.module';
import { UsersModule } from '@/modules/users/users.module';
import { userSchema } from '@/modules/users/entities/user.entity';
import { notificationSettingSchema } from '@/modules/users/entities/notification-setting.entity';
import { userOAuthIdentitySchema } from '@/modules/users/entities/user-oauth-identity.entity';
import { authSessionSchema, legacyRefreshConsumptionSchema } from './entities';
import { AuthController } from './controllers/auth.controller';
import { AuthService } from './services/auth.service';
import { SocialVerifierService } from './services/social-verifier.service';
import { ProviderCredentialService } from './services/provider-credential.service';
import { SessionModule } from './session.module';
import { AccountDeletionModule } from '@/modules/account-deletion/account-deletion.module';

@Module({
  imports: [
    // autoLoadEntities is on, so forFeature registers these concrete schemas.
    MikroOrmModule.forFeature([
      userSchema,
      notificationSettingSchema,
      // Registered here (not in UsersModule) because AuthService owns the
      // link/unlink social-provider feature that reads/writes these rows.
      userOAuthIdentitySchema,
      // Server-side sessions + one-time legacy bridge ledger (Task 2).
      authSessionSchema,
      legacyRefreshConsumptionSchema,
    ]),
    SecurityModule,
    // SessionService lives in this leaf so account deletion can revoke
    // sessions without importing the whole of auth (which would cycle).
    SessionModule,
    // REQ-AUTH-02: exports ENTITLEMENT_READER, resolved by AuthService to
    // build the entitlement snapshot returned alongside the auth envelope.
    PaymentModule,
    UsersModule,
    AccountDeletionModule,
  ],
  controllers: [AuthController],
  // SessionService is provided by SessionModule (the leaf that also serves
  // account deletion), not re-provided here — two instances would mean two
  // different views of the same session rows.
  providers: [AuthService, SocialVerifierService, ProviderCredentialService],
  exports: [AuthService, SessionModule],
})
export class AuthModule {}
