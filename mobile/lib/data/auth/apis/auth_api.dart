import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/auth/models/requests/social_login_request.dart';
import 'package:lifelight/data/auth/models/responses/auth_session_response.dart';
import 'package:retrofit/retrofit.dart';

part 'auth_api.g.dart';

/// Retrofit client for the temporary placeholder auth backend
/// (https://dummyjson.com — no API key, real JWT-shaped responses).
///
/// TODO(replace-api): this whole class targets a placeholder backend so the
/// Retrofit → repository → bloc pipeline is exercised end-to-end before a
/// real backend exists. Replace the endpoints/base URL (see
/// `AppConfig.baseUrl`) once the real `/auth/social` + `/auth/me` contract is
/// available. Unlike the project's usual `ApiResponse<T>` envelope
/// (`api-response-schema.md`), dummyjson returns the raw body directly — this
/// is a deliberate, called-out exception for the placeholder only.
@RestApi()
@injectable
abstract class AuthApi {
  @factoryMethod
  factory AuthApi(@Named(DioScope.main) Dio dio) = _AuthApi;

  @POST('/auth/login')
  Future<AuthSessionResponse> login(@Body() SocialLoginRequest request);

  @GET('/auth/me')
  Future<AuthSessionResponse> me();
}
