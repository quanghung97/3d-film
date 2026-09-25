import 'package:freezed_annotation/freezed_annotation.dart';

part 'journal_keepalive_response.freezed.dart';
part 'journal_keepalive_response.g.dart';

/// Response body for POST /journal/keepalive.
@freezed
abstract class JournalKeepaliveResponse with _$JournalKeepaliveResponse {
  const factory JournalKeepaliveResponse({
    /// Server's new sliding lease deadline in ISO-8601 form.
    required DateTime unlockedUntil,
  }) = _JournalKeepaliveResponse;

  factory JournalKeepaliveResponse.fromJson(Map<String, dynamic> json) =>
      _$JournalKeepaliveResponseFromJson(json);
}
