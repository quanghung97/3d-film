import 'package:freezed_annotation/freezed_annotation.dart';

part 'set_ai_optin_request.freezed.dart';
part 'set_ai_optin_request.g.dart';

/// JSON body for `PATCH /journal/ai-optin` — REQ-JOUR-003.
///
/// Carries the desired state rather than asking the server to flip whatever it
/// holds, so the request is idempotent and a retry (or a second device) cannot
/// land consent on the opposite of what the user chose.
@freezed
abstract class SetAiOptinRequest with _$SetAiOptinRequest {
  const factory SetAiOptinRequest({
    /// Whether The Priest may read journal entries for context, under
    /// `enabled`. Required — the backend rejects an absent value with 400
    /// rather than treating it as a no-op.
    required bool enabled,
  }) = _SetAiOptinRequest;

  factory SetAiOptinRequest.fromJson(Map<String, dynamic> json) =>
      _$SetAiOptinRequestFromJson(json);
}
