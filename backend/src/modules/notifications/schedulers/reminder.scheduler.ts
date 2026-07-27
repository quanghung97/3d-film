import { Injectable, Logger } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { EntityManager } from '@mikro-orm/postgresql';

import { NotificationSetting } from '@/modules/users/entities/notification-setting.entity';
import { User } from '@/modules/users/entities/user.entity';
import { NotificationService } from '../services/notification.service';
import { NOTIFICATION_CONSTANTS } from '../constants';

/**
 * Returns the current wall-clock HH:mm in the given IANA timezone.
 * Falls back to UTC on invalid/missing timezone.
 *
 * NOTE: en-GB with hour12:false can emit "24:05" at midnight on some Node
 * versions. We normalise by replacing a leading "24" hour with "00".
 */
function localHHmm(now: Date, timeZone: string): string {
  const fmt = (tz: string) =>
    new Intl.DateTimeFormat('en-GB', {
      timeZone: tz,
      hour: '2-digit',
      minute: '2-digit',
      hour12: false,
    }).format(now);

  let result: string;
  try {
    result = fmt(timeZone);
  } catch {
    result = fmt('UTC');
  }

  // Normalise midnight "24:mm" → "00:mm"
  if (result.startsWith('24:')) {
    result = '00:' + result.slice(3);
  }
  return result;
}

@Injectable()
export class ReminderScheduler {
  private readonly logger = new Logger(ReminderScheduler.name);

  /**
   * How many NotificationSetting rows to fetch per page. Keeps per-tick memory
   * bounded as the user base grows — no single query loads the entire table.
   */
  private static readonly SETTINGS_PAGE_SIZE = 200;

  constructor(
    private readonly em: EntityManager,
    private readonly notificationService: NotificationService,
  ) {}

  @Cron('* * * * *') // every minute
  async tick(now: Date = new Date()): Promise<void> {
    // 0. Fork a contextual EM for this tick, exactly as the HTTP middleware does per request (RequestContext.create(orm.em)).
    const em = this.em.fork();

    // Multi-pod safety: hold a cross-instance advisory lock for the WHOLE sweep so
    // scaling the API to N replicas can't make each replica fire the same reminders.
    // `pg_try_advisory_xact_lock` auto-releases at the end of this transaction, so a
    // crashed worker can never strand it. The probe and the sweep share the SAME
    // transaction/connection — running the probe in a bare (autocommit) execute would
    // release the lock immediately and serialize nothing. (Mirrors SqsWorkerService's
    // unique-job lock; not the SubscriptionExpiryTask pattern, whose probe isn't held
    // during the work.)
    await em.transactional(async (tx) => {
      const lockRows = await tx
        .getConnection()
        .execute(
          'SELECT pg_try_advisory_xact_lock(?, ?) AS locked',
          [
            NOTIFICATION_CONSTANTS.REMINDER_LOCK_KEY_1,
            NOTIFICATION_CONSTANTS.REMINDER_LOCK_KEY_2,
          ],
          'all',
          tx.getTransactionContext(),
        );
      if (!lockRows[0]?.locked) {
        this.logger.debug(
          'Reminder lock held by another pod — skipping this tick',
        );
        return;
      }

      await this.runSweep(em, now);
    });
  }

  /** The paginated reminder sweep. Public-ish: factored out of tick() so the lock guards it as one unit. */
  private async runSweep(em: EntityManager, now: Date): Promise<void> {
    // 1. Paginate through enabled notification settings so we never load the
    //    entire table into memory as the user base grows (the original
    //    unbounded query would become a scalability bottleneck at scale).
    let offset = 0;
    while (true) {
      const settings = await em.find(
        NotificationSetting,
        { enabled: true },
        {
          limit: ReminderScheduler.SETTINGS_PAGE_SIZE,
          offset,
          orderBy: { userId: 'ASC', type: 'ASC' },
        },
      );

      if (settings.length === 0) break;

      // 2. Batch-load owning users in ONE query (N+1 safe)
      const userIds = [...new Set(settings.map((s) => s.userId))];
      const users = await em.find(User, { id: { $in: userIds } });
      const userById = new Map(users.map((u) => [u.id, u]));

      // 3. For each setting, compute the user's local HH:mm and compare
      for (const setting of settings) {
        const user = userById.get(setting.userId);
        if (!user) {
          // User was deleted or not found — skip silently
          continue;
        }

        const localTime = localHHmm(now, user.timezone ?? 'UTC');
        if (localTime !== setting.time) continue;

        // 4. Per-setting try/catch so one failure does not abort the whole tick
        try {
          await this.notificationService.sendToUser({
            userId: setting.userId,
            type: setting.type,
            titleKey: `notifications.${setting.type}.title`,
            bodyKey: `notifications.${setting.type}.body`,
          });
        } catch (err) {
          const stack =
            err instanceof Error ? (err.stack ?? err.message) : String(err);
          this.logger.error(
            `Failed to send reminder for userId=${setting.userId} type=${setting.type}`,
            stack,
          );
        }
      }

      // 5. Advance page offset for the next iteration
      offset += settings.length;
    }
  }
}
