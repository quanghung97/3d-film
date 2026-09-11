import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/onboarding/apis/onboarding_api.dart';
import 'package:lifelight/data/onboarding/models/requests/complete_onboarding_request.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_submission.dart';
import 'package:lifelight/domain/onboarding/i_onboarding_repository.dart';

@LazySingleton(as: IOnboardingRepository)
class OnboardingRepositoryImpl implements IOnboardingRepository {
  OnboardingRepositoryImpl(this._api);

  final OnboardingApi _api;

  @override
  Future<void> complete(OnboardingSubmission submission) async {
    try {
      await _api.complete(CompleteOnboardingRequest.fromEntity(submission));
    } catch (e, st) {
      throw ApiException.error(e, st);
    }
  }
}
