import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/core/network/token_interceptor.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/auth/models/requests/social_login_request.dart';
import 'package:lifelight/data/auth/models/responses/auth_session_response.dart';
import 'package:retrofit/retrofit.dart';

part 'auth_api.g.dart';

/// Retrofit client for the backend auth endpoints.
@RestApi()
@injectable
abstract class AuthApi {
  @factoryMethod
  factory AuthApi(@Named(DioScope.main) Dio dio) = _AuthApi;

  /// Signing in is the one call that must survive a dead session: it is how
  /// the user replaces it, so it never carries a token and is never blocked.
  @POST('/auth/social')
  @Extra({TokenInterceptor.skipAuthKey: true})
  Future<ApiResponse<AuthSessionResponse>> login(
    @Body() SocialLoginRequest request,
  );


  @POST('/auth/logout')
  Future<void> logout();
}
