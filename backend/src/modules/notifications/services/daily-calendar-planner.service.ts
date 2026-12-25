import { Injectable } from '@nestjs/common';
import { CalendarMonthCacheService } from '@/modules/vedic/services/calendar-month-cache.service';
import { User } from '@/modules/users/entities/user.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { NotificationService } from './notification.service';
import type {
  NotificationPlanningCommand,
  NotificationPlanningResult,
} from '../interfaces';
import type { NotificationIntentInput } from '../interfaces';
import type { CalendarCacheContext } from '@/modules/vedic/interfaces';
import { NotificationType } from '@common/enums';
import { dailyCalendarSummary } from '../helpers/daily-calendar.helper';
import { localDateString } from '../helpers/local-time.helper';
import { localCalendarInstant } from '../helpers/scheduled-time.helper';

@Injectable()
export class DailyCalendarPlannerService {
  constructor(
    private readonly calendar: CalendarMonthCacheService,
    private readonly notifications: NotificationService,
  ) {}

  async planUser(
    user: User,
    birth: BirthData | null,
    now = new Date(),
    lease?: NotificationPlanningCommand,
    signal?: AbortSignal,
  ): Promise<NotificationPlanningResult> {
    signal?.throwIfAborted();
    const context = {
      chartId: birth?.chartId ?? null,
      timezone: user.timezone ?? 'UTC',
      mode: user.conversationMode ?? 'western',
      language: user.language ?? 'en',
      planningVersion: user.notificationPlanVersion ?? 0,
    };
    if (!birth?.chartId || !birth.customerId) {
      return this.notifications.reconcileScheduled(
        user.id,
        [NotificationType.DAILY_CALENDAR],
        [],
        context,
        lease,
      );
    }
    const source: CalendarCacheContext = {
      userId: user.id,
      customerId: birth.customerId,
      chartId: birth.chartId,
      timezone: context.timezone,
      mode: context.mode,
      language: context.language,
      sourceRevision: birth.chartResultExpiresAt?.toISOString() ?? null,
    };
    const today = localDateString(now, context.timezone);
    const month = today.slice(0, 7);
    const months = [month];
    const nextMonth = new Date(`${month}-01T00:00:00Z`);
    nextMonth.setUTCMonth(nextMonth.getUTCMonth() + 1);
    const daysRemaining =
      (nextMonth.getTime() - Date.parse(`${today}T00:00:00Z`)) / 86_400_000;
    if (daysRemaining <= 7) months.push(nextMonth.toISOString().slice(0, 7));

    const intents: NotificationIntentInput[] = [];
    let complete = true;
    let currentAvailable = false;
    for (const requestedMonth of months) {
      signal?.throwIfAborted();
      // Enqueue only: SQS planning never performs the expensive Core month call.
      const result = await this.calendar.queueMonth(
        source,
        requestedMonth,
        now,
      );
      signal?.throwIfAborted();
      if (!result) {
        complete = false;
        continue;
      }
      if (requestedMonth === month) currentAvailable = true;
      const seen = new Set<string>();
      for (const day of result.days) {
        if (
          !/^\d{4}-\d{2}-\d{2}$/.test(day.date) ||
          !day.date.startsWith(`${requestedMonth}-`) ||
          seen.has(day.date)
        )
          continue;
        const date = new Date(`${day.date}T00:00:00Z`);
        if (
          !Number.isFinite(date.getTime()) ||
          date.toISOString().slice(0, 10) !== day.date
        )
          continue;
        seen.add(day.date);
        const dueAt = localCalendarInstant(day.date, context.timezone, 9);
        const expiresAt = new Date(dueAt.getTime() + 15 * 60_000);
        if (expiresAt <= now) continue;
        const summary = dailyCalendarSummary(day);
        if (!summary) continue;
        const kind = summary.supportiveWindows
          ? summary.cautionWindows
            ? 'both'
            : 'supportive'
          : 'caution';
        intents.push({
          dedupKey: `daily-calendar:${day.date}`,
          dueAt,
          expiresAt,
          payload: {
            userId: user.id,
            type: NotificationType.DAILY_CALENDAR,
            titleKey: 'notifications.daily-calendar.title',
            bodyKey: `notifications.daily-calendar.body-${kind}`,
            args: {
              supportiveWindows: summary.supportiveWindows,
              cautionWindows: summary.cautionWindows,
            },
            lang: context.language,
            data: {
              action: { version: 1, type: 'calendar', mode: context.mode },
              date: day.date,
              timezone: context.timezone,
              windows: summary.windows,
              delivery: { context },
            },
          },
        });
      }
    }
    signal?.throwIfAborted();
    if (!currentAvailable) return 'waiting-calendar';
    const accepted = await this.notifications.reconcileScheduled(
      user.id,
      [NotificationType.DAILY_CALENDAR],
      intents,
      context,
      lease,
    );
    signal?.throwIfAborted();
    if (!accepted) return false;
    return complete ? true : 'waiting-calendar';
  }
}
