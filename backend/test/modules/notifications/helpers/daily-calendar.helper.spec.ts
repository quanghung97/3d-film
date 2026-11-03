// @ts-nocheck
import { dailyCalendarSummary } from '@/modules/notifications/helpers/daily-calendar.helper';

const period = (tag, startTime, endTime) => ({ tag, startTime, endTime });
const day = (...personalPeriods) => ({
  date: '2026-11-01',
  personalPeriods,
  dayTags: [period('supportive', '00:00:00', '24:00:00')],
});

describe('daily calendar summary', () => {
  it('preserves original favorable/caution intervals across the full local day', () => {
    expect(
      dailyCalendarSummary(
        day(
          period('supportive', '00:00:00', '10:30:00'),
          period('neutral', '10:30:00', '17:00:00'),
          period('caution', '17:00:00', '24:00:00'),
        ),
      ),
    ).toEqual({
      supportiveWindows: '00:00–10:30',
      cautionWindows: '17:00–24:00',
      windows: [
        period('supportive', '00:00:00', '10:30:00'),
        period('caution', '17:00:00', '24:00:00'),
      ],
    });
  });

  it('merges adjacent periods of the same classification', () => {
    expect(
      dailyCalendarSummary(
        day(
          period('supportive', '07:00', '09:00'),
          period('supportive', '09:00', '11:00'),
          period('caution', '11:00', '13:00'),
        ),
      ),
    ).toEqual({
      supportiveWindows: '07:00–11:00',
      cautionWindows: '11:00–13:00',
      windows: [
        period('supportive', '07:00:00', '11:00:00'),
        period('caution', '11:00:00', '13:00:00'),
      ],
    });
  });

  it('does not bridge neutral intervals, gaps, or another classification', () => {
    const result = dailyCalendarSummary(
      day(
        period('supportive', '07:00', '08:00'),
        period('neutral', '08:00', '09:00'),
        period('supportive', '09:00', '10:00'),
        period('supportive', '11:00', '12:00'),
        period('caution', '12:00', '13:00'),
        period('supportive', '13:00', '14:00'),
      ),
    );
    expect(result.windows).toHaveLength(5);
    expect(result.supportiveWindows).toBe('07:00–08:00, 09:00–10:00 (+2)');
    expect(result.cautionWindows).toBe('12:00–13:00');
  });

  it('caps each category preview independently while retaining all windows', () => {
    const result = dailyCalendarSummary(
      day(
        period('caution', '07:00', '08:00'),
        period('supportive', '08:00', '09:00'),
        period('caution', '09:00', '10:00'),
        period('supportive', '10:00', '11:00'),
        period('caution', '11:00', '12:00'),
      ),
    );
    expect(result.cautionWindows).toBe('07:00–08:00, 09:00–10:00 (+1)');
    expect(result.supportiveWindows).toBe('08:00–09:00, 10:00–11:00');
    expect(result.windows).toHaveLength(5);
  });

  it('formats preview labels as 24-hour HH:mm while preserving second-level windows', () => {
    expect(
      dailyCalendarSummary(day(period('supportive', '09:15:21', '13:30:59'))),
    ).toEqual({
      supportiveWindows: '09:15–13:30',
      cautionWindows: '',
      windows: [period('supportive', '09:15:21', '13:30:59')],
    });
  });

  it.each(['24:00', '24:00:00'])(
    'preserves terminal midnight %s as the end of the local day',
    (midnight) => {
      const result = dailyCalendarSummary(
        day(period('caution', '21:59:59', midnight)),
      );
      expect(result.cautionWindows).toBe('21:59–24:00');
      expect(result.windows).toEqual([
        period('caution', '21:59:59', '24:00:00'),
      ]);
    },
  );

  it('does not use compressed dayTags when all original intervals are neutral', () => {
    expect(
      dailyCalendarSummary(day(period('neutral', '00:00', '24:00'))),
    ).toBeNull();
  });

  it('includes intervals entirely before 07:00 and after 22:00', () => {
    expect(
      dailyCalendarSummary(
        day(
          period('supportive', '00:00', '07:00'),
          period('caution', '22:00', '24:00'),
        ),
      ),
    ).toEqual({
      supportiveWindows: '00:00–07:00',
      cautionWindows: '22:00–24:00',
      windows: [
        period('supportive', '00:00:00', '07:00:00'),
        period('caution', '22:00:00', '24:00:00'),
      ],
    });
  });

  it('omits seconds in early and late previews while preserving original boundaries', () => {
    expect(
      dailyCalendarSummary(
        day(
          period('supportive', '00:00:01', '06:59:59'),
          period('caution', '22:00:01', '23:59:59'),
        ),
      ),
    ).toEqual({
      supportiveWindows: '00:00–06:59',
      cautionWindows: '22:00–23:59',
      windows: [
        period('supportive', '00:00:01', '06:59:59'),
        period('caution', '22:00:01', '23:59:59'),
      ],
    });
  });

  it('returns no digest without original periods', () => {
    expect(dailyCalendarSummary(day())).toBeNull();
  });

  it.each([
    ['09:00', '09:00'],
    ['10:00', '09:00'],
    ['24:00', '09:00'],
    ['24:01', '24:00'],
    ['09:60', '10:00'],
    ['09:30:60', '10:00'],
    ['9:00', '10:00'],
    ['garbage', '10:00'],
    ['09:00', '25:00'],
  ])('discards invalid or empty interval %s–%s', (startTime, endTime) => {
    expect(
      dailyCalendarSummary(day(period('supportive', startTime, endTime))),
    ).toBeNull();
  });
});
