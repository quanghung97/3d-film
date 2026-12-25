import { Inject, Injectable, Optional } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { Cron } from '@nestjs/schedule';
import { EntityManager } from '@mikro-orm/postgresql';
import { RequestContext } from '@mikro-orm/core';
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
  private running = false;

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
    if (this.running) return;
    this.running = true;
    try {
      const em = this.em.fork();
      await RequestContext.create(em, () => this.sweep(em, now));
    } finally {
      this.running = false;
    }
  }

  private async sweep(em: EntityManager, now: Date): Promise<void> {
    // REASON: read distinct active timezones through the timezone index, then
    // fetch only accounts with a due, as-yet-unclaimed local reminder slot.
    const zones = await em.execute<{ timezone: string }[]>(
      "select distinct timezone from users where deleted_at is null and deletion_state = 'active'",
    );
    for (const { timezone } of zones) {
      try {
        await this.sweepTimezone(em, timezone, now);
      } catch (error) {
        this.logger.warn(
          { err: error, timezone },
          'weekly notification timezone deferred',
        );
      }
    }
  }

  private async sweepTimezone(
    em: EntityManager,
    timezone: string,
    now: Date,
  ): Promise<void> {
    const dayOfWeek = localDayOfWeek(now, timezone);
    const schedule = SCHEDULES.find((slot) => slot.dayOfWeek === dayOfWeek);
    if (!schedule) return;

    const localTime = localHHmm(now, timezone);
    const isLearningTip = schedule.type === NotificationType.VEDIC_TIP;
    if (
      localTime < schedule.time ||
      (isLearningTip && localTime >= LEARNING_TIP_CUTOFF)
    )
      return;

    const scheduledLocalDate = localDateString(now, timezone);
    const tip = isLearningTip
      ? this.tip(scheduledLocalDate, dayOfWeek)
      : undefined;
    const copyKey = tip
      ? `learning-tips.${tip.id}.${tip.style}`
      : `notifications.${schedule.type}`;
    const [hour, minute] = schedule.time.split(':').map(Number);
    const nextDate = new Date(`${scheduledLocalDate}T00:00:00Z`);
    nextDate.setUTCDate(nextDate.getUTCDate() + 1);
    const [expiryHour, expiryMinute] = (tip ? LEARNING_TIP_CUTOFF : '00:00')
      .split(':')
      .map(Number);
    const dueAt = localCalendarInstant(
      scheduledLocalDate,
      timezone,
      hour,
      minute,
    );
    const expiresAt = localCalendarInstant(
      tip ? scheduledLocalDate : nextDate.toISOString().slice(0, 10),
      timezone,
      expiryHour,
      expiryMinute,
    );

    let cursor: string | undefined;
    while (true) {
      // REASON: the indexed anti-join avoids revisiting claimed reminder slots.
      const users: Pick<User, 'id' | 'language' | 'conversationMode'>[] =
        await em.execute(
          `select u.id, u.language, u.conversation_mode as "conversationMode"
           from users u where u.deleted_at is null and u.deletion_state = 'active'
             and u.timezone = ? ${cursor ? 'and u.id > ?' : ''}
             and not exists (
               select 1 from reminder_sends r
               where r.user_id = u.id and r.notification_type = ?
                 and r.scheduled_local_date = ?
             )
           order by u.id limit 200`,
          [
            timezone,
            ...(cursor ? [cursor] : []),
            schedule.type,
            scheduledLocalDate,
          ],
        );
      if (!users.length) break;
      const notificationIds: string[] = [];
      for (const user of users) {
        const candidate: EngagementCandidate = {
          userId: user.id,
          type: schedule.type,
          lang: user.language ?? 'en',
          mode: user.conversationMode ?? ConversationMode.WESTERN,
        };
        try {
          if (!(await this.isInAudience(candidate))) continue;
          const notificationId = await em.transactional(async (tx) => {
            // Another replica can claim after the anti-join; keep the durable
            // marker and intent in the same transaction.
            const claimed = await tx.execute(
              'INSERT INTO reminder_sends (user_id, notification_type, scheduled_local_date) VALUES (?, ?, ?) ON CONFLICT (user_id, notification_type, scheduled_local_date) DO NOTHING RETURNING user_id',
              [candidate.userId, candidate.type, scheduledLocalDate],
              'all',
            );
            if (!claimed.length) return null;
            return this.notificationService.recordIntent(tx, candidate.userId, {
              dedupKey: `weekly:${candidate.type}:${scheduledLocalDate}`,
              dueAt,
              expiresAt,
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
            });
          });
          if (notificationId) notificationIds.push(notificationId);
        } catch (error) {
          this.logger.warn(
            { err: error, userId: candidate.userId, type: candidate.type },
            'weekly notification deferred; slot remains retryable',
          );
        }
      }
      if (notificationIds.length) {
        try {
          await this.notificationService.dispatchPending(notificationIds);
        } catch (error) {
          this.logger.warn(
            { err: error, timezone },
            'weekly notification publication deferred',
          );
        }
      }
      cursor = users[users.length - 1].id;
      em.clear?.();
      if (users.length < 200) break;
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
