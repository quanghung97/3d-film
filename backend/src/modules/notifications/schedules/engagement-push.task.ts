import { Inject, Injectable, Optional } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { Cron } from '@nestjs/schedule';
import { EntityManager } from '@mikro-orm/postgresql';
import { FilterQuery, RequestContext } from '@mikro-orm/core';
import { NotificationType } from '@common/enums';
import {
  ENTITLEMENT_READER,
  type EntitlementReader,
} from '@common/security/entitlement-reader';
import { User } from '@/modules/users/entities/user.entity';
import { ConversationMode } from '@/modules/conversation/enums/conversation-mode.enum';
import { TransitNewsService } from '@/modules/home/services/transit-news.service';
import { VedicRestClient } from '@/modules/vedic/services/vedic-rest-client.service';
import type { VedicTip } from '@/modules/vedic/interfaces';
import type { EngagementCandidate } from '../interfaces/engagement-candidate.interface';
import { NotificationService } from '../services/notification.service';
import {
  localDateString,
  localDayOfWeek,
  localHHmm,
  localHHmmWindow,
} from '../helpers';
import { localCalendarInstant } from '../helpers/scheduled-time.helper';

const SCHEDULES = [
  { type: NotificationType.PRO_UPSELL, dayOfWeek: 2, time: '14:00' },
  { type: NotificationType.VEDIC_TIP, dayOfWeek: 4, time: '09:00' },
  { type: NotificationType.CAREER_UPDATE, dayOfWeek: 1, time: '09:00' },
];

/** Weekly dedup and delivery intent commit together; SQS is published afterwards. */
@Injectable()
export class EngagementPushTask {
  constructor(
    @InjectPinoLogger(EngagementPushTask.name)
    private readonly logger: PinoLogger,
    private readonly em: EntityManager,
    private readonly notificationService: NotificationService,
    @Optional()
    @Inject(ENTITLEMENT_READER)
    private readonly entitlement?: EntitlementReader,
    @Optional() private readonly transitNews?: TransitNewsService,
    @Optional() private readonly vedic?: VedicRestClient,
  ) {}

  @Cron('*/5 * * * *')
  async tick(now = new Date()): Promise<void> {
    const em = this.em.fork();
    await RequestContext.create(em, () => this.sweep(em, now));
  }

  private async sweep(em: EntityManager, now: Date): Promise<void> {
    // One successful/failing fetch per mode/locale per batch; no per-user catalog calls.
    const catalogs = new Map<string, Promise<VedicTip[]>>();
    const windowCache = new Map<string, Set<string>>();
    let cursor: string | undefined;
    while (true) {
      const where: FilterQuery<User> = cursor ? { id: { $gt: cursor } } : {};
      const users = await em.find(User, where, {
        fields: ['id', 'timezone', 'language', 'conversationMode'],
        limit: 200,
        orderBy: { id: 'ASC' },
      });
      if (!users.length) break;
      for (const user of users) {
        const timezone = user.timezone ?? 'UTC';
        for (const schedule of SCHEDULES) {
          if (schedule.dayOfWeek !== localDayOfWeek(now, timezone)) continue;
          // Weekly content can recover within its scheduled day after an outage;
          // the pre-existing career digest retains its five-minute match window.
          const matches =
            schedule.type === NotificationType.CAREER_UPDATE
              ? localHHmmWindow(now, timezone, 5, windowCache).has(
                  schedule.time,
                )
              : localHHmm(now, timezone) >= schedule.time;
          if (!matches) continue;
          const candidate: EngagementCandidate = {
            userId: user.id,
            type: schedule.type,
            time: schedule.time,
            scheduledLocalDate: localDateString(now, timezone),
            timezone,
            lang: user.language === 'vi' ? 'vi' : 'en',
            mode: user.conversationMode ?? ConversationMode.WESTERN,
          };
          try {
            if (!(await this.isInAudience(candidate))) continue;
            const tip =
              candidate.type === NotificationType.VEDIC_TIP
                ? await this.tip(candidate, catalogs)
                : undefined;
            const [hour, minute] = candidate.time.split(':').map(Number);
            const nextDate = new Date(
              `${candidate.scheduledLocalDate}T00:00:00Z`,
            );
            nextDate.setUTCDate(nextDate.getUTCDate() + 1);
            await em.transactional(async (tx) => {
              // ON CONFLICT + RETURNING claims a legacy weekly marker atomically;
              // a pre-existing marker must not be updated or dispatched again.
              const claimed = await tx.execute(
                'INSERT INTO reminder_sends (user_id, notification_type, scheduled_local_date) VALUES (?, ?, ?) ON CONFLICT (user_id, notification_type, scheduled_local_date) DO NOTHING RETURNING user_id',
                [
                  candidate.userId,
                  candidate.type,
                  candidate.scheduledLocalDate,
                ],
                'all',
              );
              if (!claimed.length) return;
              await this.notificationService.recordIntent(
                tx,
                candidate.userId,
                {
                  dedupKey: `weekly:${candidate.type}:${candidate.scheduledLocalDate}`,
                  dueAt: localCalendarInstant(
                    candidate.scheduledLocalDate,
                    timezone,
                    hour,
                    minute,
                  ),
                  expiresAt: localCalendarInstant(
                    nextDate.toISOString().slice(0, 10),
                    timezone,
                    0,
                  ),
                  payload: {
                    userId: candidate.userId,
                    type: candidate.type,
                    titleKey: `notifications.${candidate.type}.title`,
                    bodyKey: `notifications.${candidate.type}.body`,
                    lang: candidate.lang,
                    ...(tip ? { args: { tip: tip.text } } : {}),
                    data: {
                      action: {
                        version: 1,
                        type:
                          candidate.type === NotificationType.PRO_UPSELL
                            ? 'paywall'
                            : 'home',
                      },
                      ...(tip ? { tipId: tip.id } : {}),
                      delivery: {
                        context: {
                          timezone,
                          language: candidate.lang,
                          ...(tip ? { mode: candidate.mode } : {}),
                        },
                      },
                    },
                  },
                },
              );
            });
            await this.notificationService.dispatchPending();
          } catch (error) {
            this.logger.warn(
              { err: error, userId: candidate.userId, type: candidate.type },
              'weekly notification deferred; slot remains retryable',
            );
          }
        }
      }
      cursor = users[users.length - 1].id;
      em.clear?.();
    }
  }

  private async tip(
    candidate: EngagementCandidate,
    catalogs: Map<string, Promise<VedicTip[]>>,
  ): Promise<VedicTip> {
    const key = `${candidate.mode}:${candidate.lang}`;
    let catalog = catalogs.get(key);
    if (!catalog) {
      catalog = this.vedic!.getVedicTips(candidate.lang, candidate.mode);
      catalogs.set(key, catalog);
    }
    const tips = await catalog;
    if (
      !tips.length ||
      tips.some((tip) => !tip.id || !tip.text) ||
      new Set(tips.map((tip) => tip.id)).size !== tips.length
    )
      throw new Error('Invalid astrology tips catalog');
    const week = Math.floor(
      Date.parse(candidate.scheduledLocalDate) / (7 * 86_400_000),
    );
    return tips[((week % tips.length) + tips.length) % tips.length];
  }

  private async isInAudience(candidate: EngagementCandidate): Promise<boolean> {
    if (candidate.type === NotificationType.PRO_UPSELL)
      return (
        !!this.entitlement &&
        (await this.entitlement.getTier(candidate.userId)) === 'free'
      );
    if (candidate.type === NotificationType.CAREER_UPDATE)
      return (
        !!this.transitNews &&
        (await this.transitNews.getEvents(candidate.userId)).events.length > 0
      );
    return !!this.vedic;
  }
}
