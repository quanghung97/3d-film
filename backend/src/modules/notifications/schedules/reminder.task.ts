import { Injectable } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { Cron } from '@nestjs/schedule';
import { EntityManager } from '@mikro-orm/postgresql';
import { FilterQuery } from '@mikro-orm/core';

import { NotificationType } from '@common/enums';
import { NotificationSetting } from '@/modules/users/entities/notification-setting.entity';
import { User } from '@/modules/users/entities/user.entity';
import { NotificationService } from '@/modules/notifications/services/notification.service';

/**
 * Returns the wall-clock HH:mm in the given IANA timezone for the given instant.
 * Falls back to UTC on invalid/missing timezone.
 *
 * NOTE: en-GB with hour12:false can emit "24:05" at midnight on some Node
 * versions. We normalise by replacing a leading "24" hour with "00".
 */
function localHHmm(at: Date, timeZone: string): string {
  const fmt = (tz: string) =>
    new Intl.DateTimeFormat('en-GB', {
      timeZone: tz,
      hour: '2-digit',
      minute: '2-digit',
      hour12: false,
    }).format(at);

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

/**
 * Builds the set of HH:mm marks covered by the last `windowMinutes` one-minute
 * ticks up to and including `now`, in the given timezone. Used to match a
 * reminder's target time against a widened polling window (see tick() below)
 * without special-casing hour/day/DST rollover — each mark is independently
 * formatted from a real Date offset.
 */
function localHHmmWindow(
  now: Date,
  timeZone: string,
  windowMinutes: number,
  windowCache?: Map<string, Set<string>>,
): Set<string> {
  // The window depends only on (now, timeZone), so memoize it per timezone for
  // the duration of a single tick (PERF-2) — construction drops to O(distinct
  // timezones) per page instead of N+1 Intl.DateTimeFormat builds per setting.
  if (windowCache) {
    const cached = windowCache.get(timeZone);
    if (cached) return cached;
  }
  const marks = new Set<string>();
  for (let i = 0; i < windowMinutes; i++) {
    marks.add(localHHmm(new Date(now.getTime() - i * 60_000), timeZone));
  }
  if (windowCache) windowCache.set(timeZone, marks);
  return marks;
}

/**
 * Returns the user's local calendar date (YYYY-MM-DD) for the given instant, in
 * the given IANA timezone. Used as the day component of the reminder idempotency
 * key so each user receives at most one reminder of a given type per local day —
 * matching the "golden hour" fixed-HH:mm scheduling model.
 */
function localDateString(at: Date, timeZone: string): string {
  const fmt = (tz: string) =>
    new Intl.DateTimeFormat('en-CA', {
      timeZone: tz,
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
    }).format(at);
  try {
    return fmt(timeZone);
  } catch {
    return fmt('UTC');
  }
}

@Injectable()
export class ReminderTask {
  /**
   * How many NotificationSetting rows to fetch per page. Keeps per-tick memory
   * bounded as the user base grows — no single query loads the entire table.
   */
  private static readonly SETTINGS_PAGE_SIZE = 200;

  /**
   * Tick interval in minutes, mirrors the @Cron schedule below (every 5 min). Reminders
   * are "golden hour" style (fixed HH:mm, not second-precision), so polling every
   * 5 minutes instead of every 1 is fine — but a longer tick means a slow prior
   * tick is far less likely to overlap the next one, which is the actual reason
   * for widening it (a 1-minute tick risks two concurrent runs both matching the
   * same setting.time and double-sending). We compensate by matching against the
   * last WINDOW_MINUTES one-minute marks so no setting.time inside the window is
   * missed, instead of requiring an exact match on the instant the tick fires.
   */
  private static readonly WINDOW_MINUTES = 5;

  /**
   * Lock key for the sweep. A fixed int8 so every replica contends for the same
   * advisory lock — ASCII "RMND" = 0x524D4E44 = 1381129540.
   */
  private static readonly SWEEP_LOCK_KEY = 1381129540;

  constructor(
    @InjectPinoLogger(ReminderTask.name)
    private readonly logger: PinoLogger,
    private readonly em: EntityManager,
    private readonly notificationService: NotificationService,
  ) {}

  @Cron('*/5 * * * *') // every 5 minutes
  async tick(now: Date = new Date()): Promise<void> {
    // Fork a contextual EM for this tick, exactly as the HTTP middleware does
    // per request (see outbox-relay.service.ts) — this task runs in a bare
    // ApplicationContext (schedule.ts) with no per-request context.
    const em = this.em.fork();

    // Distributed single-flight guard: the sweep must not run concurrently on
    // more than one scheduler replica (rolling deploy, scale-out, or clock skew).
    // Two replicas both matching the same settings would double-send reminders.
    // We acquire the transaction-scoped advisory lock ONLY around the idempotent
    // `reminder_sends` insert (the actual double-send guard) and release it
    // before dispatching — so the lock (and the DB connection behind it) is
    // never held during the slow, network-bound SQS fan-out. The lock is
    // auto-released on commit/rollback, so a dead replica cannot wedge the sweep.
    const windowCache = new Map<string, Set<string>>();
    let cursor: { userId: string; type: NotificationType } | null = null;

    while (true) {
      // 1. Paginate through enabled notification settings with keyset pagination
      //    (composite (user_id, type) cursor) so we never re-scan rows as the
      //    table grows and never load the whole table into memory. The
      //    (enabled, user_id, type) index backs both the filter and the
      //    deterministic orderBy (userId, type). Reads are cheap and run outside
      //    the lock.
      const where: FilterQuery<NotificationSetting> = { enabled: true };
      if (cursor) {
        // (user_id, type) > (cursor.userId, cursor.type): continue from the
        // last processed row of the previous page. Matches the orderBy below.
        where.$or = [
          { userId: { $gt: cursor.userId } },
          { userId: cursor.userId, type: { $gt: cursor.type } },
        ];
      }

      const settings = await em.find(NotificationSetting, where, {
        limit: ReminderTask.SETTINGS_PAGE_SIZE,
        orderBy: { userId: 'ASC', type: 'ASC' },
      });

      if (settings.length === 0) break;

      // 2. Batch-load owning users in ONE query (N+1 safe)
      const userIds = [...new Set(settings.map((s) => s.userId))];
      const users = await em.find(User, { id: { $in: userIds } });
      const userById = new Map(users.map((u) => [u.id, u]));

      // 3. Collect dispatch candidates: for each setting whose target HH:mm
      //    falls inside the last WINDOW_MINUTES marks in the user's local time
      //    (not an exact match on this instant — see WINDOW_MINUTES doc above).
      //    We also snapshot each candidate's resolved language so dispatch never
      //    has to re-read the User row.
      const candidates: Array<{
        userId: string;
        type: NotificationType;
        scheduledLocalDate: string;
        lang: string;
      }> = [];

      for (const setting of settings) {
        const user = userById.get(setting.userId);
        if (!user) continue;

        const tz = user.timezone ?? 'UTC';
        const localWindow = localHHmmWindow(
          now,
          tz,
          ReminderTask.WINDOW_MINUTES,
          windowCache,
        );
        if (!localWindow.has(setting.time)) continue;

        candidates.push({
          userId: setting.userId,
          type: setting.type,
          scheduledLocalDate: localDateString(now, tz),
          lang: user.language ?? 'en',
        });
      }

      if (candidates.length > 0) {
        // 4. ONE batch insert with ON CONFLICT DO NOTHING records every dispatch
        //    intent. Rows that already exist — a prior send for this (user, type,
        //    local-day) — conflict and are skipped, so idempotency is preserved
        //    by the unique constraint. RETURNING yields exactly the rows we still
        //    need to dispatch. This runs INSIDE the advisory-lock transaction
        //    (the lock is the single-flight guard), then commits and RELEASES
        //    the lock.
        const toDispatch = await em.transactional(async (tx) => {
          await tx.execute(
            `SELECT pg_advisory_xact_lock(${ReminderTask.SWEEP_LOCK_KEY})`,
          );

          const placeholders: string[] = [];
          const params: any[] = [];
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
              (r) =>
                `${r.user_id}|${r.notification_type}|${r.scheduled_local_date}`,
            ),
          );

          // Keep only the candidates the insert actually recorded (the rest
          // already conflicted with an earlier send).
          return candidates.filter((c) =>
            insertedKeys.has(`${c.userId}|${c.type}|${c.scheduledLocalDate}`),
          );
        });

        // 5. Dispatch OUTSIDE the lock. sendBatchToUsers batches the Notification
        //    rows into a single INSERT and fans the SQS dispatch out in parallel
        //    (bounded concurrency), so a single slow/failing send doesn't block
        //    the rest of the tick and the advisory lock is long released. The
        //    per-batch try/catch keeps one dispatch failure from aborting the tick.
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
              `Failed to dispatch ${toDispatch.length} reminder(s) outside the lock`,
              stack,
            );
          }
        }
      }

      // 6. Advance the keyset cursor to the last processed row of this page.
      const last = settings[settings.length - 1];
      cursor = { userId: last.userId, type: last.type };
    }
  }
}
