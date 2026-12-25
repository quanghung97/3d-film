import { Injectable } from '@nestjs/common';
import { I18nService } from 'nestjs-i18n';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import { NotificationUpcomingCacheService } from './notification-upcoming-cache.service';
import { User } from '@/modules/users/entities/user.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { NotificationService } from './notification.service';
import { NotificationPeriodCacheService } from './notification-period-cache.service';
import type {
  NotificationPlanningCommand,
  NotificationPlanningResult,
} from '../interfaces';
import { NotificationType } from '@common/enums';
import { ConversationMode } from '@/modules/conversation/enums';
import type {
  NotificationIntentInput,
  NotificationScheduleContext,
} from '../interfaces/notification-intent.interface';
import type {
  PeriodBoundary,
  PeriodContext,
} from '../interfaces/period-context.interface';
import {
  calendarLeadAt,
  localCalendarInstant,
} from '../helpers/scheduled-time.helper';
import { periodBoundary } from '../helpers/period-normalization.helper';
import { DailyCalendarPlannerService } from './daily-calendar-planner.service';

@Injectable()
export class EventNotificationPlannerService {
  constructor(
    private readonly periods: NotificationPeriodCacheService,
    private readonly upcoming: NotificationUpcomingCacheService,
    private readonly notifications: NotificationService,
    private readonly i18n: I18nService,
    @InjectPinoLogger(EventNotificationPlannerService.name)
    private readonly logger: PinoLogger,
    private readonly dailyCalendar: DailyCalendarPlannerService,
  ) {}

  async planUser(
    user: User,
    birth: BirthData | null,
    now = new Date(),
    lease?: NotificationPlanningCommand,
    signal?: AbortSignal,
  ): Promise<NotificationPlanningResult> {
    signal?.throwIfAborted();
    const expectedContext = this.deliveryContext(user, birth);
    if (!birth?.chartId) {
      return this.notifications.reconcileScheduled(
        user.id,
        [
          NotificationType.DASHA_UPCOMING,
          NotificationType.UPCOMING_EVENT,
          NotificationType.DAILY_CALENDAR,
        ],
        [],
        expectedContext,
        lease,
      );
    }
    let complete = true;
    // Reconcile each source only after a complete successful read. A partner
    // outage leaves its previous durable schedule available for the next tick.
    try {
      const periods = await this.periodIntents(user, birth, now, signal);
      signal?.throwIfAborted();
      const accepted = await this.notifications.reconcileScheduled(
        user.id,
        [NotificationType.DASHA_UPCOMING],
        periods,
        expectedContext,
        lease,
      );
      if (!accepted) return false;
    } catch (error) {
      signal?.throwIfAborted();
      complete = false;
      this.logger.warn(
        { err: error, userId: user.id },
        'period notification planning deferred',
      );
    }
    try {
      signal?.throwIfAborted();
      const cards = await this.upcoming.getForPlanning(user, birth, signal);
      signal?.throwIfAborted();
      const intents: NotificationIntentInput[] = [];
      for (const card of cards) {
        const start = card.narrativeWindow?.startAtUtc;
        if (
          card.timing !== 'future' ||
          !start ||
          !Number.isFinite(Date.parse(start)) ||
          Date.parse(start) <= now.getTime()
        )
          continue;
        const dueAt = calendarLeadAt(start, 1, user.timezone ?? 'UTC');
        if (!this.withinHorizon(dueAt, now)) continue;
        intents.push({
          dedupKey: `upcoming:${birth.chartId}:${card.id}:${new Date(start).toISOString()}`,
          dueAt,
          expiresAt: new Date(start),
          payload: {
            userId: user.id,
            type: NotificationType.UPCOMING_EVENT,
            titleKey: 'notifications.upcoming-event.title',
            bodyKey: 'notifications.upcoming-event.body',
            args: { eventTitle: card.title },
            lang: this.language(user),
            data: {
              action: {
                version: 1,
                type: 'transit_detail',
                mode: this.mode(user),
                transitSnapshot: card,
              },
              delivery: { context: this.deliveryContext(user, birth) },
            },
          },
        });
      }
      const accepted = await this.notifications.reconcileScheduled(
        user.id,
        [NotificationType.UPCOMING_EVENT],
        intents,
        expectedContext,
        lease,
      );
      if (!accepted) return false;
    } catch (error) {
      signal?.throwIfAborted();
      complete = false;
      this.logger.warn(
        { err: error, userId: user.id },
        'upcoming notification planning deferred',
      );
    }
    try {
      signal?.throwIfAborted();
      const calendar = await this.dailyCalendar.planUser(
        user,
        birth,
        now,
        lease,
        signal,
      );
      signal?.throwIfAborted();
      if (calendar === false) complete = false;
      if (complete && calendar === 'waiting-calendar') return calendar;
    } catch (error) {
      signal?.throwIfAborted();
      complete = false;
      this.logger.warn(
        { err: error, userId: user.id },
        'daily calendar planning deferred',
      );
    }
    return complete;
  }

  private async periodIntents(
    user: User,
    birth: BirthData,
    now: Date,
    signal?: AbortSignal,
  ): Promise<NotificationIntentInput[]> {
    const chart = birth.chartResult;
    const majors =
      chart?.mode === 'vedic'
        ? chart.dasha?.vimshottariDasha?.mahadashas
        : chart?.mode === 'western'
          ? chart.period?.planetaryPeriods?.majorPeriods
          : [];
    const contexts: PeriodContext[] = [];
    const mode = this.mode(user);
    const sourceEnd = now.getTime() + 12 * 86_400_000;
    for (const rawMajor of majors ?? []) {
      const major = periodBoundary(rawMajor, 'maha');
      if (!major) continue;
      contexts.push({ ...major, mode, ancestors: [] });
      const subs = (
        chart?.mode === 'vedic' ? rawMajor.antardasas : rawMajor.subPeriods
      ) as Record<string, unknown>[] | undefined;
      for (const rawSub of subs ?? []) {
        const sub = periodBoundary(rawSub, 'antar');
        if (!sub) continue;
        contexts.push({ ...sub, mode, ancestors: [major] });
        if (
          Date.parse(sub.endDate) < now.getTime() - 86_400_000 ||
          Date.parse(sub.startDate) > sourceEnd
        )
          continue;
        signal?.throwIfAborted();
        const result = await this.periods.computePratyantardasha(
          {
            antarPlanet:
              mode === ConversationMode.WESTERN
                ? this.westernPlanet(sub.planet)
                : sub.planet,
            antarStartDate: sub.startDate,
            antarEndDate: sub.endDate,
            mode,
          },
          undefined,
          signal,
        );
        signal?.throwIfAborted();
        for (const rawMinor of result.pratyantardasas) {
          const minor = periodBoundary({ ...rawMinor }, 'pratyantar');
          if (minor) contexts.push({ ...minor, mode, ancestors: [major, sub] });
        }
      }
    }
    const ranks = { maha: 0, antar: 1, pratyantar: 2 };
    const highestAtBoundary = new Map<string, PeriodContext>();
    for (const context of contexts) {
      const existing = highestAtBoundary.get(context.startDate);
      if (!existing || ranks[context.tier] < ranks[existing.tier])
        highestAtBoundary.set(context.startDate, context);
    }
    return [...highestAtBoundary.values()].flatMap((period) => {
      const timezone = user.timezone ?? 'UTC';
      const expiresAt = localCalendarInstant(period.startDate, timezone, 0);
      const dueAt = calendarLeadAt(period.startDate, 3, timezone);
      if (expiresAt <= now || !this.withinHorizon(dueAt, now)) return [];
      return [
        {
          dedupKey: `period:${birth.chartId}:${period.tier}:${period.planet}:${period.startDate}`,
          dueAt,
          expiresAt,
          payload: {
            userId: user.id,
            type: NotificationType.DASHA_UPCOMING,
            titleKey: 'notifications.dasha-upcoming.title',
            bodyKey: 'notifications.dasha-upcoming.body',
            args: {
              tier: this.tierLabel(period.tier, user),
              planet: this.planetLabel(period.planet, user),
            },
            lang: this.language(user),
            data: {
              action: {
                version: 1,
                type: 'ask_prefill',
                mode,
                question: this.question(period, user),
                periodContext: period,
              },
              delivery: { context: this.deliveryContext(user, birth) },
            },
          },
        },
      ];
    });
  }

  private question(period: PeriodContext, user: User): string {
    const args = {
      tier: this.tierLabel(period.tier, user),
      planet: this.planetLabel(period.planet, user),
      startDate: this.formatDate(period.startDate, user),
      endDate: this.formatDate(period.endDate, user),
      ancestors: [...period.ancestors]
        .reverse()
        .map((ancestor) =>
          this.text('within', user, {
            tier: this.tierLabel(ancestor.tier, user),
            planet: this.planetLabel(ancestor.planet, user),
          }),
        )
        .join(' '),
    };
    return this.text('question', user, args)
      .replace(/\s+\?/g, '?')
      .replace(/\s{2,}/g, ' ')
      .trim();
  }

  private tierLabel(tier: PeriodBoundary['tier'], user: User): string {
    return this.text(`tiers.${this.mode(user)}.${tier}`, user);
  }

  private planetLabel(planet: string, user: User): string {
    return this.text(
      `planets.${this.mode(user) === ConversationMode.WESTERN ? this.westernPlanet(planet).replace(/ /g, '') : planet}`,
      user,
    );
  }

  private westernPlanet(planet: string): string {
    return planet === 'Rahu'
      ? 'North Node'
      : planet === 'Ketu'
        ? 'South Node'
        : planet;
  }

  private formatDate(date: string, user: User): string {
    return new Intl.DateTimeFormat(this.language(user), {
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      timeZone: 'UTC',
    }).format(new Date(date));
  }

  private text(
    key: string,
    user: User,
    args: Record<string, string> = {},
  ): string {
    return this.i18n.translate(`period-notifications.${key}`, {
      lang: this.language(user),
      args,
    });
  }

  private withinHorizon(dueAt: Date, now: Date): boolean {
    return dueAt >= now && dueAt.getTime() <= now.getTime() + 7 * 86_400_000;
  }

  private language(user: User): string {
    return user.language ?? 'en';
  }
  private mode(user: User): ConversationMode {
    return user.conversationMode ?? ConversationMode.WESTERN;
  }
  private deliveryContext(
    user: User,
    birth: BirthData | null,
  ): NotificationScheduleContext {
    return {
      chartId: birth?.chartId ?? null,
      timezone: user.timezone ?? 'UTC',
      mode: this.mode(user),
      language: this.language(user),
      planningVersion: user.notificationPlanVersion ?? 0,
    };
  }
}
