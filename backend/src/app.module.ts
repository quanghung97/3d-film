import { Module } from '@nestjs/common';
import { APP_FILTER } from '@nestjs/core';
import { ScheduleModule } from '@nestjs/schedule';
import { MikroOrmModule } from '@mikro-orm/nestjs';
import { AllExceptionsFilter } from './common/filters';
import { GlobalConfigModule } from './config/global-config.module';
import { JwtConfigModule } from './config/jwt-config.module';
import { SecurityModule } from './common/security/security.module';
import { FeatureFlagsModule } from './common/feature-flags/feature-flags.module';
// Outbox disabled (laravel/lumina priority-lane model): producers dispatch to SQS
// directly after commit. Kept on disk for reversibility — uncomment to re-enable.
// import { OutboxModule } from './common/outbox';
import { QuotaModule } from './common/quota/quota.module';
import { HealthModule } from './modules/health/health.module';
import { StorageModule } from './modules/storage/storage.module';
import { AuthModule } from './modules/auth/auth.module';
import { UsersModule } from './modules/users/users.module';
import { PaymentModule } from './modules/payment/payment.module';
import { NotificationsModule } from './modules/notifications/notifications.module';
import { I18nModule } from './i18n/i18n.module';
import { FirebaseModule } from './common/firebase/firebase.module';
import { AdminModule } from './modules/admin/admin.module';
import mikroOrmConfig from './config/mikro-orm.config';

// tenant.middleware.ts is intentionally un-wired — Life Light is B2C single-tenant (schema: public)
@Module({
  imports: [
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
        entities: [],
        entitiesTs: [],
        autoLoadEntities: true,
        discovery: { warnWhenNoEntities: false },
      }),
    }),
    ScheduleModule.forRoot(),
    // OutboxModule, // disabled — see top of file
    JwtConfigModule,
    FeatureFlagsModule.forRoot({ env: 'dev' }),
    QuotaModule,
    HealthModule,
    StorageModule,
    AuthModule,
    UsersModule,
    PaymentModule,
    NotificationsModule,
    FirebaseModule,
    AdminModule,
  ],
  controllers: [],
  providers: [{ provide: APP_FILTER, useClass: AllExceptionsFilter }],
})
export class AppModule {}
