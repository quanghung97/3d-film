import { localDateString } from './local-time.helper';

/** Resolve a wall-clock time on a calendar date, applying that date's DST offset. */
export function localCalendarInstant(
  date: string,
  timeZone: string,
  hour: number,
  minute = 0,
): Date {
  const target =
    Date.parse(`${date}T00:00:00Z`) + (hour * 60 + minute) * 60_000;
  const formatter = new Intl.DateTimeFormat('en-GB', {
    timeZone,
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit',
    second: '2-digit',
    hourCycle: 'h23',
  });
  let instant = target;
  const visited = new Set<number>();
  for (let attempt = 0; attempt < 4; attempt++) {
    visited.add(instant);
    const parts = Object.fromEntries(
      formatter.formatToParts(instant).map((p) => [p.type, p.value]),
    );
    const local = Date.UTC(
      +parts.year,
      +parts.month - 1,
      +parts.day,
      +parts.hour,
      +parts.minute,
      +parts.second,
    );
    const correction = target - local;
    const previous = instant;
    instant += correction;
    if (!correction) break;
    // A forward DST jump can remove midnight. Resolve the oscillating gap
    // to the later instant on the requested date, rather than the prior day.
    if (visited.has(instant)) return new Date(Math.max(previous, instant));
  }
  return new Date(instant);
}

/** Core date-only period boundaries retain their calendar date in every zone. */
export function calendarLeadAt(
  event: string,
  days: number,
  timeZone: string,
): Date {
  const eventDate = /^\d{4}-\d{2}-\d{2}$/.test(event)
    ? event
    : localDateString(new Date(event), timeZone);
  const date = new Date(`${eventDate}T00:00:00Z`);
  date.setUTCDate(date.getUTCDate() - days);
  return localCalendarInstant(date.toISOString().slice(0, 10), timeZone, 16);
}
