import { Global, Module } from '@nestjs/common';
import { APP_GUARD } from '@nestjs/core';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { ThrottlerModule, ThrottlerStorage } from '@nestjs/throttler';
import { validate } from './config.validation';
import { appConfigFactory } from './app.config';
import { throttlerConfigFactory } from './throttler.config';
import { AppThrottlerGuard } from '../common/security/guards';
import { SqsModule } from '../common/sqs/sqs.module';
import { PgThrottlerStorage } from '../common/throttler/pg-throttler.storage';

@Global()
@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      envFilePath: ['.env', '.env.development', '.env.production'],
      validate,
      expandVariables: true,
    }),

    ThrottlerModule.forRootAsync({
      useFactory: throttlerConfigFactory,
      inject: [ConfigService],
    }),

    SqsModule.forRoot(), // queues resolved from SQS_QUEUES env at bootstrap
  ],
  providers: [
    {
      provide: 'APP_CONFIG',
      useFactory: appConfigFactory,
      inject: [ConfigService],
    },
    { provide: ThrottlerStorage, useClass: PgThrottlerStorage },
    { provide: APP_GUARD, useClass: AppThrottlerGuard },
  ],
  exports: ['APP_CONFIG'],
})
export class GlobalConfigModule {}
