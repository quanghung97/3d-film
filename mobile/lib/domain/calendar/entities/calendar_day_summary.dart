import 'package:lifelight/shared/enums/astrology_tag.dart';
import 'package:lifelight/shared/enums/tara_nature.dart';
import 'package:meta/meta.dart';

export 'package:lifelight/shared/enums/tara_nature.dart';

/// The engine's ordered representative phases and complete personal intervals.
@immutable
final class CalendarDaySummary {
  const CalendarDaySummary({
    required this.date,
    required this.dayTags,
    required this.personalPeriods,
  });

  /// The calendar day at local midnight.
  final DateTime date;

  /// One to three chronological phases, including separated repeated tags.
  final List<CalendarDayTagPeriod> dayTags;

  /// Every original personal interval in response order.
  final List<PersonalCalendarPeriod> personalPeriods;

  @override
  bool operator ==(Object other) =>
      other is CalendarDaySummary &&
      other.date == date &&
      _sameList(other.dayTags, dayTags) &&
      _sameList(other.personalPeriods, personalPeriods);

  @override
  int get hashCode => Object.hash(
    date,
    Object.hashAll(dayTags),
    Object.hashAll(personalPeriods),
  );
}

/// One representative phase; ISO offsets remain intact across clock changes.
@immutable
final class CalendarDayTagPeriod {
  const CalendarDayTagPeriod({
    required this.tag,
    required this.startTime,
    required this.endTime,
    required this.startAt,
    required this.endAt,
  });

  /// Canonical engine classification, independent of translated reasons.
  final AstrologyTag tag;

  /// Inclusive local HH:mm:ss label.
  final String startTime;

  /// Exclusive local HH:mm:ss label; the last phase ends at 24:00:00.
  final String endTime;

  /// Inclusive ISO instant with the original timezone offset.
  final String startAt;

  /// Exclusive ISO instant with the original timezone offset.
  final String endAt;

  @override
  bool operator ==(Object other) =>
      other is CalendarDayTagPeriod &&
      (other.tag, other.startTime, other.endTime, other.startAt, other.endAt) ==
          (tag, startTime, endTime, startAt, endAt);

  @override
  int get hashCode => Object.hash(tag, startTime, endTime, startAt, endAt);
}

/// One uncompressed personal interval, retaining the mode-specific Moon facts.
@immutable
final class PersonalCalendarPeriod {
  const PersonalCalendarPeriod({
    required this.tag,
    required this.startTime,
    required this.endTime,
    required this.moonSign,
    required this.nakshatra,
    required this.nakshatraLord,
    required this.lunarMansion,
    required this.mansionLord,
    required this.personal,
  });

  /// Canonical classification supplied by the engine.
  final AstrologyTag tag;

  /// Inclusive local HH:mm:ss label.
  final String startTime;

  /// Exclusive local HH:mm:ss label, including 24:00:00 at the end of the day.
  final String endTime;

  /// Canonical zodiac sign of the Moon.
  final String moonSign;

  /// Vedic nakshatra; empty in Western mode.
  final String nakshatra;

  /// Vedic nakshatra lord; empty in Western mode.
  final String nakshatraLord;

  /// Western lunar mansion; empty in Vedic mode.
  final String lunarMansion;

  /// Western mansion lord; empty in Vedic mode.
  final String mansionLord;

  /// All original personal factors and guidance for this interval.
  final CalendarPersonalFactors personal;

  @override
  bool operator ==(Object other) =>
      other is PersonalCalendarPeriod &&
      (
            other.tag,
            other.startTime,
            other.endTime,
            other.moonSign,
            other.nakshatra,
            other.nakshatraLord,
            other.lunarMansion,
            other.mansionLord,
            other.personal,
          ) ==
          (
            tag,
            startTime,
            endTime,
            moonSign,
            nakshatra,
            nakshatraLord,
            lunarMansion,
            mansionLord,
            personal,
          );

  @override
  int get hashCode => Object.hash(
    tag,
    startTime,
    endTime,
    moonSign,
    nakshatra,
    nakshatraLord,
    lunarMansion,
    mansionLord,
    personal,
  );
}

/// Original personal factors and localized reasons, without local classification.
@immutable
final class CalendarPersonalFactors {
  const CalendarPersonalFactors({
    required this.taraBala,
    required this.chandraBala,
    required this.supportive,
    required this.cautions,
    required this.explanation,
  });

  /// Tara Bala for the interval.
  final CalendarTaraBala taraBala;

  /// Chandra Bala for the interval.
  final CalendarChandraBala chandraBala;

  /// Every supportive reason, in the engine's original order.
  final List<String> supportive;

  /// Every cautionary reason, in the engine's original order.
  final List<String> cautions;

  /// Complete localized explanation.
  final String explanation;

  @override
  bool operator ==(Object other) =>
      other is CalendarPersonalFactors &&
      other.taraBala == taraBala &&
      other.chandraBala == chandraBala &&
      other.explanation == explanation &&
      _sameList(other.supportive, supportive) &&
      _sameList(other.cautions, cautions);

  @override
  int get hashCode => Object.hash(
    taraBala,
    chandraBala,
    explanation,
    Object.hashAll(supportive),
    Object.hashAll(cautions),
  );
}

@immutable
final class CalendarTaraBala {
  const CalendarTaraBala({required this.taraName, required this.nature});

  /// Canonical Tara name.
  final String taraName;

  /// Canonical nature, consumed without deriving the period tag.
  final TaraNature nature;

  @override
  bool operator ==(Object other) =>
      other is CalendarTaraBala &&
      (other.taraName, other.nature) == (taraName, nature);

  @override
  int get hashCode => Object.hash(taraName, nature);
}

@immutable
final class CalendarChandraBala {
  const CalendarChandraBala({
    required this.houseFromNatalMoon,
    required this.favorable,
  });

  /// Transit Moon's house counted from the natal Moon.
  final int houseFromNatalMoon;

  /// Favorability supplied by the engine.
  final bool favorable;

  @override
  bool operator ==(Object other) =>
      other is CalendarChandraBala &&
      (other.houseFromNatalMoon, other.favorable) ==
          (houseFromNatalMoon, favorable);

  @override
  int get hashCode => Object.hash(houseFromNatalMoon, favorable);
}

bool _sameList<T>(List<T> first, List<T> second) {
  if (first.length != second.length) return false;
  for (var index = 0; index < first.length; index++) {
    if (first[index] != second[index]) return false;
  }
  return true;
}
