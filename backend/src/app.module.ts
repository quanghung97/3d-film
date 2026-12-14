import { Module } from '@nestjs/common';
import { APP_FILTER, APP_INTERCEPTOR } from '@nestjs/core';
import { MikroOrmModule } from '@mikro-orm/nestjs';
import { ConfigService } from '@nestjs/config';
import { LoggerModule } from 'nestjs-pino';
import { AllExceptionsFilter } from './common/filters';
import {
  LoggingInterceptor,
  RequestLogContextInterceptor,
  TransformInterceptor,
} from './common/interceptors';
import { loggerConfigFactory } from './config/logger.config';
import { GlobalConfigModule } from './config/global-config.module';
import { JwtConfigModule } from './config/jwt-config.module';
import { SecurityModule } from './common/security/security.module';
import {
  FeatureFlagsModule,
  mapNodeEnvToFeatureFlagsEnv,
} from './common/feature-flags/feature-flags.module';
import type { AppConfig } from './config/app.config';
// Outbox disabled (laravel/lumina priority-lane model): producers dispatch to SQS
// directly after commit. Kept on disk for reversibility — uncomment to re-enable.
// import { OutboxModule } from './common/outbox';
import { QuotaModule } from './common/quota/quota.module';
import { VedicModule } from './modules/vedic/vedic.module';
import { HealthModule } from './modules/health/health.module';
import { StorageModule } from './modules/storage/storage.module';
import { AuthModule } from './modules/auth/auth.module';
import { UsersModule } from './modules/users/users.module';
import { PaymentModule } from './modules/payment/payment.module';
import { OnboardingModule } from './modules/onboarding/onboarding.module';
import { RectificationModule } from './modules/rectification/rectification.module';
import { ConversationModule } from './modules/conversation/conversation.module';
import { LifeMapModule } from './modules/life-map/life-map.module';
import { SynastryModule } from './modules/synastry/synastry.module';
import { HomeModule } from './modules/home/home.module';
import { JournalModule } from './modules/journal/journal.module';
import { NotificationsModule } from './modules/notifications/notifications.module';
import { I18nModule } from './i18n/i18n.module';
import { FirebaseModule } from './common/firebase/firebase.module';
import { AdminModule } from './modules/admin/admin.module';
import { AdsModule } from './modules/ads/ads.module';
import mikroOrmConfig from './config/mikro-orm.config';

// tenant.middleware.ts is intentionally un-wired — Astara is B2C single-tenant (schema: public)
@Module({
  imports: [
    LoggerModule.forRootAsync({
      useFactory: loggerConfigFactory,
      inject: [ConfigService],
    }),
    GlobalConfigModule,
    I18nModule,
    SecurityModule,
    MikroOrmModule.forRootAsync({
      // Boot with an empty entity set. The only *.entity.ts on disk is the
      // abstract baseEntitySchema, and MikroORM v7 refuses to boot when the
      // only discovered entity is abstract — so we override the globs to match
      // nothing and disable the empty-set guard. Concrete entities register
      // later via MikroOrmModule.forFeature + autoLoadEntities.
      useFactory: () => ({
        ...mikroOrmConfig,
      }),
    }),
    // OutboxModule, // disabled — see top of file
    JwtConfigModule,
    FeatureFlagsModule.forRootAsync({
      useFactory: (config: AppConfig) => ({
        env: mapNodeEnvToFeatureFlagsEnv(config.nodeEnv),
      }),
      inject: ['APP_CONFIG'],
    }),
    QuotaModule,
    VedicModule,
    HealthModule,
    StorageModule,
    AuthModule,
    UsersModule,
    PaymentModule,
    OnboardingModule,
    RectificationModule,
    ConversationModule,
    LifeMapModule,
    SynastryModule,
    HomeModule,
    JournalModule,
    NotificationsModule,
    FirebaseModule,
    AdminModule,
    AdsModule,
  ],
  controllers: [],
  providers: [
    { provide: APP_FILTER, useClass: AllExceptionsFilter },
    // Attach the authenticated caller before handler and response logs run.
    { provide: APP_INTERCEPTOR, useClass: RequestLogContextInterceptor },
    // Registered before TransformInterceptor so it logs the final
    // client-facing envelope (see LoggingInterceptor's doc comment).
    { provide: APP_INTERCEPTOR, useClass: LoggingInterceptor },
    { provide: APP_INTERCEPTOR, useClass: TransformInterceptor },
  ],
})
export class AppModule {}
