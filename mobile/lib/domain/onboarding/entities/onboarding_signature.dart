import 'package:freezed_annotation/freezed_annotation.dart';

part 'onboarding_signature.freezed.dart';

/// One transient personalised reading produced when onboarding completes.
///
/// It is shown once after the final consent checkpoint and is never persisted
/// with the authenticated session.
@freezed
abstract class OnboardingSignature with _$OnboardingSignature {
  const factory OnboardingSignature({
    /// Stable backend identifier of the signature.
    required String id,

    /// Markdown reading (a heading plus Strengths and Challenges bullets) or
    /// legacy plain text. Never truncated or rewritten.
    required String insight,

    /// Plain-text follow-up question, at most 500 characters.
    required String question,
  }) = _OnboardingSignature;
}
