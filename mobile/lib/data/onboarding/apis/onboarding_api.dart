import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/auth/models/responses/auth_session_response.dart';
import 'package:lifelight/data/auth/models/responses/auth_user_response.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/onboarding/models/requests/onboarding_checkpoint_request.dart';
import 'package:retrofit/retrofit.dart';

part 'onboarding_api.g.dart';

/// Retrofit client for authenticated onboarding endpoints.
@RestApi()
@injectable
abstract class OnboardingApi {
  @factoryMethod
  factory OnboardingApi(@Named(DioScope.main) Dio dio) = _OnboardingApi;

  @PATCH('/onboarding')
  Future<ApiResponse<AuthUserResponse>> submitIntermediate(
    @Body() OnboardingCheckpointRequest request,
  );

  @PATCH('/onboarding')
  Future<ApiResponse<AuthSessionResponse>> submitConsent(
    @Body() OnboardingCheckpointRequest request,
  );
}
