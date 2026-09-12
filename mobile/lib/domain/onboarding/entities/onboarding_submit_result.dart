import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';

part 'onboarding_submit_result.freezed.dart';

/// Domain result of persisting one onboarding checkpoint.
@freezed
sealed class OnboardingSubmitResult with _$OnboardingSubmitResult {
  /// An intermediate checkpoint returns only the canonical user snapshot.
  const factory OnboardingSubmitResult.intermediate(UserEntity user) =
      OnboardingSubmitIntermediate;

  /// The final consent checkpoint returns a newly issued full auth session.
  const factory OnboardingSubmitResult.finalSession(AuthSessionEntity session) =
      OnboardingSubmitFinalSession;
}
