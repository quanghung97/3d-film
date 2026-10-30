import { Injectable } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import { CalendarMonthCacheService } from '@/modules/vedic/services/calendar-month-cache.service';

@Injectable()
export class CalendarCacheRefreshTask {
  private running = false;

  constructor(
    private readonly calendar: CalendarMonthCacheService,
    @InjectPinoLogger(CalendarCacheRefreshTask.name)
    private readonly logger: PinoLogger,
  ) {}

  @Cron('*/10 * * * * *')
  async tick(): Promise<void> {
    if (this.running) return;
    this.running = true;
    try {
      await this.calendar.refreshPending(3);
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
