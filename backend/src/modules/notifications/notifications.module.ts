import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { SecurityModule } from '@common/security/security.module';
import { I18nModule } from '@/i18n/i18n.module';
// Outbox disabled (laravel/lumina priority-lane model): the producer dispatches
// to SQS directly after commit. Kept on disk for reversibility — re-enable by
// uncommenting this import + the OutboxModule entry below.
// import { OutboxModule } from '@common/outbox';
import { userSchema } from '@/modules/users/entities/user.entity';
import { birthDataSchema } from '@/modules/identity/entities/birth-data.entity';
import { synastryTurnSchema } from '@/modules/synastry/entities/synastry-turn.entity';
import { deviceTokenSchema } from './entities/device-token.entity';
import { notificationSchema } from './entities/notification.entity';
import { reminderSendSchema } from './entities/reminder-send.entity';
import { DeviceTokenService } from './services/device-token.service';
import { NotificationService } from './services/notification.service';
import { NotificationPreferenceService } from './services/notification-preference.service';
import { NotificationsController } from './controllers/notifications.controller';

@Module({
  imports: [
    // Intent upserts lock the account row to serialize deduplication across
    // completion producers and the standalone schedule process.
    MikroOrmModule.forFeature([
      deviceTokenSchema,
      notificationSchema,
      userSchema,
      birthDataSchema,
      reminderSendSchema,
      synastryTurnSchema,
    ]),
    SecurityModule,
    // NotificationService.listFeed localizes the stored i18n keys at read time.
    // Imported here rather than relied on transitively: NotificationsModule is
    // also instantiated by AppScheduleModule, which imports no I18nModule of
    // its own, so the service would fail to resolve I18nService there.
    I18nModule,
    // OutboxModule,
  ],
  providers: [
    DeviceTokenService,
    NotificationService,
    NotificationPreferenceService,
  ],
  controllers: [NotificationsController],
  exports: [
    DeviceTokenService,
    NotificationService,
    NotificationPreferenceService,
  ],
})
export class NotificationsModule {}
