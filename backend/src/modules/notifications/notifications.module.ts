import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { SecurityModule } from '@common/security/security.module';
// Outbox disabled (laravel/lumina priority-lane model): the producer dispatches
// to SQS directly after commit. Kept on disk for reversibility — re-enable by
// uncommenting this import + the OutboxModule entry below.
// import { OutboxModule } from '@common/outbox';
import { deviceTokenSchema } from './entities/device-token.entity';
import { notificationSchema } from './entities/notification.entity';
import { DeviceTokenService } from './services/device-token.service';
import { NotificationService } from './services/notification.service';
import { SendNotificationJob } from './jobs/send-notification.job';
import { ReminderScheduler } from './schedulers/reminder.scheduler';
import { NotificationsController } from './controllers/notifications.controller';

@Module({
  imports: [
    MikroOrmModule.forFeature([deviceTokenSchema, notificationSchema]),
    SecurityModule,
    // OutboxModule,
  ],
  providers: [
    DeviceTokenService,
    NotificationService,
    SendNotificationJob,
    ReminderScheduler,
  ],
  controllers: [NotificationsController],
  exports: [DeviceTokenService, NotificationService],
})
export class NotificationsModule {}
