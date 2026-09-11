import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/onboarding/models/requests/complete_onboarding_request.dart';
import 'package:lifelight/data/onboarding/models/responses/onboarding_complete_response.dart';
import 'package:retrofit/retrofit.dart';

part 'onboarding_api.g.dart';

/// Retrofit client for authenticated onboarding endpoints.
@RestApi()
@injectable
abstract class OnboardingApi {
  @factoryMethod
  factory OnboardingApi(@Named(DioScope.main) Dio dio) = _OnboardingApi;

  @POST('/onboarding/complete')
  Future<OnboardingCompleteResponse> complete(
    @Body() CompleteOnboardingRequest request,
  );
}
