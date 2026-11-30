import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:astara/data/calendar/models/responses/personalized_calendar_transit_response.dart';
import 'package:astara/domain/calendar/entities/calendar_day_summary.dart';
import 'package:astara/shared/enums/astrology_tag.dart';
import 'package:astara/shared/extensions/datetime_extensions.dart';

part 'personalized_calendar_response.freezed.dart';
part 'personalized_calendar_response.g.dart';

/// Calendar timeline fields consumed from `POST /vedic/personalized-calendar`.
@freezed
abstract class PersonalizedCalendarResponse
    with _$PersonalizedCalendarResponse {
  @JsonSerializable(explicitToJson: true)
  const factory PersonalizedCalendarResponse({
    /// Requested range's days under `days`, in response order.
    required List<PersonalizedCalendarDayResponse> days,
  }) = _PersonalizedCalendarResponse;

  factory PersonalizedCalendarResponse.fromJson(Map<String, dynamic> json) =>
      _$PersonalizedCalendarResponseFromJson(json);
}

@freezed
abstract class PersonalizedCalendarDayResponse
    with _$PersonalizedCalendarDayResponse {
  @JsonSerializable(explicitToJson: true)
  const factory PersonalizedCalendarDayResponse({
    /// Calendar day under `date` as yyyy-MM-dd.
    required String date,

    /// Required one to three chronological representative phases under `dayTags`.
    required List<CalendarDayTagPeriodResponse> dayTags,

    /// Every original personal interval under `personalPeriods`.
    required List<PersonalCalendarPeriodResponse> personalPeriods,

    /// Planet positions calculated at this local date's midnight under `transits`.
    @Default(<PersonalizedCalendarTransitResponse>[])
    List<PersonalizedCalendarTransitResponse> transits,
  }) = _PersonalizedCalendarDayResponse;

  factory PersonalizedCalendarDayResponse.fromJson(Map<String, dynamic> json) =>
      _$PersonalizedCalendarDayResponseFromJson(json);
}

@freezed
abstract class CalendarDayTagPeriodResponse
    with _$CalendarDayTagPeriodResponse {
  const factory CalendarDayTagPeriodResponse({
    /// Canonical required `tag`: supportive, neutral or caution.
    required AstrologyTag tag,

    /// Inclusive local `startTime`, HH:mm:ss.
    required String startTime,

    /// Exclusive local `endTime`, HH:mm:ss; final phase ends at 24:00:00.
    required String endTime,

    /// Inclusive offset-bearing ISO `startAt`, retained verbatim.
    required String startAt,

    /// Exclusive offset-bearing ISO `endAt`, retained verbatim.
    required String endAt,
  }) = _CalendarDayTagPeriodResponse;

  factory CalendarDayTagPeriodResponse.fromJson(Map<String, dynamic> json) =>
      _$CalendarDayTagPeriodResponseFromJson(json);
}

@freezed
abstract class PersonalCalendarPeriodResponse
    with _$PersonalCalendarPeriodResponse {
  @JsonSerializable(explicitToJson: true)
  const factory PersonalCalendarPeriodResponse({
    /// Canonical required `tag`, independent of translated reason counts.
    required AstrologyTag tag,

    /// Inclusive local `startTime`, HH:mm:ss.
    required String startTime,

    /// Exclusive local `endTime`, HH:mm:ss; final interval ends at 24:00:00.
    required String endTime,

    /// Canonical zodiac sign under `moonSign`.
    required String moonSign,

    /// Vedic `nakshatra`; empty in Western mode.
    required String nakshatra,

    /// Vedic `nakshatraLord`; empty in Western mode.
    required String nakshatraLord,

    /// Western `lunarMansion`; empty in Vedic mode.
    required String lunarMansion,

    /// Western `mansionLord`; empty in Vedic mode.
    required String mansionLord,

    /// Complete factors and localized guidance under `personal`.
    required CalendarPersonalFactorsResponse personal,
  }) = _PersonalCalendarPeriodResponse;

  factory PersonalCalendarPeriodResponse.fromJson(Map<String, dynamic> json) =>
      _$PersonalCalendarPeriodResponseFromJson(json);
}

@freezed
abstract class CalendarPersonalFactorsResponse
    with _$CalendarPersonalFactorsResponse {
  @JsonSerializable(explicitToJson: true)
  const factory CalendarPersonalFactorsResponse({
    /// Required Tara Bala under `taraBala`.
    required CalendarTaraBalaResponse taraBala,

    /// Required Chandra Bala under `chandraBala`.
    required CalendarChandraBalaResponse chandraBala,

    /// Every localized supportive reason under `supportive`, preserving repeats.
    required List<String> supportive,

    /// Every localized cautionary reason under `cautions`, preserving repeats.
    required List<String> cautions,

    /// Complete localized guidance under `explanation`.
    required String explanation,
  }) = _CalendarPersonalFactorsResponse;

  factory CalendarPersonalFactorsResponse.fromJson(Map<String, dynamic> json) =>
      _$CalendarPersonalFactorsResponseFromJson(json);
}

@freezed
abstract class CalendarTaraBalaResponse with _$CalendarTaraBalaResponse {
  const factory CalendarTaraBalaResponse({
    /// Canonical Tara name under `taraName`.
    required String taraName,

    /// Required `nature`: favorable, unfavorable or neutral.
    required TaraNature nature,
  }) = _CalendarTaraBalaResponse;

  factory CalendarTaraBalaResponse.fromJson(Map<String, dynamic> json) =>
      _$CalendarTaraBalaResponseFromJson(json);
}

@freezed
abstract class CalendarChandraBalaResponse with _$CalendarChandraBalaResponse {
  const factory CalendarChandraBalaResponse({
    /// Transit Moon's whole-sign house from natal Moon, under `houseFromNatalMoon`.
    required int houseFromNatalMoon,

    /// Canonical favorable flag under `favorable`.
    required bool favorable,
  }) = _CalendarChandraBalaResponse;

  factory CalendarChandraBalaResponse.fromJson(Map<String, dynamic> json) =>
      _$CalendarChandraBalaResponseFromJson(json);
}

extension PersonalizedCalendarResponseMapping on PersonalizedCalendarResponse {
  /// Preserves the days and all their intervals in response order.
  List<CalendarDaySummary> toEntities() =>
      days.map((day) => day.toEntity()).toList(growable: false);
}

extension PersonalizedCalendarDayResponseMapping
    on PersonalizedCalendarDayResponse {
  CalendarDaySummary toEntity() => CalendarDaySummary(
    date: _parseDateOnly(date),
    dayTags: List.unmodifiable(dayTags.map((phase) => phase.toEntity())),
    personalPeriods: List.unmodifiable(
      personalPeriods.map((period) => period.toEntity()),
    ),
  );
}

extension CalendarDayTagPeriodResponseMapping on CalendarDayTagPeriodResponse {
  CalendarDayTagPeriod toEntity() => CalendarDayTagPeriod(
    tag: tag,
    startTime: startTime,
    endTime: endTime,
    startAt: startAt,
    endAt: endAt,
  );
}

extension PersonalCalendarPeriodResponseMapping
    on PersonalCalendarPeriodResponse {
  PersonalCalendarPeriod toEntity() => PersonalCalendarPeriod(
    tag: tag,
    startTime: startTime,
    endTime: endTime,
    moonSign: moonSign,
    nakshatra: nakshatra,
    nakshatraLord: nakshatraLord,
    lunarMansion: lunarMansion,
    mansionLord: mansionLord,
    personal: personal.toEntity(),
  );
}

extension CalendarPersonalFactorsResponseMapping
    on CalendarPersonalFactorsResponse {
  CalendarPersonalFactors toEntity() => CalendarPersonalFactors(
    taraBala: taraBala.toEntity(),
    chandraBala: chandraBala.toEntity(),
    supportive: List.unmodifiable(supportive),
    cautions: List.unmodifiable(cautions),
    explanation: explanation,
  );
}

extension CalendarTaraBalaResponseMapping on CalendarTaraBalaResponse {
  CalendarTaraBala toEntity() =>
      CalendarTaraBala(taraName: taraName, nature: nature);
}

extension CalendarChandraBalaResponseMapping on CalendarChandraBalaResponse {
  CalendarChandraBala toEntity() => CalendarChandraBala(
    houseFromNatalMoon: houseFromNatalMoon,
    favorable: favorable,
  );
}

final _dateOnly = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Strict yyyy-MM-dd: rejects timestamps and normalized invalid dates.
DateTime _parseDateOnly(String value) {
  if (_dateOnly.hasMatch(value)) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null && parsed.toYYYYMMDD() == value) return parsed;
  }
  throw FormatException('Invalid yyyy-MM-dd date: $value');
}
