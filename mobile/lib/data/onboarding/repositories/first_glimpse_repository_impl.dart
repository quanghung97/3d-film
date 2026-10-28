import 'package:injectable/injectable.dart';
import 'package:astara/data/core/api_response_extensions.dart';
import 'package:astara/data/core/failures/repository_failure_guard.dart';
import 'package:astara/data/onboarding/apis/onboarding_api.dart';
import 'package:astara/data/onboarding/models/responses/onboarding_signature_response.dart';
import 'package:astara/domain/onboarding/entities/onboarding_signature.dart';
import 'package:astara/domain/onboarding/i_first_glimpse_repository.dart';

@LazySingleton(as: IFirstGlimpseRepository)
class FirstGlimpseRepositoryImpl implements IFirstGlimpseRepository {
  FirstGlimpseRepositoryImpl(this._api);
  final OnboardingApi _api;

  @override
  Future<List<OnboardingSignature>> getSignatures() => guardFailure(() async {
    final response = (await _api.getFirstGlimpse()).requireData();
    return [for (final signature in response.signatures) signature.toEntity()];
  });
}
