import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { SecurityModule } from '@common/security/security.module';
import { PaymentModule } from '@/modules/payment/payment.module';
import { UsersModule } from '@/modules/users/users.module';
import { userSchema } from '@/modules/users/entities/user.entity';
import { notificationSettingSchema } from '@/modules/users/entities/notification-setting.entity';
import { userOAuthIdentitySchema } from '@/modules/users/entities/user-oauth-identity.entity';
import { AuthController } from './controllers/auth.controller';
import { AuthService } from './services/auth.service';
import { SocialVerifierService } from './services/social-verifier.service';

@Module({
  imports: [
    // autoLoadEntities is on, so forFeature registers these concrete schemas.
    MikroOrmModule.forFeature([
      userSchema,
      notificationSettingSchema,
      // Registered here (not in UsersModule) because AuthService owns the
      // link/unlink social-provider feature that reads/writes these rows.
      userOAuthIdentitySchema,
    ]),
    SecurityModule,
    // REQ-AUTH-02: exports ENTITLEMENT_READER, resolved by AuthService to
    // build the entitlement snapshot returned alongside the auth envelope.
    PaymentModule,
    UsersModule,
  ],
  controllers: [AuthController],
  providers: [AuthService, SocialVerifierService],
  exports: [AuthService],
})
export class AuthModule {}
