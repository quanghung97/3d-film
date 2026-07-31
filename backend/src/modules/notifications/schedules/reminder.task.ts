import { Injectable } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { Cron } from '@nestjs/schedule';
import { EntityManager } from '@mikro-orm/postgresql';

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
): Set<string> {
  const marks = new Set<string>();
  for (let i = 0; i < windowMinutes; i++) {
    marks.add(localHHmm(new Date(now.getTime() - i * 60_000), timeZone));
  }
  return marks;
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

    // 1. Paginate through enabled notification settings so we never load the
    //    entire table into memory as the user base grows.
    let offset = 0;
    while (true) {
      const settings = await em.find(
        NotificationSetting,
        { enabled: true },
        {
          limit: ReminderTask.SETTINGS_PAGE_SIZE,
          offset,
          orderBy: { userId: 'ASC', type: 'ASC' },
        },
      );

      if (settings.length === 0) break;

      // 2. Batch-load owning users in ONE query (N+1 safe)
      const userIds = [...new Set(settings.map((s) => s.userId))];
      const users = await em.find(User, { id: { $in: userIds } });
      const userById = new Map(users.map((u) => [u.id, u]));

      // 3. For each setting, check whether its target HH:mm falls inside the
      //    last WINDOW_MINUTES marks in the user's local time (not an exact
      //    match on this instant — see WINDOW_MINUTES doc above)
      for (const setting of settings) {
        const user = userById.get(setting.userId);
        if (!user) {
          continue;
        }

        const localWindow = localHHmmWindow(
          now,
          user.timezone ?? 'UTC',
          ReminderTask.WINDOW_MINUTES,
        );
        if (!localWindow.has(setting.time)) continue;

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
