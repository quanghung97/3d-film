import 'package:freezed_annotation/freezed_annotation.dart';

part 'onboarding_complete_response.freezed.dart';
part 'onboarding_complete_response.g.dart';

/// Minimal response shape returned by `POST /onboarding/complete`.
@Freezed(fromJson: true, toJson: false)
abstract class OnboardingCompleteResponse with _$OnboardingCompleteResponse {
  const factory OnboardingCompleteResponse({
    @JsonKey(name: 'onboarding_completed') required bool onboardingCompleted,
    @JsonKey(name: 'access_mode') required String accessMode,
  }) = _OnboardingCompleteResponse;

  factory OnboardingCompleteResponse.fromJson(Map<String, dynamic> json) =>
      _$OnboardingCompleteResponseFromJson(json);
}
