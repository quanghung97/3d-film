import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/auth/models/responses/auth_user_response.dart';
import 'package:lifelight/data/onboarding/apis/onboarding_api.dart';
import 'package:lifelight/data/onboarding/models/requests/onboarding_checkpoint_request.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_checkpoint_submission.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_submit_result.dart';
import 'package:lifelight/domain/onboarding/i_onboarding_repository.dart';

@LazySingleton(as: IOnboardingRepository)
class OnboardingRepositoryImpl implements IOnboardingRepository {
  OnboardingRepositoryImpl(this._api);

  final OnboardingApi _api;

  @override
  Future<OnboardingSubmitResult> submit(
    OnboardingCheckpointSubmission submission,
  ) async {
    try {
      final request = OnboardingCheckpointRequest.fromSubmission(submission);

      if (submission.checkpoint == OnboardingCheckpoint.consent) {
        final session = await _api.submitConsent(request);
        return OnboardingSubmitResult.finalSession(session.toEntity());
      }

      final response = await _api.submitIntermediate(request);
      if (!response.success) {
        throw ApiException.fromResponse(response);
      }

      final user = response.data;
      if (user == null) {
        throw ApiException.customError(
          errorMessage:
              'The onboarding checkpoint response did not include a user.',
        );
      }

      return OnboardingSubmitResult.intermediate(user.toEntity());
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }
}
