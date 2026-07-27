import { Module } from '@nestjs/common';
import { ScheduleModule } from '@nestjs/schedule';
import { MikroOrmModule } from '@mikro-orm/nestjs';
import { GlobalConfigModule } from './config/global-config.module';
import { I18nModule } from './i18n/i18n.module';
import { FirebaseModule } from './common/firebase/firebase.module';
import { SecurityModule } from './common/security/security.module';
import { NotificationsModule } from './modules/notifications/notifications.module';
import mikroOrmConfig from './config/mikro-orm.config';

/**
 * WorkerModule — standalone ApplicationContext for SQS queue processing.
 *
 * Imports only the modules the worker needs:
 *   - GlobalConfigModule: env, config, SQS client, queue configs
 *   - ScheduleModule: enables @Cron scheduling (DLQ poller, etc.)
 *   - MikroORM: database access for job handlers
 *   - Feature modules that register @SqsJob handlers
 *
 * Does NOT import HTTP-only modules (controllers, guards, throttling, etc.)
 * unless a handler depends on them.
 */
@Module({
  imports: [
    GlobalConfigModule,
    ScheduleModule.forRoot(),
    I18nModule,
    I18nModule,
    SecurityModule,
    MikroOrmModule.forRootAsync({
      useFactory: () => ({
        ...mikroOrmConfig,
        entities: [],
        entitiesTs: [],
        autoLoadEntities: true,
        discovery: { warnWhenNoEntities: false },
      }),
    }),
    FirebaseModule,
    // Feature modules with @SqsJob handlers — imported here so the
    // handlers are instantiated and registered via the provider factories.
    NotificationsModule,
  ],
})
export class WorkerModule {}
