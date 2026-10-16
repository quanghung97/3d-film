import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_signature.dart';

part 'onboarding_submit_result.freezed.dart';

/// Domain result of persisting one onboarding checkpoint.
@freezed
sealed class OnboardingSubmitResult with _$OnboardingSubmitResult {
  /// An intermediate checkpoint returns only the canonical user snapshot.
  const factory OnboardingSubmitResult.intermediate(UserEntity user) =
      OnboardingSubmitIntermediate;

  /// The final consent checkpoint returns the persisted authenticated user and
  /// the transient signatures, which are not part of the stored session.
  const factory OnboardingSubmitResult.finalSession(
    UserEntity user, {
    @Default(<OnboardingSignature>[]) List<OnboardingSignature> signatures,
  }) = OnboardingSubmitFinalSession;
}
