import { Inject, Injectable, Optional } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { Cron } from '@nestjs/schedule';
import { EntityManager } from '@mikro-orm/postgresql';
import { FilterQuery } from '@mikro-orm/core';

import { NotificationType } from '@common/enums';
import {
  ENTITLEMENT_READER,
  type EntitlementReader,
} from '@common/security/entitlement-reader';
import { User } from '@/modules/users/entities/user.entity';
import { TransitNewsService } from '@/modules/home/services/transit-news.service';
import { NotificationService } from '../services/notification.service';
import { localDateString, localDayOfWeek, localHHmmWindow } from '../helpers';

/** One weekly engagement push: when it fires, in the user's own timezone. */
interface EngagementSchedule {
  type: NotificationType;
  /** 0 = Sunday, matching `Date.getUTCDay` / `localDayOfWeek`. */
  dayOfWeek: number;
  /** Local wall-clock HH:mm. */
  time: string;
}

/**
 * The weekly engagement pushes, per `docs/srs/10-notifications.md` §7b (N-PAY-05,
 * N-TIP-01) and §2 (N-CAREER-01). Each fires on a fixed weekday + local time in
 * the RECIPIENT's timezone, so the sweep matches per-user rather than globally.
 */
const SCHEDULES: EngagementSchedule[] = [
  // N-PAY-05 — Tuesday 14:00 local, Free tier only.
  { type: NotificationType.PRO_UPSELL, dayOfWeek: 2, time: '14:00' },
  // N-TIP-01 — Thursday 09:00 local, all tiers. Sends NOTHING today: see
  // VEDIC_TIP_CONTENT_AVAILABLE below.
  { type: NotificationType.VEDIC_TIP, dayOfWeek: 4, time: '09:00' },
  // N-CAREER-01 — Monday 09:00 local, users with a non-empty transit window.
  // The SRS describes an event trigger ("khi điều kiện transit thay đổi") but
  // does not define what constitutes a change, and no transit snapshot is
  // persisted to diff against — so this ships as a weekly digest gated on a
  // non-empty window. See the task doc block.
  { type: NotificationType.CAREER_UPDATE, dayOfWeek: 1, time: '09:00' },
];

/**
 * Whether the "bạn có biết" tip content exists yet.
 *
 * SRS `10-notifications.md` §7b records that the tip list is owned by the
 * content team and "chưa có trong repo" — it still does not exist. Rather than
 * invent Vedic teaching content, the sweep skips this type entirely: no row is
 * written and no push is sent. Flip this to `true` once the tip source lands,
 * and the schedule above starts firing with no other change.
 */
const VEDIC_TIP_CONTENT_AVAILABLE = false;

/**
 * Weekly engagement/marketing pushes (N-PAY-05, N-TIP-01, N-CAREER-01).
 *
 * Structurally a sibling of {@link ReminderTask}: same widened local-time
 * window, same `reminder_sends` idempotency table, same narrow-advisory-lock +
 * dispatch-outside-the-lock shape. It differs in what it sweeps — the `users`
 * table directly, since engagement pushes are not opt-in per-type rows in
 * `notification_settings` — and in that each schedule carries an AUDIENCE
 * filter (tier, or a live transit read) applied after the time match.
 *
 * Idempotency: `reminder_sends` is keyed `(user_id, notification_type,
 * scheduled_local_date)`. A weekly schedule matches exactly one local date per
 * week, so the per-local-day key is sufficient to make a re-run (crash, retry,
 * second replica) a no-op.
 *
 * These pushes are counted separately from the N-ALERT-* budget (SRS §8).
 */
@Injectable()
export class EngagementPushTask {
  /** Users per page. Bounds per-tick memory as the user base grows. */
  private static readonly USERS_PAGE_SIZE = 200;

  /**
   * Mirrors the @Cron schedule below. Matching against the last N one-minute
   * marks (rather than the exact tick instant) means no target time inside the
   * window is missed when a tick runs late. See ReminderTask.WINDOW_MINUTES.
   */
  private static readonly WINDOW_MINUTES = 5;

  /**
   * Lock key for this sweep — ASCII "ENGG" = 0x454E4747. Deliberately distinct
   * from ReminderTask's "RMND": the two sweeps touch different rows and must
   * not serialise against each other.
   */
  private static readonly SWEEP_LOCK_KEY = 1163019335;

  /**
   * How many audience checks to run at once. `career-update` reads the Vedic
   * partner per candidate (no transit cache exists), so this is the real
   * outbound-request bound for the tick. Mirrors
   * NotificationService.DISPATCH_CONCURRENCY.
   */
  private static readonly AUDIENCE_CONCURRENCY = 10;

  constructor(
    @InjectPinoLogger(EngagementPushTask.name)
    private readonly logger: PinoLogger,
    private readonly em: EntityManager,
    private readonly notificationService: NotificationService,
    @Optional()
    @Inject(ENTITLEMENT_READER)
    private readonly entitlement?: EntitlementReader,
    @Optional()
    private readonly transitNews?: TransitNewsService,
  ) {}

  @Cron('*/5 * * * *') // every 5 minutes
  async tick(now: Date = new Date()): Promise<void> {
    // Fork a contextual EM for this tick: the task runs in a bare
    // ApplicationContext (scheduler.ts) with no per-request context.
    const em = this.em.fork();

    const windowCache = new Map<string, Set<string>>();
    let cursor: string | null = null;

    while (true) {
      // 1. Keyset-paginate users by id so the sweep never re-scans rows and
      //    never loads the whole table.
      const where: FilterQuery<User> = cursor ? { id: { $gt: cursor } } : {};
      const users = await em.find(User, where, {
        limit: EngagementPushTask.USERS_PAGE_SIZE,
        orderBy: { id: 'ASC' },
      });

      if (users.length === 0) break;

      // 2. Match each (user, schedule) pair against the user's local weekday +
      //    time window. Cheap and purely in-memory — no audience work yet.
      const timeMatched: Array<{
        userId: string;
        type: NotificationType;
        scheduledLocalDate: string;
        lang: string;
      }> = [];

      for (const user of users) {
        const tz = user.timezone ?? 'UTC';
        const localWindow = localHHmmWindow(
          now,
          tz,
          EngagementPushTask.WINDOW_MINUTES,
          windowCache,
        );
        const dow = localDayOfWeek(now, tz);

        for (const schedule of SCHEDULES) {
          if (schedule.dayOfWeek !== dow) continue;
          if (!localWindow.has(schedule.time)) continue;
          if (!this.isTypeSendable(schedule.type)) continue;

          timeMatched.push({
            userId: user.id,
            type: schedule.type,
            scheduledLocalDate: localDateString(now, tz),
            lang: user.language ?? 'en',
          });
        }
      }

      // 3. Apply each type's AUDIENCE filter. Done before the idempotency
      //    insert so a user who fails the filter is not recorded as "sent" —
      //    otherwise a Free user who upgrades mid-window could be permanently
      //    skipped for that day.
      const candidates = await this.filterByAudience(timeMatched);

      if (candidates.length > 0) {
        // 4. ONE batch insert under the advisory lock records every dispatch
        //    intent; rows that already exist conflict and are skipped, so
        //    idempotency rests on the unique constraint. RETURNING yields
        //    exactly the rows still to dispatch.
        const toDispatch = await em.transactional(async (tx) => {
          await tx.execute(
            `SELECT pg_advisory_xact_lock(${EngagementPushTask.SWEEP_LOCK_KEY})`,
          );

          const placeholders: string[] = [];
          const params: unknown[] = [];
          for (const c of candidates) {
            placeholders.push('(?, ?, ?)');
            params.push(c.userId, c.type, c.scheduledLocalDate);
          }

          const inserted = await tx.execute(
            `INSERT INTO reminder_sends (user_id, notification_type, scheduled_local_date)
             VALUES ${placeholders.join(', ')}
             ON CONFLICT (user_id, notification_type, scheduled_local_date) DO NOTHING
             RETURNING user_id, notification_type, scheduled_local_date`,
            params,
            'all',
          );

          const insertedKeys = new Set(
            inserted.map(
              (r: {
                user_id: string;
                notification_type: string;
                scheduled_local_date: string;
              }) =>
                `${r.user_id}|${r.notification_type}|${r.scheduled_local_date}`,
            ),
          );

          return candidates.filter((c) =>
            insertedKeys.has(`${c.userId}|${c.type}|${c.scheduledLocalDate}`),
          );
        });

        // 5. Dispatch OUTSIDE the lock, so the lock (and its DB connection) is
        //    never held across the network-bound SQS fan-out. One dispatch
        //    failure must not abort the tick.
        if (toDispatch.length > 0) {
          try {
            await this.notificationService.sendBatchToUsers(
              toDispatch.map((c) => ({
                userId: c.userId,
                type: c.type,
                titleKey: `notifications.${c.type}.title`,
                bodyKey: `notifications.${c.type}.body`,
                lang: c.lang,
              })),
            );
          } catch (err) {
            const stack =
              err instanceof Error ? (err.stack ?? err.message) : String(err);
            this.logger.error(
              `Failed to dispatch ${toDispatch.length} engagement push(es) outside the lock`,
              stack,
            );
          }
        }
      }

      // 6. Advance the keyset cursor to the last row of this page.
      cursor = users[users.length - 1].id;
    }
  }

  /** Whether this type has everything it needs to be sent at all. */
  private isTypeSendable(type: NotificationType): boolean {
    if (type === NotificationType.VEDIC_TIP) {
      return VEDIC_TIP_CONTENT_AVAILABLE;
    }
    return true;
  }

  /**
   * Keeps only the candidates whose type-specific audience condition holds.
   * Runs with bounded concurrency because `career-update` hits the Vedic
   * partner once per candidate.
   *
   * A candidate whose check THROWS is dropped, not sent: a partner outage or a
   * failed tier lookup must not turn into a wrong push. It will be retried by
   * the next tick inside the same window, since nothing was recorded for it.
   */
  private async filterByAudience<
    T extends { userId: string; type: NotificationType },
  >(candidates: T[]): Promise<T[]> {
    const kept: T[] = [];

    for (
      let i = 0;
      i < candidates.length;
      i += EngagementPushTask.AUDIENCE_CONCURRENCY
    ) {
      const batch = candidates.slice(
        i,
        i + EngagementPushTask.AUDIENCE_CONCURRENCY,
      );
      const results = await Promise.allSettled(
        batch.map((c) => this.isInAudience(c.userId, c.type)),
      );

      results.forEach((result, j) => {
        if (result.status === 'fulfilled' && result.value) {
          kept.push(batch[j]);
          return;
        }
        if (result.status === 'rejected') {
          this.logger.warn(
            `engagement: audience check failed for user=${batch[j].userId} type="${batch[j].type}" — skipping this tick`,
          );
        }
      });
    }

    return kept;
  }

  private async isInAudience(
    userId: string,
    type: NotificationType,
  ): Promise<boolean> {
    switch (type) {
      case NotificationType.PRO_UPSELL: {
        // Free tier only — stop nagging a user who already upgraded (FR-15.3).
        // With no reader bound, send nothing rather than spam paying users.
        if (!this.entitlement) return false;
        return (await this.entitlement.getTier(userId)) === 'free';
      }
      case NotificationType.CAREER_UPDATE: {
        // Only when the user actually has career/finance transit movement to
        // read about, so the push is never an empty promise.
        if (!this.transitNews) return false;
        const { events } = await this.transitNews.getEvents(userId);
        return events.length > 0;
      }
      default:
        return true;
    }
  }
}
