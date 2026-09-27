import 'package:injectable/injectable.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/data/auth/models/responses/auth_session_response.dart';
import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';

/// Owns the credential-bearing transition from an auth response to local state.
@lazySingleton
class AuthSessionCoordinator {
  AuthSessionCoordinator(this._localAuthSession);

  final LocalAuthSessionStore _localAuthSession;

  /// Persists the credential pair and returns only the domain-safe snapshot.
  Future<AuthSessionEntity> persist(AuthSessionResponse response) async {
    final session = response.toEntity();
    final user = session.user.copyWith(plan: session.entitlement.plan);
    await _localAuthSession.save(
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
      user: user,
    );
    return session.copyWith(user: user);
  }

  /// Updates the cached user after a credential-free server mutation.
  Future<void> updateCachedUser(UserEntity user) =>
      _localAuthSession.updateCachedUser(user);
}
