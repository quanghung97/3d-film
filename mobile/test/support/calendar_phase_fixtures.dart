import 'package:lifelight/domain/calendar/entities/calendar_day_summary.dart';
import 'package:lifelight/shared/enums/astrology_tag.dart';

CalendarDaySummary calendarDayFixture({
  required DateTime date,
  AstrologyTag? tag,
  List<CalendarDayTagPeriod>? phases,
  List<PersonalCalendarPeriod> periods = const [],
}) => CalendarDaySummary(
  date: date,
  dayTags:
      phases ??
      [
        if (tag != null)
          CalendarDayTagPeriod(
            tag: tag,
            startTime: '00:00:00',
            endTime: '24:00:00',
            startAt:
                '${date.toIso8601String().substring(0, 10)}T00:00:00+07:00',
            endAt:
                '${date.add(const Duration(days: 1)).toIso8601String().substring(0, 10)}T00:00:00+07:00',
          ),
      ],
  personalPeriods: periods,
);

const calendarPersonalFixture = PersonalCalendarPeriod(
  tag: AstrologyTag.supportive,
  startTime: '00:00:00',
  endTime: '24:00:00',
  moonSign: 'Aries',
  nakshatra: 'Ashwini',
  nakshatraLord: 'Ketu',
  lunarMansion: '',
  mansionLord: '',
  personal: CalendarPersonalFactors(
    taraBala: CalendarTaraBala(taraName: 'Janma', nature: TaraNature.neutral),
    chandraBala: CalendarChandraBala(houseFromNatalMoon: 0, favorable: false),
    supportive: ['First support', 'Second support'],
    cautions: ['Uncompressed caution'],
    explanation: 'Original explanation',
  ),
);

CalendarDaySummary calendarMultiPhaseFixture(DateTime date) {
  final stamp = date.toIso8601String().substring(0, 10);
  final next = date
      .add(const Duration(days: 1))
      .toIso8601String()
      .substring(0, 10);
  return calendarDayFixture(
    date: date,
    phases: [
      for (final (start, end, tag) in [
        ('00:00:00', '08:00:00', AstrologyTag.supportive),
        ('08:00:00', '16:00:00', AstrologyTag.caution),
        ('16:00:00', '24:00:00', AstrologyTag.supportive),
      ])
        CalendarDayTagPeriod(
          tag: tag,
          startTime: start,
          endTime: end,
          startAt: '${stamp}T$start+07:00',
          endAt: end == '24:00:00'
              ? '${next}T00:00:00+07:00'
              : '${stamp}T$end+07:00',
        ),
    ],
    periods: [
      for (final (start, end, tag) in [
        ('00:00:00', '06:00:00', AstrologyTag.supportive),
        ('06:00:00', '12:00:00', AstrologyTag.caution),
        ('12:00:00', '18:00:00', AstrologyTag.neutral),
        ('18:00:00', '24:00:00', AstrologyTag.supportive),
      ])
        PersonalCalendarPeriod(
          tag: tag,
          startTime: start,
          endTime: end,
          moonSign: calendarPersonalFixture.moonSign,
          nakshatra: calendarPersonalFixture.nakshatra,
          nakshatraLord: calendarPersonalFixture.nakshatraLord,
          lunarMansion: '',
          mansionLord: '',
          personal: calendarPersonalFixture.personal,
        ),
    ],
  );
}
