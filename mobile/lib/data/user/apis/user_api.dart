import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/auth/models/responses/auth_user_response.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/user/models/update_interpretation_preferences_request.dart';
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

  @DELETE('/users/me')
  Future<void> deleteAccount();

  @PATCH('/users/me/interpretation-preferences')
  Future<ApiResponse<AuthUserResponse>> updateInterpretationPreferences(
    @Body() UpdateInterpretationPreferencesRequest request,
  );
}
