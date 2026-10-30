import type { PersonalizedCalendarDay } from 'public-vedic-sdk';
import type { DailyCalendarSummary, DailyCalendarWindow } from '../interfaces';

function clockSeconds(value: string): number | null {
  if (!/^\d{2}:\d{2}(?::\d{2})?$/.test(value)) return null;
  const [hour, minute, second = 0] = value.split(':').map(Number);
  if (
    hour > 24 ||
    minute > 59 ||
    second > 59 ||
    (hour === 24 && (minute !== 0 || second !== 0))
  )
    return null;
  return hour * 3600 + minute * 60 + second;
}

function clockTime(seconds: number): string {
  return [
    Math.floor(seconds / 3600),
    Math.floor((seconds % 3600) / 60),
    seconds % 60,
  ]
    .map((value) => String(value).padStart(2, '0'))
    .join(':');
}

function preview(windows: DailyCalendarWindow[]): string {
  const label = (time: string) =>
    time.endsWith(':00') ? time.slice(0, -3) : time;
  const text = windows
    .slice(0, 2)
    .map(({ startTime, endTime }) => `${label(startTime)}–${label(endTime)}`)
    .join(', ');
  return windows.length > 2 ? `${text} (+${windows.length - 2})` : text;
}

/** Preserve original personal states; dayTags are only a compressed display. */
export function dailyCalendarSummary(
  day: PersonalizedCalendarDay,
): DailyCalendarSummary | null {
  const windows: DailyCalendarWindow[] = [];
  let adjacent: DailyCalendarWindow | undefined;
  for (const period of day.personalPeriods) {
    if (period.tag !== 'supportive' && period.tag !== 'caution') {
      adjacent = undefined;
      continue;
    }
    const from = clockSeconds(period.startTime);
    const to = clockSeconds(period.endTime);
    if (from === null || to === null || from >= to) {
      adjacent = undefined;
      continue;
    }
    const startTime = clockTime(from);
    const endTime = clockTime(to);
    if (adjacent?.tag === period.tag && adjacent.endTime === startTime) {
      adjacent.endTime = endTime;
    } else {
      adjacent = { tag: period.tag, startTime, endTime };
      windows.push(adjacent);
    }
  }
  if (!windows.length) return null;
  return {
    supportiveWindows: preview(
      windows.filter(({ tag }) => tag === 'supportive'),
    ),
    cautionWindows: preview(windows.filter(({ tag }) => tag === 'caution')),
    windows,
  };
}
