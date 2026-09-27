import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/storage/installation_id.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/data/auth/apis/auth_api.dart';
import 'package:lifelight/data/auth/auth_session_coordinator.dart';
import 'package:lifelight/data/auth/models/requests/social_login_request.dart';
import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';

@LazySingleton(as: IAuthRepository)
class AuthRepositoryImpl implements IAuthRepository {
  AuthRepositoryImpl(
    this._api,
    this._sessionCoordinator, [
    InstallationId? installationId,
  ]) : _installationId =
           installationId ??
           InstallationId(FlutterSecureStore(const FlutterSecureStorage()));

  final AuthApi _api;
  final AuthSessionCoordinator _sessionCoordinator;
  final InstallationId _installationId;

  @override
  Future<UserEntity> loginWithSocial({
    required SocialAuthProvider provider,
    required String idToken,
    required String language,
    String? timezone,
    String? authorizationCode,
    String? fullName,
  }) async {
    try {
      final response = await _api.login(
        SocialLoginRequest.fromEntity(
          provider: provider,
          idToken: idToken,
          language: language,
          timezone: timezone,
          installationId: await _installationId.get(),
          authorizationCode: authorizationCode,
          fullName: fullName,
        ),
      );
      final session = await _sessionCoordinator.persist(response.requireData());
      return session.user;
    } catch (e, st) {
      throw ApiException.error(e, st);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _api.logout();
    } catch (e, st) {
      throw ApiException.error(e, st);
    }
  }
}
