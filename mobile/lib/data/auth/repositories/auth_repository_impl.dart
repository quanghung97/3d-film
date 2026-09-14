import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/data/auth/apis/auth_api.dart';
import 'package:lifelight/data/auth/models/requests/social_login_request.dart';
import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';

@LazySingleton(as: IAuthRepository)
class AuthRepositoryImpl implements IAuthRepository {
  AuthRepositoryImpl(this._api);

  final AuthApi _api;

  @override
  Future<AuthSessionEntity> loginWithSocial({
    required String provider,
    required String idToken,
    required String language,
    String? timezone,
  }) async {
    try {
      final response = await _api.login(
        SocialLoginRequest.fromEntity(
          provider: provider,
          idToken: idToken,
          language: language,
          timezone: timezone,
        ),
      );
      return response.requireData().toEntity();
    } catch (e, st) {
      throw ApiException.error(e, st);
    }
  }

  @override
  Future<void> logout() async {
    // TODO(replace-api): call a real /auth/logout endpoint once one exists;
    // the backend currently has no server-side session to invalidate, so logout
    // is local-only (token cleared by LocalAuthSessionStore.clear() from
    // AuthBloc).
  }
}
