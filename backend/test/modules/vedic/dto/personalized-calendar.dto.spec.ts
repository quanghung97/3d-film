// @ts-nocheck
import { PersonalizedCalendarResponseDto } from '@/modules/vedic/dto/personalized-calendar.dto';
import { personalizedCalendarFixture } from '../fixtures/personalized-calendar.fixture';

describe('PersonalizedCalendarResponseDto.fromSdk', () => {
  it.each(['vedic', 'western'])(
    'preserves canonical %s summary groups and every raw period through JSON',
    (mode) => {
      const input = personalizedCalendarFixture(mode);
      const snapshot = structuredClone(input);
      const freeze = (value) => {
        if (value && typeof value === 'object') {
          Object.values(value).forEach(freeze);
          Object.freeze(value);
        }
      };
      freeze(input);

      const out = JSON.parse(
        JSON.stringify(PersonalizedCalendarResponseDto.fromSdk(input)),
      );

      expect(out).toEqual(snapshot);
      expect(input).toEqual(snapshot);
      const day = out.days[0];
      expect(day.dayTags).toHaveLength(3);
      expect(day.personalPeriods).toHaveLength(4);
      expect(day.dayTags.at(-1)).toEqual({
        tag: 'caution',
        startTime: '20:11:53',
        endTime: '24:00:00',
        startAt: '2026-08-01T20:11:53+07:00',
        endAt: '2026-08-02T00:00:00+07:00',
      });
      expect(day.personalPeriods[0].tag).toBe('caution');
      expect(day.personalPeriods[0].personal).toEqual({
        taraBala: { taraName: 'Janma', nature: 'neutral' },
        chandraBala: { houseFromNatalMoon: 12, favorable: false },
        supportive: ['The mansion is neutral'],
        cautions: [],
        explanation: 'The Moon is in house 12 from the natal Moon.',
      });
      expect(day).not.toHaveProperty('personal');
      expect(day).not.toHaveProperty('dayTag');
      expect(day).not.toHaveProperty('periods');
      expect(day.personalPeriods.every((period) => period.moonSign)).toBe(true);
      expect(
        day.personalPeriods.every((period) =>
          mode === 'vedic'
            ? period.nakshatra && period.nakshatraLord && !period.lunarMansion
            : period.lunarMansion && period.mansionLord && !period.nakshatra,
        ),
      ).toBe(true);
    },
  );

  it('handles an empty calendar response without a fallback day', () => {
    expect(PersonalizedCalendarResponseDto.fromSdk({ days: [] })).toEqual({
      days: [],
    });
  });
});
