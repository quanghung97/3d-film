import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { SecurityModule } from '@common/security/security.module';
// Outbox disabled (laravel/lumina priority-lane model): the producer dispatches
// to SQS directly after commit. Kept on disk for reversibility — re-enable by
// uncommenting this import + the OutboxModule entry below.
// import { OutboxModule } from '@common/outbox';
import { userSchema } from '@/modules/users/entities/user.entity';
import { deviceTokenSchema } from './entities/device-token.entity';
import { notificationSchema } from './entities/notification.entity';
import { reminderSendSchema } from './entities/reminder-send.entity';
import { DeviceTokenService } from './services/device-token.service';
import { NotificationService } from './services/notification.service';
import { NotificationsController } from './controllers/notifications.controller';

@Module({
  imports: [
    // NotificationService.sendToUser reads User.language directly; that schema
    // otherwise only gets registered via AuthModule/UsersModule, which
    // WorkerModule doesn't import.
    MikroOrmModule.forFeature([
      deviceTokenSchema,
      notificationSchema,
      userSchema,
      reminderSendSchema,
    ]),
    SecurityModule,
    // OutboxModule,
  ],
  providers: [DeviceTokenService, NotificationService],
  controllers: [NotificationsController],
  exports: [DeviceTokenService, NotificationService],
})
export class NotificationsModule {}
