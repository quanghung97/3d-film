import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/auth/models/requests/link_provider_request.dart';
import 'package:lifelight/data/auth/models/requests/social_login_request.dart';
import 'package:lifelight/data/auth/models/responses/link_provider_response.dart';
import 'package:lifelight/data/auth/models/responses/auth_session_response.dart';
import 'package:retrofit/retrofit.dart';

part 'auth_api.g.dart';

/// Retrofit client for the backend auth endpoints.
@RestApi()
@injectable
abstract class AuthApi {
  @factoryMethod
  factory AuthApi(@Named(DioScope.main) Dio dio) = _AuthApi;

  @POST('/auth/social')
  Future<ApiResponse<AuthSessionResponse>> login(
    @Body() SocialLoginRequest request,
  );

  /// Attach another social provider to the signed-in account. Idempotent: an
  /// identity that is already attached returns `already_linked: true` rather
  /// than an error.
  @POST('/auth/link')
  Future<ApiResponse<LinkProviderResponse>> linkProvider(
    @Body() LinkProviderRequest request,
  );

  /// Detach a social provider. The backend refuses (AUTH-008) when it is the
  /// account's last remaining sign-in method — otherwise the user would lock
  /// themselves out.
  @DELETE('/auth/link/{provider}')
  Future<void> unlinkProvider(@Path('provider') String provider);

  @POST('/auth/logout')
  Future<void> logout();
}
