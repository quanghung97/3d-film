import 'package:freezed_annotation/freezed_annotation.dart';

part 'journal_pin_reset_response.freezed.dart';
part 'journal_pin_reset_response.g.dart';

/// Response body for `POST /journal/pin/reset` on success.
@freezed
abstract class JournalPinResetResponse with _$JournalPinResetResponse {
  const factory JournalPinResetResponse({
    /// Always `true` on a 200 response under `reset`; a locked journal
    /// never reaches this shape (the envelope's `success` is false instead).
    required bool reset,

    /// Opaque UUID for the newly granted journal lease; optional for older servers.
    String? leaseId,
  }) = _JournalPinResetResponse;

  factory JournalPinResetResponse.fromJson(Map<String, dynamic> json) =>
      _$JournalPinResetResponseFromJson(json);
}
