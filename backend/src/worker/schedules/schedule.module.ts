import { Module } from '@nestjs/common';
import { ScheduleModule as NestScheduleModule } from '@nestjs/schedule';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { userSchema } from '@/modules/users/entities/user.entity';
import { notificationSettingSchema } from '@/modules/users/entities/notification-setting.entity';
import { subscriptionSchema } from '@/modules/payment/entities/subscription.entity';
import { NotificationsModule } from '@/modules/notifications/notifications.module';

import { GlobalConfigModule } from '@/config/global-config.module';
import { ReminderTask } from './tasks/reminder.task';
import { SubscriptionExpiryTask } from './tasks/subscription-expiry.task';
import { WebhookCleanupTask } from './tasks/webhook-cleanup.task';
import { SqsDlqWorkerTask } from './tasks/sqs-dlq-worker.task';

/**
 * Consolidated schedule module for all @Cron tasks.
 *
 * Only imported by WorkerModule so every scheduled task runs exclusively
 * inside the worker process — the API process never fires cron ticks.
 *
 * Feature modules that own the business logic are imported here for DI:
 *   - NotificationsModule: ReminderTask → NotificationService
 *
 * Global modules (SqsModule via GlobalConfigModule) provide JobDispatcher,
 * SQS client, etc. automatically — no explicit import needed.
 *
 * MikroOrm.forFeature registers the entities needed by tasks that query
 * tables owned by modules only imported by AppModule (e.g. PaymentModule).
 */
@Module({
  imports: [
    NestScheduleModule.forRoot(),
    MikroOrmModule.forFeature([
      userSchema,
      notificationSettingSchema,
      subscriptionSchema,
    ]),
    NotificationsModule,
    GlobalConfigModule,
  ],
  providers: [
    ReminderTask,
    SubscriptionExpiryTask,
    WebhookCleanupTask,
    SqsDlqWorkerTask,
  ],
})
export class ScheduleModule {}
