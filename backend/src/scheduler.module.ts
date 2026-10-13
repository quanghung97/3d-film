import { Module } from '@nestjs/common';
import { ScheduleModule } from '@nestjs/schedule';
import { MikroOrmModule } from '@mikro-orm/nestjs';
import { LoggerModule } from 'nestjs-pino';
import { ConfigService } from '@nestjs/config';

import { loggerConfigFactory } from './config/logger.config';
import { GlobalConfigModule } from './config/global-config.module';
import { I18nModule } from './i18n/i18n.module';
import mikroOrmConfig from './config/mikro-orm.config';
import { NotificationsModule } from './modules/notifications/notifications.module';
import { userSchema } from '@/modules/users/entities/user.entity';
import { notificationSettingSchema } from '@/modules/users/entities/notification-setting.entity';
import { subscriptionSchema } from '@/modules/payment/entities/subscription.entity';
import { reminderSendSchema } from '@/modules/notifications/entities/reminder-send.entity';

import { ReminderTask } from './modules/notifications/schedules/reminder.task';
import { EngagementPushTask } from './modules/notifications/schedules/engagement-push.task';
import { NotificationDispatchTask } from './modules/notifications/schedules/notification-dispatch.task';
import { ScheduledNotificationPlannerTask } from './modules/notifications/schedules/scheduled-notification-planner.task';
import { EventNotificationPlannerService } from './modules/notifications/services/event-notification-planner.service';
import { UpcomingTransitsService } from './modules/home/services/upcoming-transits.service';
import { TransitNewsService } from './modules/home/services/transit-news.service';
import { StoreReconciliationTask } from './modules/payment/schedules/store-reconciliation.task';
import { WebhookCleanupTask } from './modules/payment/schedules/webhook-cleanup.task';
import { outboxMessageSchema } from './common/outbox/entities/outbox-message.entity';
import { OutboxRelayTask } from './common/outbox/schedules/outbox-relay.task';
import { OutboxCleanupTask } from './common/outbox/schedules/outbox-cleanup.task';
import { ProviderRevocationTask } from '@/modules/account-deletion/schedules/provider-revocation.task';
import { ProviderCredentialService } from '@/modules/auth/services/provider-credential.service';
import { QuotaCleanupTask } from './common/quota/schedules/quota-cleanup.task';
import { QuotaSubjectRetentionTask } from './common/quota/schedules/quota-subject-retention.task';
import { planSchema } from './modules/payment/entities/plan.entity';
import { SynastryWalletModule } from './modules/synastry/synastry-wallet.module';
import { SynastrySubscriptionSyncTask } from './modules/synastry/schedules/synastry-subscription-sync.task';
import { AccountAnonymizeTask } from './modules/users/schedules/account-anonymize.task';
import { PaymentModule } from './modules/payment/payment.module';
import { VedicModule } from './modules/vedic/vedic.module';
import { QuotaModule } from './common/quota/quota.module';
import { conversationSchema } from './modules/conversation/entities/conversation.entity';
import { messageSchema } from './modules/conversation/entities/message.entity';
import { streamEventSchema } from './modules/conversation/entities/stream-event.entity';
import { birthDataSchema } from './modules/identity/entities/birth-data.entity';
import { journalEntrySchema } from './modules/journal/entities/journal-entry.entity';
import { lifeEventSchema } from './modules/rectification/entities/life-event.entity';
import { ConversationGenerationService } from './modules/conversation/services/conversation-generation.service';
import { ConversationGenerationDispatchTask } from './modules/conversation/schedules/conversation-generation-dispatch.task';
import { ConversationGenerationReconcileTask } from './modules/conversation/schedules/conversation-generation-reconcile.task';
import { StreamEventCleanupTask } from './modules/conversation/schedules/stream-event-cleanup.task';

/**
 * AppScheduleModule — standalone ApplicationContext for consolidated @Cron tasks.
 *
 * Booted by `schedule.ts`. Centralises the periodic sweeps that previously lived
 * as uninstantiated classes under each feature module's `schedules/` folder:
 *   - ReminderTask             — per-minute notification reminder sweep
 *   - EngagementPushTask       — weekly engagement pushes (Pro upsell, tip, career digest)
 *   - StoreReconciliationTask  — 6h Store-refetch lifecycle reconciliation
 *   - WebhookCleanupTask       — daily webhook/throttle/quota cleanup
 *   - OutboxRelayTask          — publishes PENDING transactional-outbox rows to SQS
 *   - OutboxCleanupTask        — daily deletion of terminal outbox_messages/worker_failed_jobs rows
 * Terminal SQS failures stay in the DLQ; no scheduled automatic redelivery runs here.
 *   - AccountAnonymizeTask     — daily anonymization of soft-deleted accounts past window
 *   - QuotaCleanupTask         — daily deletion of expired quota_counters rows
 *   - QuotaSubjectRetentionTask — daily deletion of expired quota_subjects/quota_subject_merges rows
 *
 * Imports only the infra each task injects:
 *   - LoggerModule        — PinoLogger (all tasks use @InjectPinoLogger)
 *   - GlobalConfigModule  — APP_CONFIG, ConfigService, and the @Global SqsModule
 *                           (JobDispatcher, SqsFailedJobService, SqsQueueUrlResolver, SQS_CLIENT)
 *   - MikroOrmModule      — EntityManager; entity schemas needed by tasks are
 *                           registered via forFeature (autoLoadEntities is on)
 *   - NotificationsModule — exports NotificationService (ReminderTask dep)
 *   - ScheduleModule      — @Cron discovery/registration
 */
@Module({
  imports: [
    LoggerModule.forRootAsync({
      useFactory: loggerConfigFactory,
      inject: [ConfigService],
    }),
    GlobalConfigModule,
    MikroOrmModule.forRootAsync({
      useFactory: () => ({
        ...mikroOrmConfig,
      }),
    }),
    // Register the entity schemas tasks query directly — tables owned by
    // modules that are otherwise only imported by AppModule (e.g. PaymentModule).
    // autoLoadEntities is on, but forFeature makes the intent explicit here.
    MikroOrmModule.forFeature([
      userSchema,
      notificationSettingSchema,
      subscriptionSchema,
      planSchema,
      outboxMessageSchema,
      reminderSendSchema,
      conversationSchema,
      messageSchema,
      streamEventSchema,
      birthDataSchema,
      journalEntrySchema,
      lifeEventSchema,
    ]),
    NotificationsModule,
    I18nModule,
    PaymentModule,
    // Conversation generation is a worker-owned service, but the scheduler needs its
    // short reconciliation/refund methods. Import only its concrete partner
    // and quota dependencies; ConversationModule remains API wiring owned by the
    // feature integrator.
    VedicModule,
    QuotaModule,
    SynastryWalletModule,
    ScheduleModule.forRoot(),
  ],
  providers: [
    ReminderTask,
    EngagementPushTask,
    NotificationDispatchTask,
    ScheduledNotificationPlannerTask,
    EventNotificationPlannerService,
    UpcomingTransitsService,
    // EngagementPushTask's collaborator for the career/finance audience check.
    // HomeModule does not export it and the scheduler has no use for the rest
    // of HomeModule, so provide it directly (same shape as
    // ProviderCredentialService below). Its own deps — EntityManager and
    // VedicRestClient — are already available via MikroOrmModule + VedicModule.
    TransitNewsService,
    StoreReconciliationTask,
    WebhookCleanupTask,
    OutboxRelayTask,
    OutboxCleanupTask,
    SynastrySubscriptionSyncTask,
    AccountAnonymizeTask,
    QuotaCleanupTask,
    // Calls Apple to revoke grants collected during account deletion.
    ProviderRevocationTask,
    // ProviderRevocationTask's collaborator: the scheduler process does not
    // import AuthModule, so the service is provided directly here.
    ProviderCredentialService,
    QuotaSubjectRetentionTask,
    ConversationGenerationService,
    ConversationGenerationDispatchTask,
    ConversationGenerationReconcileTask,
    StreamEventCleanupTask,
  ],
})
export class AppScheduleModule {}
