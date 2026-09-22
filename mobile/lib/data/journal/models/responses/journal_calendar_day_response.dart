import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';

part 'journal_calendar_day_response.freezed.dart';
part 'journal_calendar_day_response.g.dart';

/// Wire shape of the backend's `CalendarDayDto`
/// (`backend/src/modules/journal/dto/calendar-day.dto.ts`), returned by
/// `GET /journal/calendar`.
@freezed
abstract class JournalCalendarDayResponse with _$JournalCalendarDayResponse {
  const factory JournalCalendarDayResponse({
    /// Date-only, `YYYY-MM-DD`, under `day`.
    required String day,

    /// Whether at least one entry exists for [day], under `hasJournal`.
    required bool hasJournal,

    /// Whether a life event falls on [day], under `hasEvent`. Defaults to
    /// false when absent so an older backend still parses.
    @Default(false) bool hasEvent,
  }) = _JournalCalendarDayResponse;

  factory JournalCalendarDayResponse.fromJson(Map<String, dynamic> json) =>
      _$JournalCalendarDayResponseFromJson(json);
}

extension JournalCalendarDayResponseMapping on JournalCalendarDayResponse {
  /// Converts the transport day marker into the domain calendar day.
  JournalCalendarDay toEntity() =>
      JournalCalendarDay(day: day, hasJournal: hasJournal, hasEvent: hasEvent);
}
