import { Module } from '@nestjs/common';

import { I18nModule } from '@/i18n/i18n.module';
import { NotificationsModule } from '@/modules/notifications/notifications.module';

import { SendNotificationJob } from './handlers/send-notification.job';
import { AskReplyJob } from './ask-reply.job';

/**
 * Consolidated module for all SQS worker job handlers (@SqsJob).
 *
 * Only imported by {@link WorkerModule} so every job handler runs exclusively
 * inside the worker process — the API process never instantiates them.
 *
 * Feature modules that own the business logic (DeviceTokenService, etc.) are
 * imported here for DI. Global modules (FirebaseModule via WorkerModule)
 * provide FirebaseService automatically — no explicit import needed.
 */
@Module({
  imports: [
    // DeviceTokenService — for FCM push delivery
    NotificationsModule,
    // I18nService — for localizing notification titles/bodies
    I18nModule,
  ],
  providers: [SendNotificationJob, AskReplyJob],
})
export class JobModule {}
