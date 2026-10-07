import { Module, Global } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { PassportModule } from '@nestjs/passport';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { HashService } from './services/hash.service';
import { TokenService } from './services/token.service';
import { JwtStrategy } from './strategies/jwt.strategy';
import { TierGuard } from './guards/tier.guard';
import { JwtAuthGuard, AdminGuard } from './guards/jwt-auth.guard';

@Global()
@Module({
  imports: [
    PassportModule.register({ defaultStrategy: 'jwt' }),
    JwtModule.registerAsync({
      imports: [ConfigModule],
      useFactory: (configService: ConfigService) => ({
        // SEC-2: rely ONLY on the validated JWT_SECRET env var. No fallback
        // secret — a missing/weak secret must fail at boot, never silently default.
        secret: configService.get<string>('JWT_SECRET'),
        signOptions: {
          // Match the advertised expires_in (AuthService config.jwt.expiresIn):
          // both driven by JWT_ACCESS_EXPIRATION (default 3600).
          expiresIn: configService.get<number>('JWT_ACCESS_EXPIRATION', 3600),
        },
      }),
      inject: [ConfigService],
    }),
  ],
  providers: [
    HashService,
    TokenService,
    JwtStrategy,
    TierGuard,
    JwtAuthGuard,
    AdminGuard,
  ],
  exports: [
    HashService,
    TokenService,
    JwtModule,
    PassportModule,
    TierGuard,
    JwtAuthGuard,
    AdminGuard,
  ],
})
export class SecurityModule {}
