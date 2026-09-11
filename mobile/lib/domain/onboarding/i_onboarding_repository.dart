import 'package:lifelight/domain/onboarding/entities/onboarding_submission.dart';

/// Backend operations owned by the onboarding flow.
abstract interface class IOnboardingRepository {
  /// Completes onboarding. The implementation surfaces transport and backend
  /// failures as the app's canonical API exception.
  Future<void> complete(OnboardingSubmission submission);
}
