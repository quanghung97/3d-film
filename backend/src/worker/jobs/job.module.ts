import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { OutboxModule } from '@common/outbox';
import { I18nModule } from '@/i18n/i18n.module';
import { NotificationsModule } from '@/modules/notifications/notifications.module';
import { userSchema } from '@/modules/users/entities/user.entity';
import { birthDataSchema } from '@/modules/identity/entities/birth-data.entity';
import { journalEntrySchema } from '@/modules/journal/entities/journal-entry.entity';
import { lifeEventSchema } from '@/modules/rectification/entities/life-event.entity';
import { askConversationSchema } from '@/modules/ask/entities/ask-conversation.entity';
import { askMessageSchema } from '@/modules/ask/entities/ask-message.entity';
import { askStreamEventSchema } from '@/modules/ask/entities/ask-stream-event.entity';

import { SendNotificationJob } from './handlers/send-notification.job';
import { AskGenerateReplyJob } from './handlers/ask-generate-reply.job';
import { AskGenerationService } from '@/modules/ask/services/ask-generation.service';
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
    // AskGenerationService reads these UUID-only records from the standalone
    // worker context; registering schemas here keeps worker boot independent of
    // the HTTP AskModule.
    MikroOrmModule.forFeature([
      askConversationSchema,
      askMessageSchema,
      askStreamEventSchema,
      userSchema,
      birthDataSchema,
      journalEntrySchema,
      lifeEventSchema,
    ]),
    // Kept for existing notification/synastry handlers; Ask generation state
    // and quota refunds are committed directly by AskGenerationService.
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
    AskGenerationService,
    AskGenerateReplyJob,
    SynastryReplyJob,
    SynastryReplyFailedJob,
  ],
})
export class JobModule {}
