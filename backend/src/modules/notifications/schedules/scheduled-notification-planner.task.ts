import { Injectable } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import { NotificationPlanningService } from '../services/notification-planning.service';
import { NotificationPeriodCacheService } from '../services/notification-period-cache.service';
import { NotificationUpcomingCacheService } from '../services/notification-upcoming-cache.service';

@Injectable()
export class ScheduledNotificationPlannerTask {
  private running = false;

  constructor(
    private readonly planning: NotificationPlanningService,
    private readonly cache: NotificationPeriodCacheService,
    @InjectPinoLogger(ScheduledNotificationPlannerTask.name)
    private readonly logger: PinoLogger,
    private readonly upcomingCache: NotificationUpcomingCacheService,
  ) {}

  @Cron('*/15 * * * * *')
  async tick(now = new Date()): Promise<void> {
    if (this.running) return;
    this.running = true;
    try {
      await this.planning.dispatchDue(now);
    } catch (error) {
      this.logger.warn(
        { err: error },
        'notification planning dispatch deferred',
      );
    } finally {
      this.running = false;
    }
  }

  @Cron('0 3 * * *')
  async cleanupSourceCaches(): Promise<void> {
    await this.cache.cleanup();
    await this.upcomingCache.cleanup();
  }
}
