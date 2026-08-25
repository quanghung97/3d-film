import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { SecurityModule } from '@common/security/security.module';
import { userSchema } from './entities/user.entity';
import { userOAuthIdentitySchema } from './entities/user-oauth-identity.entity';
import { UsersController } from './controllers/users.controller';
import { ConfigController } from './controllers/config.controller';
import { UsersService } from './services/users.service';

@Module({
  imports: [
    // autoLoadEntities is on, so forFeature registers these concrete schemas.
    MikroOrmModule.forFeature([userSchema, userOAuthIdentitySchema]),
    // SecurityModule is @Global (JwtAuthGuard strategy); imported for clarity.
    SecurityModule,
  ],
  controllers: [UsersController, ConfigController],
  providers: [UsersService],
  exports: [UsersService],
})
export class UsersModule {}
