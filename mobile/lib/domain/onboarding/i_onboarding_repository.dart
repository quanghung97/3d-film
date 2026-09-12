import 'package:lifelight/domain/onboarding/entities/onboarding_checkpoint_submission.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_submit_result.dart';

/// Backend operations owned by the onboarding flow.
abstract interface class IOnboardingRepository {
  /// Persists one checkpoint and returns the authoritative server result.
  Future<OnboardingSubmitResult> submit(
    OnboardingCheckpointSubmission submission,
  );
}
