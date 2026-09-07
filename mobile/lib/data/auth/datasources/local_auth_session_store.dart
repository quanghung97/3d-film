import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/token_interceptor.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/auth/models/local/user_local.dart';
import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';

/// Snapshot of the device's local auth session, read on cold start without
/// any network round-trip.
class LocalAuthSession {
  LocalAuthSession({required this.accessToken, required this.cachedUser});

  final String accessToken;
  final UserEntity cachedUser;
}

/// Single source of truth for the device's local auth session: the access
/// token and the cached [UserEntity], both persisted via [SecureStore].
@lazySingleton
class LocalAuthSessionStore {
  LocalAuthSessionStore(this._secureStore);

  final SecureStore _secureStore;

  static const _userKey = 'app.user';

  /// Reads the stored session, or `null` when no session was saved.
  Future<LocalAuthSession?> read() async {
    final token = await _secureStore.read(TokenInterceptor.accessTokenKey);
    final userJson = await _secureStore.read(_userKey);
    if (token == null || token.isEmpty || userJson == null) return null;
    final user = UserLocal.fromJson(
      jsonDecode(userJson) as Map<String, dynamic>,
    ).toEntity();
    return LocalAuthSession(accessToken: token, cachedUser: user);
  }

  /// Persists the session's access token and user.
  Future<void> save(AuthSessionEntity session) async {
    await _secureStore.write(
      TokenInterceptor.accessTokenKey,
      session.accessToken,
    );
    await _secureStore.write(
      _userKey,
      jsonEncode(UserLocal.fromEntity(session.user).toJson()),
    );
  }

  /// Updates only the cached user (session refresh), keeping the stored
  /// token untouched.
  Future<void> updateCachedUser(UserEntity user) async {
    await _secureStore.write(
      _userKey,
      jsonEncode(UserLocal.fromEntity(user).toJson()),
    );
  }

  /// Clears the persisted session.
  Future<void> clear() async {
    await _secureStore.delete(TokenInterceptor.accessTokenKey);
    await _secureStore.delete(_userKey);
  }
}
