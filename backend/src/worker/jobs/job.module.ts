import { Module } from '@nestjs/common';

import { OutboxModule } from '@common/outbox';
import { I18nModule } from '@/i18n/i18n.module';
import { NotificationsModule } from '@/modules/notifications/notifications.module';

import { SendNotificationJob } from './handlers/send-notification.job';
import { AskReplyJob } from './handlers/ask-reply.job';
import { AskReplyFailedJob } from './handlers/ask-reply-failed.job';
import { SynastryReplyJob } from './handlers/synastry-reply.job';
import { SynastryReplyFailedJob } from './handlers/synastry-reply-failed.job';
import { SynastryWalletModule } from '@/modules/synastry/synastry-wallet.module';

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
    // OutboxService — AskReplyJob writes a failure outbox row (enqueue)
    OutboxModule,
    // DeviceTokenService — for FCM push delivery
    NotificationsModule,
    // I18nService — for localizing notification titles/bodies
    I18nModule,
    // SynastryWalletService — refund a pool turn on reply failure
    SynastryWalletModule,
  ],
  providers: [
    SendNotificationJob,
    AskReplyJob,
    AskReplyFailedJob,
    SynastryReplyJob,
    SynastryReplyFailedJob,
  ],
})
export class JobModule {}
