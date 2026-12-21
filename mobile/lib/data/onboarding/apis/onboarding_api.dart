import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:astara/core/network/dio_scope.dart';
import 'package:astara/data/auth/models/responses/auth_session_response.dart';
import 'package:astara/data/auth/models/responses/auth_user_response.dart';
import 'package:astara/data/core/api_response.dart';
import 'package:astara/data/onboarding/models/requests/birth_time_completion_request.dart';
import 'package:astara/data/onboarding/models/requests/onboarding_checkpoint_request.dart';
import 'package:retrofit/retrofit.dart';
import 'package:astara/data/onboarding/models/responses/first_glimpse_response.dart';

part 'onboarding_api.g.dart';

/// Retrofit client for authenticated onboarding endpoints.
@RestApi()
@injectable
abstract class OnboardingApi {
  @factoryMethod
  factory OnboardingApi(@Named(DioScope.main) Dio dio) = _OnboardingApi;

  @GET('/onboarding/first-glimpse')
  Future<ApiResponse<FirstGlimpseResponse>> getFirstGlimpse();

  @PATCH('/onboarding')
  Future<ApiResponse<AuthUserResponse>> submitIntermediate(
    @Body() OnboardingCheckpointRequest request,
  );

  @PATCH('/onboarding')
  Future<ApiResponse<AuthSessionResponse>> submitConsent(
    @Body() OnboardingCheckpointRequest request,
  );

  /// Verifies the birth time of a finished onboarding (legacy journal access).
  @PATCH('/onboarding/birth-time')
  Future<ApiResponse<AuthUserResponse>> completeBirthTime(
    @Body() BirthTimeCompletionRequest request,
  );
}
