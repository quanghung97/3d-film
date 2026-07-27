import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { SecurityModule } from '@common/security/security.module';
import { GlobalConfigModule } from '@/config/global-config.module';
import { userSchema } from '@/modules/users/entities/user.entity';
import { notificationSettingSchema } from '@/modules/users/entities/notification-setting.entity';
import { AuthController } from './controllers/auth.controller';
import { AuthService } from './services/auth.service';
import { SocialVerifierService } from './services/social-verifier.service';

@Module({
  imports: [
    // autoLoadEntities is on, so forFeature registers these concrete schemas.
    MikroOrmModule.forFeature([userSchema, notificationSettingSchema]),
    SecurityModule,
    // GlobalConfigModule exports APP_CONFIG (not @Global) for AuthService + SocialVerifierService.
    GlobalConfigModule,
  ],
  controllers: [AuthController],
  providers: [AuthService, SocialVerifierService],
})
export class AuthModule {}
