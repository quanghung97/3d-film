import 'package:injectable/injectable.dart';
import 'package:lifelight/data/core/failures/repository_failure_guard.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/data/auth/auth_session_coordinator.dart';
import 'package:lifelight/data/auth/models/responses/auth_user_response.dart';
import 'package:lifelight/data/onboarding/apis/onboarding_api.dart';
import 'package:lifelight/data/onboarding/models/requests/onboarding_checkpoint_request.dart';
import 'package:lifelight/data/onboarding/models/responses/onboarding_signature_response.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_checkpoint_submission.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_submit_result.dart';
import 'package:lifelight/domain/onboarding/i_onboarding_repository.dart';

@LazySingleton(as: IOnboardingRepository)
class OnboardingRepositoryImpl implements IOnboardingRepository {
  OnboardingRepositoryImpl(this._api, this._sessionCoordinator);

  final OnboardingApi _api;
  final AuthSessionCoordinator _sessionCoordinator;

  @override
  Future<OnboardingSubmitResult> submit(
    OnboardingCheckpointSubmission submission,
  ) async => guardFailure(() async {
    final request = OnboardingCheckpointRequest.fromSubmission(submission);

    if (submission.checkpoint == OnboardingCheckpoint.consent) {
      final response = (await _api.submitConsent(request)).requireData();
      final session = await _sessionCoordinator.persist(response);
      return OnboardingSubmitResult.finalSession(
        session.user,
        signatures: [for (final item in response.signatures) item.toEntity()],
      );
    }

    final user = (await _api.submitIntermediate(request)).requireData();
    final entity = user.toEntity();
    try {
      await _sessionCoordinator.updateCachedUser(entity);
    } catch (_) {
      // The remote checkpoint committed. Keep its canonical snapshot in
      // memory so the user can continue without replaying the mutation.
    }
    return OnboardingSubmitResult.intermediate(entity);
  });
}
