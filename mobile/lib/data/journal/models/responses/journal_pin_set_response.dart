import 'package:freezed_annotation/freezed_annotation.dart';

part 'journal_pin_set_response.freezed.dart';
part 'journal_pin_set_response.g.dart';

/// Response body for `POST /journal/pin` on success.
@freezed
abstract class JournalPinSetResponse with _$JournalPinSetResponse {
  const factory JournalPinSetResponse({
    /// Always `true` on a 200 response under `set`; a failed set never
    /// reaches this shape (the envelope's `success` is false instead).
    required bool set,

    /// Opaque UUID for the newly granted journal lease; optional for older servers.
    String? leaseId,
  }) = _JournalPinSetResponse;

  factory JournalPinSetResponse.fromJson(Map<String, dynamic> json) =>
      _$JournalPinSetResponseFromJson(json);
}
