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
import type { EngagementCandidate } from '../interfaces/engagement-candidate.interface';
import { NotificationService } from '../services/notification.service';
import { localDateString, localDayOfWeek, localHHmm } from '../helpers';
import { localCalendarInstant } from '../helpers/scheduled-time.helper';

const LEARNING_TIP_DAYS = [3, 0]; // Wednesday and Sunday in the local week
const LEARNING_TIP_CUTOFF = '20:30';

const SCHEDULES = [
  { type: NotificationType.PRO_UPSELL, dayOfWeek: 2, time: '14:00' },
  ...LEARNING_TIP_DAYS.map((dayOfWeek) => ({
    type: NotificationType.VEDIC_TIP,
    dayOfWeek,
    time: '19:30',
  })),
];

const LEARNING_TIP_IDS = [
  'sidereal-zodiac',
  'twelve-signs',
  'ascendant',
  'twelve-houses',
  'moon-sign',
  'nakshatras',
  'nine-grahas',
  'lunar-nodes',
  'vimshottari-cycle',
  'dasha-levels',
  'transits',
  'panchanga',
];
const LEARNING_TIP_STYLES = ['shock', 'curiosity', 'reflective'];

/** The scheduled-day marker and delivery intent commit together before publication. */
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
  ) {}

  @Cron('*/5 * * * *')
  async tick(now = new Date()): Promise<void> {
    const em = this.em.fork();
    await RequestContext.create(em, () => this.sweep(em, now));
  }

  private async sweep(em: EntityManager, now: Date): Promise<void> {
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
        const dayOfWeek = localDayOfWeek(now, timezone);
        for (const schedule of SCHEDULES) {
          if (schedule.dayOfWeek !== dayOfWeek) continue;
          const localTime = localHHmm(now, timezone);
          const isLearningTip = schedule.type === NotificationType.VEDIC_TIP;
          if (
            localTime < schedule.time ||
            (isLearningTip && localTime >= LEARNING_TIP_CUTOFF)
          )
            continue;
          const candidate: EngagementCandidate = {
            userId: user.id,
            type: schedule.type,
            time: schedule.time,
            scheduledLocalDate: localDateString(now, timezone),
            timezone,
            lang: user.language ?? 'en',
            mode: user.conversationMode ?? ConversationMode.WESTERN,
          };
          try {
            if (!(await this.isInAudience(candidate))) continue;
            const tip = isLearningTip
              ? this.tip(candidate.scheduledLocalDate, dayOfWeek)
              : undefined;
            const copyKey = tip
              ? `learning-tips.${tip.id}.${tip.style}`
              : `notifications.${candidate.type}`;
            const [hour, minute] = candidate.time.split(':').map(Number);
            const nextDate = new Date(
              `${candidate.scheduledLocalDate}T00:00:00Z`,
            );
            nextDate.setUTCDate(nextDate.getUTCDate() + 1);
            await em.transactional(async (tx) => {
              // Claim the local date atomically before writing its intent.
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
              const [expiryHour, expiryMinute] = (
                tip ? LEARNING_TIP_CUTOFF : '00:00'
              )
                .split(':')
                .map(Number);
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
                    tip
                      ? candidate.scheduledLocalDate
                      : nextDate.toISOString().slice(0, 10),
                    timezone,
                    expiryHour,
                    expiryMinute,
                  ),
                  payload: {
                    userId: candidate.userId,
                    type: candidate.type,
                    titleKey: `${copyKey}.title`,
                    bodyKey: `${copyKey}.body`,
                    lang: candidate.lang,
                    ...(tip ? { args: { mode: candidate.mode } } : {}),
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

  private tip(
    scheduledLocalDate: string,
    dayOfWeek: number,
  ): { id: string; style: string } {
    const firstMonday = Date.UTC(1970, 0, 5);
    const week = Math.floor(
      (Date.parse(scheduledLocalDate) - firstMonday) / (7 * 86_400_000),
    );
    const slot =
      week * LEARNING_TIP_DAYS.length + LEARNING_TIP_DAYS.indexOf(dayOfWeek);
    const topics = LEARNING_TIP_IDS.length;
    const styles = LEARNING_TIP_STYLES.length;
    const rotationLength = topics * styles;
    const index = ((slot % rotationLength) + rotationLength) % rotationLength;
    // Vary the style across slots and shift it on each pass through the topics.
    return {
      id: LEARNING_TIP_IDS[index % topics],
      style: LEARNING_TIP_STYLES[(index + Math.floor(index / topics)) % styles],
    };
  }

  private async isInAudience(candidate: EngagementCandidate): Promise<boolean> {
    if (candidate.type === NotificationType.PRO_UPSELL)
      return (
        !!this.entitlement &&
        (await this.entitlement.getTier(candidate.userId)) === 'free'
      );
    return true;
  }
}
