import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';
import { I18nModule } from '@/i18n/i18n.module';
import { VedicModule } from '@/modules/vedic/vedic.module';
import { userSchema } from '@/modules/users/entities/user.entity';
import { birthDataSchema } from '@/modules/identity/entities/birth-data.entity';
import { UpcomingTransitsService } from '@/modules/home/services/upcoming-transits.service';
import { NotificationsModule } from './notifications.module';
import { notificationPeriodCacheSchema } from './entities/notification-period-cache.entity';
import { notificationUpcomingCacheSchema } from './entities/notification-upcoming-cache.entity';
import { NotificationPeriodCacheService } from './services/notification-period-cache.service';
import { NotificationUpcomingCacheService } from './services/notification-upcoming-cache.service';
import { NotificationPlanningService } from './services/notification-planning.service';
import { EventNotificationPlannerService } from './services/event-notification-planner.service';

/** Core planning collaborators are instantiated by scheduler/worker processes. */
@Module({
  imports: [
    MikroOrmModule.forFeature([
      userSchema,
      birthDataSchema,
      notificationPeriodCacheSchema,
      notificationUpcomingCacheSchema,
    ]),
    NotificationsModule,
    VedicModule,
    I18nModule,
  ],
  providers: [
    NotificationPlanningService,
    EventNotificationPlannerService,
    NotificationPeriodCacheService,
    NotificationUpcomingCacheService,
    UpcomingTransitsService,
  ],
  exports: [
    NotificationPlanningService,
    NotificationPeriodCacheService,
    NotificationUpcomingCacheService,
  ],
})
export class NotificationPlanningModule {}
