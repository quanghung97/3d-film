// @ts-nocheck
import {
  PersonalizedCalendarResponseDto,
  classifyCalendarDayTag,
} from '@/modules/vedic/dto/personalized-calendar.dto';
import { CalendarDayTag } from '@/modules/vedic/enums';

const day = (supportive, cautions, extra = {}) => ({
  date: '2026-08-01',
  panchanga: { tithiName: 'X' },
  personal: {
    taraBala: { taraName: 'Janma', nature: 'neutral' },
    chandraBala: { houseFromNatalMoon: 1, favorable: true },
    supportive,
    cautions,
    explanation: 'e',
    ...extra,
  },
  transits: [],
  natalActivations: [],
  transitAspects: [],
  dasha: {},
});

const matrix = [
  [['a'], [], CalendarDayTag.SUPPORTIVE],
  [[], ['b'], CalendarDayTag.CAUTION],
  [['a'], ['b'], CalendarDayTag.NEUTRAL],
  [[], [], CalendarDayTag.NEUTRAL],
];

describe('PersonalizedCalendarResponseDto.fromSdk', () => {
  it.each(matrix)(
    'supportive %j + cautions %j => %s',
    (supportive, cautions, tag) => {
      const d = day(supportive, cautions);
      expect(classifyCalendarDayTag(d.personal)).toBe(tag);
      const out = PersonalizedCalendarResponseDto.fromSdk({ days: [d] });
      expect(out.days[0].personal.tag).toBe(tag);
    },
  );

  it.each([
    ['neutral', true, ['a'], [], CalendarDayTag.SUPPORTIVE],
    ['neutral', false, [], ['b'], CalendarDayTag.CAUTION],
    ['unfavorable', false, ['a'], [], CalendarDayTag.SUPPORTIVE],
    ['favorable', true, [], ['b'], CalendarDayTag.CAUTION],
    ['favorable', true, ['a'], ['b'], CalendarDayTag.NEUTRAL],
    ['unfavorable', false, [], [], CalendarDayTag.NEUTRAL],
  ])(
    'arrays override tara %s / chandra %s for %j / %j => %s',
    (nature, favorable, supportive, cautions, tag) => {
      const d = day(supportive, cautions, {
        taraBala: { taraName: 'Janma', nature },
        chandraBala: { houseFromNatalMoon: 1, favorable },
      });
      expect(classifyCalendarDayTag(d.personal)).toBe(tag);
      expect(
        PersonalizedCalendarResponseDto.fromSdk({ days: [d] }).days[0]
          .personal.tag,
      ).toBe(tag);
    },
  );

  it.each(matrix)(
    'classifies %j / %j without Tara/Chandra factors => %s',
    (supportive, cautions, tag) => {
      const d = day(supportive, cautions);
      delete d.personal.taraBala;
      delete d.personal.chandraBala;
      expect(classifyCalendarDayTag(d.personal)).toBe(tag);
      expect(
        PersonalizedCalendarResponseDto.fromSdk({ days: [d] }).days[0]
          .personal.tag,
      ).toBe(tag);
    },
  );

  it('ignores invalid Tara/Chandra factors when arrays are valid', () => {
    const d = day(['a'], [], {
      taraBala: { nature: 'unknown' },
      chandraBala: { favorable: 'false' },
    });
    expect(classifyCalendarDayTag(d.personal)).toBe(CalendarDayTag.SUPPORTIVE);
    expect(
      PersonalizedCalendarResponseDto.fromSdk({ days: [d] }).days[0].personal
        .tag,
    ).toBe(CalendarDayTag.SUPPORTIVE);
  });

  const invalid = {
    'missing personal': (d) => delete d.personal,
    'null personal': (d) => (d.personal = null),
    'missing both arrays': (d) => {
      delete d.personal.supportive;
      delete d.personal.cautions;
    },
    'missing supportive': (d) => delete d.personal.supportive,
    'missing cautions': (d) => delete d.personal.cautions,
    'null supportive': (d) => (d.personal.supportive = null),
    'null cautions': (d) => (d.personal.cautions = null),
    'string supportive': (d) => (d.personal.supportive = 'a'),
    'string cautions': (d) => (d.personal.cautions = 'b'),
    'object supportive': (d) => (d.personal.supportive = { length: 1 }),
    'object cautions': (d) => (d.personal.cautions = { length: 0 }),
    'numeric supportive': (d) => (d.personal.supportive = 1),
    'numeric cautions': (d) => (d.personal.cautions = 0),
    'boolean supportive': (d) => (d.personal.supportive = true),
    'boolean cautions': (d) => (d.personal.cautions = false),
  };
  it.each(Object.keys(invalid))('omits tag for %s', (name) => {
    const d = day(['a'], [], {
      taraBala: { taraName: 'Sampat', nature: 'favorable' },
      chandraBala: { houseFromNatalMoon: 3, favorable: true },
    });
    invalid[name](d);
    const snapshot = structuredClone(d);
    const out = PersonalizedCalendarResponseDto.fromSdk({ days: [d] });
    expect(out.days[0].personal?.tag).toBeUndefined();
    expect(out.days[0].personal ? 'tag' in out.days[0].personal : false).toBe(
      false,
    );
    expect(classifyCalendarDayTag(d.personal)).toBeUndefined();
    expect(out.days[0]).toEqual(snapshot);
    expect(d).toEqual(snapshot);
  });

  it.each([undefined, null, false, 0, 'personal', {}, []])(
    'does not classify invalid personal %j',
    (personal) => {
      expect(classifyCalendarDayTag(personal)).toBeUndefined();
    },
  );

  it('does not invent personal when absent', () => {
    const d = day(['a'], []);
    delete d.personal;
    const out = PersonalizedCalendarResponseDto.fromSdk({ days: [d] });
    expect('personal' in out.days[0]).toBe(false);
  });

  it('overrides an existing tag with the authoritative arrays', () => {
    const d = day(['a'], [], { tag: CalendarDayTag.CAUTION });
    const out = PersonalizedCalendarResponseDto.fromSdk({ days: [d] });
    expect(out.days[0].personal.tag).toBe(CalendarDayTag.SUPPORTIVE);
    expect(d.personal.tag).toBe(CalendarDayTag.CAUTION);
  });

  it('preserves every other field and does not mutate the SDK input', () => {
    const input = {
      days: matrix.map(([supportive, cautions]) =>
        day(supportive, cautions, { futureSdkField: { facts: ['keep'] } }),
      ),
    };
    const snapshot = structuredClone(input);
    const freeze = (value) => {
      if (value && typeof value === 'object') {
        Object.values(value).forEach(freeze);
        Object.freeze(value);
      }
    };
    freeze(input);

    const out = PersonalizedCalendarResponseDto.fromSdk(input);
    expect(input).toEqual(snapshot);
    expect(out.days).not.toBe(input.days);
    out.days.forEach((d, i) => {
      expect(d).not.toBe(input.days[i]);
      expect(d.personal).not.toBe(input.days[i].personal);
      const { tag, ...personal } = d.personal;
      expect(tag).toBe(matrix[i][2]);
      expect(personal).toEqual(snapshot.days[i].personal);
      expect(d.personal.supportive).toBe(input.days[i].personal.supportive);
      expect(d.personal.cautions).toBe(input.days[i].personal.cautions);
      expect({ ...d, personal: undefined }).toEqual({
        ...snapshot.days[i],
        personal: undefined,
      });
    });
  });

  it('handles empty days', () => {
    expect(PersonalizedCalendarResponseDto.fromSdk({ days: [] }).days).toEqual(
      [],
    );
  });
});
