import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/calendar/entities/calendar_day_summary.dart';
import 'package:lifelight/shared/enums/astrology_tag.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

part 'personalized_calendar_response.freezed.dart';
part 'personalized_calendar_response.g.dart';

/// Wire shape of `POST /vedic/personalized-calendar`. Only the fields the
/// month overview reads are modelled; the rest of each day is ignored.
@freezed
abstract class PersonalizedCalendarResponse
    with _$PersonalizedCalendarResponse {
  const factory PersonalizedCalendarResponse({
    /// The requested range's days under `days`; absent days are simply absent.
    @Default(<PersonalizedCalendarDayResponse>[])
    List<PersonalizedCalendarDayResponse> days,
  }) = _PersonalizedCalendarResponse;

  factory PersonalizedCalendarResponse.fromJson(Map<String, dynamic> json) =>
      _$PersonalizedCalendarResponseFromJson(json);
}

/// Wire shape of one `PersonalizedCalendarDay`.
@freezed
abstract class PersonalizedCalendarDayResponse
    with _$PersonalizedCalendarDayResponse {
  const factory PersonalizedCalendarDayResponse({
    /// The day under `date` as `yyyy-MM-dd`.
    required String date,

    /// The reader-specific part of the day under `personal`; null or absent
    /// when the engine had no personal factors.
    PersonalizedCalendarPersonalResponse? personal,
  }) = _PersonalizedCalendarDayResponse;

  factory PersonalizedCalendarDayResponse.fromJson(Map<String, dynamic> json) =>
      _$PersonalizedCalendarDayResponseFromJson(json);
}

/// Wire shape of a day's `personal` block.
@freezed
abstract class PersonalizedCalendarPersonalResponse
    with _$PersonalizedCalendarPersonalResponse {
  const factory PersonalizedCalendarPersonalResponse({
    /// Optional server reading, used only when guidance arrays are unavailable.
    /// Known `tag` values are `supportive`, `neutral` and `caution`.
    @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
    AstrologyTag? tag,

    /// Favorable signals under `supportive`; an empty list means no signals.
    /// Null or absent means the server did not supply this guidance array.
    List<String>? supportive,

    /// Cautionary signals under `cautions`; an empty list means no signals.
    /// Null or absent means the server did not supply this guidance array.
    List<String>? cautions,
  }) = _PersonalizedCalendarPersonalResponse;

  factory PersonalizedCalendarPersonalResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$PersonalizedCalendarPersonalResponseFromJson(json);
}

extension PersonalizedCalendarPersonalMapping
    on PersonalizedCalendarPersonalResponse {
  AstrologyTag? get resolvedTag {
    final support = supportive;
    final caution = cautions;
    if (support == null || caution == null) return tag;
    if (support.isNotEmpty && caution.isEmpty) return AstrologyTag.supportive;
    if (support.isEmpty && caution.isNotEmpty) return AstrologyTag.caution;
    return AstrologyTag.neutral;
  }
}

extension PersonalizedCalendarResponseMapping on PersonalizedCalendarResponse {
  /// The days as date-only summaries, in the order the server sent them.
  List<CalendarDaySummary> toEntities() =>
      days.map((day) => day.toEntity()).toList(growable: false);
}

extension PersonalizedCalendarDayResponseMapping
    on PersonalizedCalendarDayResponse {
  /// Throws [FormatException] unless `date` is a real `yyyy-MM-dd` day.
  CalendarDaySummary toEntity() => CalendarDaySummary(
    date: _parseDateOnly(date),
    tag: personal?.resolvedTag,
  );
}

final _dateOnly = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Strict `yyyy-MM-dd`: rejects timestamps and days that [DateTime] would
/// roll over (`2026-02-31` becoming March 3).
DateTime _parseDateOnly(String value) {
  if (_dateOnly.hasMatch(value)) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null && parsed.toYYYYMMDD() == value) return parsed;
  }
  throw FormatException('Invalid yyyy-MM-dd date: $value');
}
