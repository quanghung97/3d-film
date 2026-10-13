// @ts-nocheck
import {
  calendarLeadAt,
  localCalendarInstant,
} from '@/modules/notifications/helpers/scheduled-time.helper';

describe('notification calendar lead times', () => {
  it.each([
    ['2026-03-29', 'Asia/Beirut', '2026-03-28T22:00:00.000Z'],
    ['2026-04-24', 'Africa/Cairo', '2026-04-23T22:00:00.000Z'],
    ['2026-09-06', 'America/Santiago', '2026-09-06T04:00:00.000Z'],
    ['2026-03-08', 'America/Havana', '2026-03-08T05:00:00.000Z'],
  ])(
    'resolves the skipped midnight on %s to the first valid instant in %s',
    (date, timezone, expected) => {
      expect(localCalendarInstant(date, timezone, 0).toISOString()).toBe(
        expected,
      );
    },
  );
  it.each([
    ['2026-10-18T02:00:00Z', 3, 'Asia/Ho_Chi_Minh', '2026-10-15T09:00:00.000Z'],
    ['2026-03-09T14:00:00Z', 3, 'America/New_York', '2026-03-06T21:00:00.000Z'],
    ['2026-11-02T14:00:00Z', 3, 'America/New_York', '2026-10-30T20:00:00.000Z'],
    ['2026-01-01', 3, 'Pacific/Auckland', '2025-12-29T03:00:00.000Z'],
  ])(
    'subtracts calendar days from %s in %s',
    (event, lead, timezone, expected) => {
      expect(calendarLeadAt(event, lead, timezone).toISOString()).toBe(
        expected,
      );
    },
  );

  it('uses a Core date-only boundary as the local calendar date', () => {
    expect(
      calendarLeadAt('2026-03-09', 1, 'America/New_York').toISOString(),
    ).toBe('2026-03-08T20:00:00.000Z');
    expect(
      localCalendarInstant('2026-03-09', 'America/New_York', 0).toISOString(),
    ).toBe('2026-03-09T04:00:00.000Z');
  });
});
