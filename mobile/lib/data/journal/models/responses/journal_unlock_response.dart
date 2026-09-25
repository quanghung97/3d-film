import 'package:freezed_annotation/freezed_annotation.dart';

part 'journal_unlock_response.freezed.dart';
part 'journal_unlock_response.g.dart';

/// Response body for `POST /journal/unlock` on success.
@freezed
abstract class JournalUnlockResponse with _$JournalUnlockResponse {
  const factory JournalUnlockResponse({
    /// Always `true` on a 200 response under `unlocked`; a wrong PIN or a
    /// locked journal never reaches this shape.
    required bool unlocked,

    /// Opaque UUID for the newly granted journal lease; optional for older servers.
    String? leaseId,
  }) = _JournalUnlockResponse;

  factory JournalUnlockResponse.fromJson(Map<String, dynamic> json) =>
      _$JournalUnlockResponseFromJson(json);
}
