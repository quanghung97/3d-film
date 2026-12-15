import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { OutboxModule } from '@common/outbox';
import { I18nModule } from '@/i18n/i18n.module';
import { NotificationsModule } from '@/modules/notifications/notifications.module';
import { NotificationPlanningModule } from '@/modules/notifications/notification-planning.module';
import { userSchema } from '@/modules/users/entities/user.entity';
import { birthDataSchema } from '@/modules/identity/entities/birth-data.entity';
import { journalEntrySchema } from '@/modules/journal/entities/journal-entry.entity';
import { lifeEventSchema } from '@/modules/rectification/entities/life-event.entity';
import { conversationSchema } from '@/modules/conversation/entities/conversation.entity';
import { messageSchema } from '@/modules/conversation/entities/message.entity';
import { streamEventSchema } from '@/modules/conversation/entities/stream-event.entity';

import { SendNotificationJob } from './handlers/send-notification.job';
import { PlanUserNotificationsJob } from './handlers/plan-user-notifications.job';
import { PrepareChartFilmJob } from './handlers/prepare-chart-film.job';
import { ConversationGenerateReplyJob } from './handlers/conversation-generate-reply.job';
import { AccountPurgeJob } from './handlers/account-purge.job';
import { AccountDeletionModule } from '@/modules/account-deletion/account-deletion.module';
import { ConversationGenerationService } from '@/modules/conversation/services/conversation-generation.service';
import { SynastryReplyJob } from './handlers/synastry-reply.job';
import { SynastryReplyFailedJob } from './handlers/synastry-reply-failed.job';
import { IdentityModule } from '@/modules/identity/identity.module';
import { SynastryWalletModule } from '@/modules/synastry/synastry-wallet.module';
import { PaymentEntitlementModule } from '@/modules/payment/payment-entitlement.module';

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
    // ConversationGenerationService reads these UUID-only records from the standalone
    // worker context; registering schemas here keeps worker boot independent of
    // the HTTP ConversationModule.
    MikroOrmModule.forFeature([
      conversationSchema,
      messageSchema,
      streamEventSchema,
      userSchema,
      birthDataSchema,
      journalEntrySchema,
      lifeEventSchema,
    ]),
    // Kept for existing notification/synastry handlers; Conversation generation state
    // and quota refunds are committed directly by ConversationGenerationService.
    OutboxModule,
    // DeviceTokenService — for FCM push delivery
    NotificationsModule,
    NotificationPlanningModule,
    PaymentEntitlementModule,
    // I18nService — for localizing notification titles/bodies
    I18nModule,
    // SynastryWalletService — refund a pool turn on reply failure
    SynastryWalletModule,
    IdentityModule,
    // PurgeExecutorService + ResidueCheckerService for the account purge.
    AccountDeletionModule,
  ],
  providers: [
    SendNotificationJob,
    PlanUserNotificationsJob,
    PrepareChartFilmJob,
    ConversationGenerationService,
    ConversationGenerateReplyJob,
    SynastryReplyJob,
    SynastryReplyFailedJob,
    AccountPurgeJob,
  ],
})
export class JobModule {}
