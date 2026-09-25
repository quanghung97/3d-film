import 'package:freezed_annotation/freezed_annotation.dart';

part 'journal_pin_change_response.freezed.dart';
part 'journal_pin_change_response.g.dart';

/// Response body for `PATCH /journal/pin` on success.
@freezed
abstract class JournalPinChangeResponse with _$JournalPinChangeResponse {
  const factory JournalPinChangeResponse({
    /// Always `true` on a 200 response under `changed`; a wrong current PIN or
    /// a locked journal never reaches this shape (the envelope's `success` is
    /// false instead).
    required bool changed,
  }) = _JournalPinChangeResponse;

  factory JournalPinChangeResponse.fromJson(Map<String, dynamic> json) =>
      _$JournalPinChangeResponseFromJson(json);
}
