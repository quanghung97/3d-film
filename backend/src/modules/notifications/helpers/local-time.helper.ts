/**
 * Timezone helpers shared by the notification sweeps (ReminderTask,
 * EngagementPushTask). Every sweep fires on a fixed wall-clock time in the
 * USER's own timezone, so each needs the same three primitives: the local
 * HH:mm, the widened match window, and the local calendar date used as the
 * idempotency key's day component.
 *
 * Extracted verbatim from ReminderTask when the engagement sweep needed the
 * same logic — behavior is unchanged.
 */

/**
 * Returns the wall-clock HH:mm in the given IANA timezone for the given instant.
 * Falls back to UTC on invalid/missing timezone.
 *
 * NOTE: en-GB with hour12:false can emit "24:05" at midnight on some Node
 * versions. We normalise by replacing a leading "24" hour with "00".
 */
export function localHHmm(at: Date, timeZone: string): string {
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
 * target time against a widened polling window without special-casing
 * hour/day/DST rollover — each mark is independently formatted from a real
 * Date offset.
 */
export function localHHmmWindow(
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
 * the given IANA timezone. Used as the day component of the idempotency key so
 * each user receives at most one notification of a given type per local day —
 * matching the "golden hour" fixed-HH:mm scheduling model.
 */
export function localDateString(at: Date, timeZone: string): string {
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

/**
 * Returns the user's local day of week for the given instant (0 = Sunday,
 * matching `Date.getUTCDay`). The engagement sweeps fire on a fixed weekday in
 * the user's own timezone, which the UTC instant alone cannot answer: 09:00
 * Thursday in Asia/Ho_Chi_Minh is still Wednesday in UTC.
 */
export function localDayOfWeek(at: Date, timeZone: string): number {
  const fmt = (tz: string) =>
    new Intl.DateTimeFormat('en-US', { timeZone: tz, weekday: 'short' }).format(
      at,
    );

  let short: string;
  try {
    short = fmt(timeZone);
  } catch {
    short = fmt('UTC');
  }

  const index = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'].indexOf(
    short,
  );
  // An unrecognized weekday can only mean the formatter changed under us;
  // fall back to the UTC day rather than silently matching nothing.
  return index === -1 ? at.getUTCDay() : index;
}
