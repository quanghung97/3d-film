import { Inject, Injectable } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import { CalendarMonthCacheService } from '@/modules/vedic/services/calendar-month-cache.service';
import type { AppConfig } from '@/config/app.config';

@Injectable()
export class CalendarCacheRefreshTask {
  private running = false;
  private nextRefreshAt = 0;

  constructor(
    private readonly calendar: CalendarMonthCacheService,
    @InjectPinoLogger(CalendarCacheRefreshTask.name)
    private readonly logger: PinoLogger,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
  ) {}

  @Cron('*/5 * * * * *')
  async tick(now = new Date()): Promise<void> {
    if (this.running || now.getTime() < this.nextRefreshAt) return;
    this.nextRefreshAt =
      now.getTime() +
      this.config.notifications.calendarRefreshIntervalSeconds * 1000;
    this.running = true;
    try {
      await this.calendar.refreshPending(1);
    } catch (error) {
      this.logger.warn({ err: error }, 'calendar cache refresh deferred');
    } finally {
      this.running = false;
    }
  }

  @Cron('0 * * * *')
  async cleanup(): Promise<void> {
    await this.calendar.cleanup();
  }
}
