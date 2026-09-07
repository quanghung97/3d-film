import 'package:injectable/injectable.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/data/auth/apis/auth_api.dart';
import 'package:mobile/data/auth/models/requests/social_login_request.dart';
import 'package:mobile/domain/auth/entities/auth_session_entity.dart';
import 'package:mobile/domain/auth/entities/user_entity.dart';
import 'package:mobile/domain/auth/i_auth_repository.dart';

@LazySingleton(as: IAuthRepository)
class AuthRepositoryImpl implements IAuthRepository {
  AuthRepositoryImpl(this._api);

  final AuthApi _api;

  @override
  Future<AuthSessionEntity> loginWithSocial({
    required String provider,
    required String idToken,
  }) async {
    try {
      final response = await _api.login(
        SocialLoginRequest.fromEntity(provider: provider, idToken: idToken),
      );
      return response.toEntity();
    } catch (e, st) {
      throw ApiException.error(e, st);
    }
  }

  @override
  Future<UserEntity> getCurrentUser() async {
    try {
      final response = await _api.me();
      return response.toUserEntity();
    } catch (e, st) {
      throw ApiException.error(e, st);
    }
  }

  @override
  Future<void> logout() async {
    // TODO(replace-api): call a real /auth/logout endpoint once one exists;
    // the placeholder backend has no server-side session to invalidate, so
    // logout is local-only (token cleared by LocalAuthSessionStore.clear()
    // from AuthBloc).
  }
}
