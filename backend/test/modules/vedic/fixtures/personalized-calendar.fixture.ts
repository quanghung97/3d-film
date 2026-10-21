import type {
  PersonalizedCalendarDay,
  PersonalizedCalendarResponse,
  PersonalCalendarPeriod,
} from 'public-vedic-sdk';
import type { PersonalizedCalendarDayDto } from '@/modules/vedic/dto/personalized-calendar.dto';

type Assert<T extends true> = T;
type Equal<A, B> =
  (<T>() => T extends A ? 1 : 2) extends <T>() => T extends B ? 1 : 2
    ? true
    : false;

/** Typechecked by `tsc --noEmit`; response days must expose the SDK contract exactly. */
export type CalendarDayDtoContract = Assert<
  Equal<PersonalizedCalendarDayDto, PersonalizedCalendarDay>
>;

export function personalizedCalendarFixture(
  mode: 'vedic' | 'western' = 'vedic',
): PersonalizedCalendarResponse {
  const mansion = {
    nakshatra: mode === 'vedic' ? 'Rohini' : '',
    nakshatraLord: mode === 'vedic' ? 'Moon' : '',
    lunarMansion: mode === 'western' ? 'The Red One' : '',
    mansionLord: mode === 'western' ? 'Moon' : '',
  };
  const periods: PersonalCalendarPeriod[] = [
    {
      tag: 'caution',
      startTime: '00:00:00',
      endTime: '07:13:29',
      moonSign: 'Aries',
      ...mansion,
      personal: {
        taraBala: { taraName: 'Janma', nature: 'neutral' },
        chandraBala: { houseFromNatalMoon: 12, favorable: false },
        supportive: ['The mansion is neutral'],
        cautions: [],
        explanation: 'The Moon is in house 12 from the natal Moon.',
      },
    },
    {
      tag: 'supportive',
      startTime: '07:13:29',
      endTime: '13:47:08',
      moonSign: 'Taurus',
      ...mansion,
      personal: {
        taraBala: { taraName: 'Mitra', nature: 'favorable' },
        chandraBala: { houseFromNatalMoon: 1, favorable: true },
        supportive: ['Favorable mansion compatibility', 'Favorable Moon house'],
        cautions: [],
        explanation: 'Both personal factors are favorable.',
      },
    },
    {
      tag: 'supportive',
      startTime: '13:47:08',
      endTime: '20:11:53',
      moonSign: 'Taurus',
      ...mansion,
      personal: {
        taraBala: { taraName: 'Janma', nature: 'neutral' },
        chandraBala: { houseFromNatalMoon: 1, favorable: true },
        supportive: ['Favorable Moon house'],
        cautions: [],
        explanation:
          'The mansion changed while the Moon house stayed favorable.',
      },
    },
    {
      tag: 'caution',
      startTime: '20:11:53',
      endTime: '24:00:00',
      moonSign: 'Taurus',
      ...mansion,
      personal: {
        taraBala: { taraName: 'Vipat', nature: 'unfavorable' },
        chandraBala: { houseFromNatalMoon: 1, favorable: true },
        supportive: ['Favorable Moon house'],
        cautions: ['Unfavorable mansion compatibility'],
        explanation: 'Mansion compatibility requires caution.',
      },
    },
  ];

  return {
    days: [
      {
        date: '2026-08-01',
        panchanga: {
          tithiName: 'Shukla Panchami',
          tithiIndex: 5,
          vara: 'Saturday',
          ...mansion,
          yoga: 'Siddhi',
          karana: 'Bava',
        },
        dayTags: [
          {
            tag: 'caution',
            startTime: '00:00:00',
            endTime: '07:13:29',
            startAt: '2026-08-01T00:00:00+07:00',
            endAt: '2026-08-01T07:13:29+07:00',
          },
          {
            tag: 'supportive',
            startTime: '07:13:29',
            endTime: '20:11:53',
            startAt: '2026-08-01T07:13:29+07:00',
            endAt: '2026-08-01T20:11:53+07:00',
          },
          {
            tag: 'caution',
            startTime: '20:11:53',
            endTime: '24:00:00',
            startAt: '2026-08-01T20:11:53+07:00',
            endAt: '2026-08-02T00:00:00+07:00',
          },
        ],
        personalPeriods: periods,
        transits: [
          'Sun',
          'Moon',
          'Mercury',
          'Venus',
          'Mars',
          'Jupiter',
          'Saturn',
          'Rahu',
          'Ketu',
        ].map((planet) => ({
          planet,
          sign: 'Taurus',
          degree: '12°30′',
          ...mansion,
          houseFromLagna: 2,
          houseType: 'Other',
          retrograde: false,
        })),
        natalActivations: [
          {
            transitPlanet: 'Saturn',
            targetHouse: 1,
            targetPlanet: '',
            targetIsLagna: true,
            aspectStrength: 'strong',
          },
        ],
        transitAspects: [
          {
            planetA: 'Saturn',
            planetB: 'Jupiter',
            phase: 'exact',
            orb: 0.25,
            strength: 'strong',
          },
        ],
        dasha: {
          mahadashaLord: 'Jupiter',
          antardashaLord: 'Saturn',
          pratyantardashaLord: 'Mercury',
        },
      },
    ],
  };
}
