import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:astara/data/onboarding/models/responses/onboarding_signature_response.dart';

part 'first_glimpse_response.freezed.dart';
part 'first_glimpse_response.g.dart';

@Freezed(fromJson: true, toJson: false)
abstract class FirstGlimpseResponse with _$FirstGlimpseResponse {
  const factory FirstGlimpseResponse({
    /// Saved localized chart signatures; empty when no snapshot is available.
    required List<OnboardingSignatureResponse> signatures,
  }) = _FirstGlimpseResponse;

  factory FirstGlimpseResponse.fromJson(Map<String, dynamic> json) =>
      _$FirstGlimpseResponseFromJson(json);
}
