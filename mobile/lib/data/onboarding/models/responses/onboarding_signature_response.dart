import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_signature.dart';

part 'onboarding_signature_response.freezed.dart';
part 'onboarding_signature_response.g.dart';

/// One signature entry of the final consent response.
///
/// Other wire keys (`kind`, `evidence`) are intentionally ignored.
@Freezed(fromJson: true, toJson: false)
abstract class OnboardingSignatureResponse with _$OnboardingSignatureResponse {
  const factory OnboardingSignatureResponse({
    /// Stable backend identifier of the signature.
    required String id,

    /// Markdown reading or legacy plain text; preserved verbatim.
    required String insight,

    /// Plain-text follow-up question, at most 500 characters.
    required String question,
  }) = _OnboardingSignatureResponse;

  factory OnboardingSignatureResponse.fromJson(Map<String, dynamic> json) =>
      _$OnboardingSignatureResponseFromJson(json);
}

extension OnboardingSignatureResponseMapping on OnboardingSignatureResponse {
  OnboardingSignature toEntity() =>
      OnboardingSignature(id: id, insight: insight, question: question);
}
