import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/onboarding/entities/birth_time_completion.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint_submission.dart';
import 'package:astara/domain/onboarding/entities/onboarding_submit_result.dart';

/// Backend operations owned by the onboarding flow.
abstract interface class IOnboardingRepository {
  /// Persists one checkpoint and returns the authoritative server result.
  Future<OnboardingSubmitResult> submit(
    OnboardingCheckpointSubmission submission,
  );

  /// Verifies the birth time of a finished onboarding that has none and
  /// returns the canonical user, now in Life Map access.
  Future<UserEntity> completeBirthTime(BirthTimeCompletion completion);
}
