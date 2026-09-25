import 'package:freezed_annotation/freezed_annotation.dart';

part 'journal_ai_optin_response.freezed.dart';
part 'journal_ai_optin_response.g.dart';

/// Response body for `PATCH /journal/ai-optin` on success.
@freezed
abstract class JournalAiOptinResponse with _$JournalAiOptinResponse {
  const factory JournalAiOptinResponse({
    /// The user's new AI journal read opt-in value under `journalAiOptin`
    /// (the endpoint flips the stored value; this is the value after the
    /// flip, not an echo of the request).
    required bool journalAiOptin,
  }) = _JournalAiOptinResponse;

  factory JournalAiOptinResponse.fromJson(Map<String, dynamic> json) =>
      _$JournalAiOptinResponseFromJson(json);
}
