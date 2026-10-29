import 'package:astara/data/user/models/update_user_language_request.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:astara/core/network/dio_scope.dart';
import 'package:astara/data/auth/models/responses/auth_user_response.dart';
import 'package:astara/data/core/api_response.dart';
import 'package:astara/data/user/models/update_interpretation_preferences_request.dart';
import 'package:astara/data/user/models/update_user_timezone_request.dart';
import 'package:retrofit/retrofit.dart';

part 'user_api.g.dart';

/// Retrofit client for the backend user endpoints.
@RestApi()
@injectable
abstract class UserApi {
  @factoryMethod
  factory UserApi(@Named(DioScope.main) Dio dio) = _UserApi;

  @GET('/user/me')
  Future<ApiResponse<AuthUserResponse>> fetchMe();

  @PATCH('/user/me')
  Future<ApiResponse<AuthUserResponse>> updateTimezone(
    @Body() UpdateUserTimezoneRequest request, {
    @Extras() Map<String, dynamic>? extras,
  });

  @PATCH('/user/me/language')
  Future<ApiResponse<AuthUserResponse>> updateLanguage(
    @Body() UpdateUserLanguageRequest request, {
    @Extras() Map<String, dynamic>? extras,
  });

  /// Permanent, irreversible. [idempotencyKey] must be reused verbatim on
  /// every retry: sessions are revoked by the time a retry could be sent, so
  /// it is the only way to resolve a lost response.
  @DELETE('/users/me')
  Future<void> deleteAccount(@Header('Idempotency-Key') String idempotencyKey);

  @PATCH('/users/me/interpretation-preferences')
  Future<ApiResponse<AuthUserResponse>> updateInterpretationPreferences(
    @Body() UpdateInterpretationPreferencesRequest request,
  );
}
