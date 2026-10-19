import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';

part 'personalized_calendar_request.freezed.dart';
part 'personalized_calendar_request.g.dart';

/// JSON body for `POST /vedic/personalized-calendar`
/// (`backend/src/modules/vedic/dto/personalized-calendar.dto.ts`). The server
/// resolves the reader's chart from the session.
@freezed
abstract class PersonalizedCalendarRequest with _$PersonalizedCalendarRequest {
  const factory PersonalizedCalendarRequest({
    /// First day of the range, inclusive, under `from` as `yyyy-MM-dd`.
    required String from,

    /// Last day of the range, inclusive, under `to` as `yyyy-MM-dd`.
    required String to,

    /// The astrology vocabulary under `mode`: `"vedic"` or `"western"`.
    required AstrologyMode mode,

    /// The app language the reader chose, under `language`, e.g. `"vi"`.
    required String language,

    /// The reader's effective IANA timezone under `currentTimezone`; omitted
    /// from the body when unknown so the backend falls back to birth time.
    @JsonKey(includeIfNull: false) String? currentTimezone,
  }) = _PersonalizedCalendarRequest;

  factory PersonalizedCalendarRequest.fromJson(Map<String, dynamic> json) =>
      _$PersonalizedCalendarRequestFromJson(json);
}
