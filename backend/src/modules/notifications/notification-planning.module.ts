import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';
import { I18nModule } from '@/i18n/i18n.module';
import { VedicModule } from '@/modules/vedic/vedic.module';
import { userSchema } from '@/modules/users/entities/user.entity';
import { birthDataSchema } from '@/modules/identity/entities/birth-data.entity';
import { UpcomingTransitsService } from '@/modules/home/services/upcoming-transits.service';
import { UpcomingTransitCacheService } from '@/modules/home/services/upcoming-transit-cache.service';
import { homeUpcomingTransitCacheSchema } from '@/modules/home/entities/home-upcoming-transit-cache.entity';
import { NotificationsModule } from './notifications.module';
import { notificationUpcomingCacheSchema } from './entities/notification-upcoming-cache.entity';
import { NotificationUpcomingCacheService } from './services/notification-upcoming-cache.service';
import { NotificationPlanningService } from './services/notification-planning.service';
import { EventNotificationPlannerService } from './services/event-notification-planner.service';
import { DailyCalendarPlannerService } from './services/daily-calendar-planner.service';

/** Core planning collaborators are instantiated by scheduler/worker processes. */
@Module({
  imports: [
    MikroOrmModule.forFeature([
      userSchema,
      birthDataSchema,
      notificationUpcomingCacheSchema,
      homeUpcomingTransitCacheSchema,
    ]),
    NotificationsModule,
    VedicModule,
    I18nModule,
  ],
  providers: [
    NotificationPlanningService,
    EventNotificationPlannerService,
    DailyCalendarPlannerService,
    NotificationUpcomingCacheService,
    UpcomingTransitsService,
    UpcomingTransitCacheService,
  ],
  exports: [
    NotificationPlanningService,
    VedicModule,
    NotificationUpcomingCacheService,
  ],
})
export class NotificationPlanningModule {}
