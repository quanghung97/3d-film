// @ts-nocheck
import {
  PersonalizedCalendarResponseDto,
  classifyCalendarDayTag,
} from '@/modules/vedic/dto/personalized-calendar.dto';
import { CalendarDayTag } from '@/modules/vedic/enums';

const day = (nature, favorable, extra = {}) => ({
  date: '2026-08-01',
  panchanga: { tithiName: 'X' },
  personal: {
    taraBala: { taraName: 'Janma', nature },
    chandraBala: { houseFromNatalMoon: 1, favorable },
    supportive: ['a'],
    cautions: ['b'],
    explanation: 'e',
    ...extra,
  },
  transits: [],
  natalActivations: [],
  transitAspects: [],
  dasha: {},
});

describe('PersonalizedCalendarResponseDto.fromSdk', () => {
  const S = CalendarDayTag.SUPPORTIVE;
  const C = CalendarDayTag.CAUTION;
  const N = CalendarDayTag.NEUTRAL;
  const matrix = [
    ['favorable', true, S],
    ['favorable', false, N],
    ['neutral', true, N],
    ['neutral', false, N],
    ['unfavorable', true, N],
    ['unfavorable', false, C],
  ];

  it.each(matrix)('tara %s + chandra %s => %s', (nature, fav, tag) => {
    expect(classifyCalendarDayTag(day(nature, fav).personal)).toBe(tag);
    const out = PersonalizedCalendarResponseDto.fromSdk({
      days: [day(nature, fav)],
    });
    expect(out.days[0].personal.tag).toBe(tag);
  });

  const invalid = {
    'missing personal': (d) => delete d.personal,
    'missing taraBala': (d) => delete d.personal.taraBala,
    'missing chandraBala': (d) => delete d.personal.chandraBala,
    'unrecognized nature': (d) => (d.personal.taraBala.nature = 'great'),
    'non-string nature': (d) => (d.personal.taraBala.nature = 1),
    'missing nature': (d) => delete d.personal.taraBala.nature,
    'missing favorable': (d) => delete d.personal.chandraBala.favorable,
    'string favorable': (d) => (d.personal.chandraBala.favorable = 'true'),
    'numeric favorable': (d) => (d.personal.chandraBala.favorable = 0),
    'null favorable': (d) => (d.personal.chandraBala.favorable = null),
  };
  it.each(Object.keys(invalid))('omits tag for %s', (name) => {
    const d = day('favorable', true);
    invalid[name](d);
    const out = PersonalizedCalendarResponseDto.fromSdk({ days: [d] });
    expect(out.days[0].personal?.tag).toBeUndefined();
    expect(out.days[0].personal ? 'tag' in out.days[0].personal : false).toBe(
      false,
    );
    expect(classifyCalendarDayTag(d.personal)).toBeUndefined();
  });

  it('does not invent personal when absent', () => {
    const d = day('favorable', true);
    delete d.personal;
    const out = PersonalizedCalendarResponseDto.fromSdk({ days: [d] });
    expect('personal' in out.days[0]).toBe(false);
  });

  it('preserves every other field and does not mutate the SDK input', () => {
    const input = { days: [day('favorable', true), day('unfavorable', false)] };
    const snapshot = JSON.parse(JSON.stringify(input));
    const out = PersonalizedCalendarResponseDto.fromSdk(input);
    expect(input).toEqual(snapshot);
    expect(out.days).not.toBe(input.days);
    expect(out.days[0]).not.toBe(input.days[0]);
    expect(out.days[0].personal).not.toBe(input.days[0].personal);
    const { tag, ...personal } = out.days[0].personal;
    expect(personal).toEqual(snapshot.days[0].personal);
    expect({ ...out.days[0], personal: undefined }).toEqual({
      ...snapshot.days[0],
      personal: undefined,
    });
  });

  it('handles empty days', () => {
    expect(PersonalizedCalendarResponseDto.fromSdk({ days: [] }).days).toEqual(
      [],
    );
  });
});
