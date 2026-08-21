import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';
import { ConfigService } from '@nestjs/config';
import { LoggerModule } from 'nestjs-pino';
import { loggerConfigFactory } from './config/logger.config';
import { GlobalConfigModule } from './config/global-config.module';
import { I18nModule } from './i18n/i18n.module';
import { FirebaseModule } from './common/firebase/firebase.module';
import { SecurityModule } from './common/security/security.module';
import { VedicModule } from './modules/vedic/vedic.module';
import { QuotaModule } from './common/quota/quota.module';
import { JobModule } from './worker/jobs/job.module';
import mikroOrmConfig from './config/mikro-orm.config';

/**
 * WorkerModule — standalone ApplicationContext for SQS queue processing.
 *
 * Imports only the modules the worker needs:
 *   - GlobalConfigModule: env, config, SQS client, queue configs
 *   - MikroORM: database access for job handlers
 *   - Feature modules that register @SqsJob handlers
 *
 * Note: @Cron tasks (DLQ poller, reminders, expiry, cleanup) no longer run
 * here — they live in AppScheduleModule and run in their own process via
 * `schedule.ts` (npm run start:schedule).
 *
 * Does NOT import HTTP-only modules (controllers, guards, throttling, etc.)
 * unless a handler depends on them.
 */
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
      useFactory: () => ({
        ...mikroOrmConfig,
      }),
    }),
    FirebaseModule,
    VedicModule,
    QuotaModule,
    // JobModule — consolidated @SqsJob handlers (FCM push, etc.)
    JobModule,
  ],
})
export class WorkerModule {}
