import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/calendar/entities/muhurta_purpose.dart';

part 'muhurta_request.freezed.dart';
part 'muhurta_request.g.dart';

/// JSON body for `POST /vedic/muhurta`
/// (`backend/src/modules/vedic/dto/muhurta.dto.ts`). The server resolves the
/// reader's chart from the session, so no birth data travels.
@freezed
abstract class MuhurtaRequest with _$MuhurtaRequest {
  const factory MuhurtaRequest({
    /// The day to plan under `date`, as `yyyy-MM-dd`.
    required String date,

    /// The engine purpose key under `purpose`, e.g. `"Contract"`.
    required MuhurtaPurpose purpose,

    /// The astrology vocabulary under `mode`: `"vedic"` or `"western"`.
    required AstrologyMode mode,

    /// The reader's app language under `language`, e.g. `"vi"`; the backend
    /// defaults to `"vi"` without it.
    required String language,

    /// Where the reader is now, not their birthplace, under
    /// `currentLatitude`, in decimal degrees. Required by the engine.
    required double currentLatitude,

    /// Where the reader is now under `currentLongitude`, in decimal degrees.
    required double currentLongitude,

    /// The reader's current IANA timezone under `currentTimezone`, e.g.
    /// `"Asia/Ho_Chi_Minh"`; the window times come back local to it. Always
    /// sent so the engine never silently falls back to the birth timezone.
    required String currentTimezone,
  }) = _MuhurtaRequest;

  factory MuhurtaRequest.fromJson(Map<String, dynamic> json) =>
      _$MuhurtaRequestFromJson(json);
}
