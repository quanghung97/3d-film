import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/token_interceptor.dart';
import 'package:lifelight/core/storage/auth_session_tokens.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/auth/models/local/user_local.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';

/// Snapshot of the device's local auth session, read on cold start without
/// any network round-trip.
class LocalAuthSession {
  LocalAuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.cachedUser,
  });

  final String accessToken;
  final String refreshToken;
  final UserEntity cachedUser;

  @override
  String toString() =>
      'LocalAuthSession(accessToken: <redacted>, '
      'refreshToken: <redacted>, cachedUser: $cachedUser)';
}

/// Single source of truth for the device's local auth session: the token pair
/// and cached [UserEntity], all persisted via [SecureStore].
@lazySingleton
class LocalAuthSessionStore implements AuthSessionTokens {
  LocalAuthSessionStore(this._secureStore);

  final SecureStore _secureStore;

  /// Changes when credentials are replaced or cleared, not when tokens rotate.
  @override
  int get sessionRevision => _sessionRevision;
  int _sessionRevision = 0;
  Future<void> _pendingStorage = Future<void>.value();

  // A revision changes synchronously, while storage operations stay ordered.
  // Replacement credentials therefore always follow an already-started write.
  Future<T> _serialize<T>(Future<T> Function() operation) {
    final result = _pendingStorage.then((_) => operation());
    _pendingStorage = result.then<void>((_) {}, onError: (Object error) {});
    return result;
  }

  @override
  Future<String> readAccessToken() => _serialize(
    () async => await _secureStore.read(TokenInterceptor.accessTokenKey) ?? '',
  );

  @override
  Future<String> readRefreshToken() => _serialize(
    () async => await _secureStore.read(TokenInterceptor.refreshTokenKey) ?? '',
  );

  @override
  Future<bool> rotateTokens({
    required int expectedRevision,
    required String accessToken,
    required String refreshToken,
  }) => _serialize(() async {
    if (expectedRevision != sessionRevision) return false;
    await _secureStore.write(TokenInterceptor.accessTokenKey, accessToken);
    if (expectedRevision != sessionRevision) return false;
    if (refreshToken.isNotEmpty) {
      await _secureStore.write(TokenInterceptor.refreshTokenKey, refreshToken);
    }
    return expectedRevision == sessionRevision;
  });

  @override
  Future<bool> clearTokens({required int expectedRevision}) =>
      _serialize(() async {
        if (expectedRevision != sessionRevision) return false;
        await _secureStore.delete(TokenInterceptor.accessTokenKey);
        if (expectedRevision != sessionRevision) return false;
        await _secureStore.delete(TokenInterceptor.refreshTokenKey);
        return expectedRevision == sessionRevision;
      });

  static const _userKey = 'app.user';

  /// Reads the stored session, or `null` when no session was saved.
  Future<LocalAuthSession?> read() => _serialize(() async {
    final accessToken = await _secureStore.read(
      TokenInterceptor.accessTokenKey,
    );
    final refreshToken = await _secureStore.read(
      TokenInterceptor.refreshTokenKey,
    );
    final userJson = await _secureStore.read(_userKey);
    if (accessToken == null ||
        accessToken.isEmpty ||
        refreshToken == null ||
        refreshToken.isEmpty ||
        userJson == null) {
      return null;
    }
    final user = UserLocal.fromJson(
      jsonDecode(userJson) as Map<String, dynamic>,
    ).toEntity();
    return LocalAuthSession(
      accessToken: accessToken,
      refreshToken: refreshToken,
      cachedUser: user,
    );
  });

  /// Persists the session's token pair and user.
  Future<void> save({
    required String accessToken,
    required String refreshToken,
    required UserEntity user,
  }) {
    final revision = ++_sessionRevision;
    return _serialize(() async {
      if (revision != sessionRevision) return;
      try {
        await _secureStore.write(TokenInterceptor.accessTokenKey, accessToken);
        await _secureStore.write(
          TokenInterceptor.refreshTokenKey,
          refreshToken,
        );
        await _secureStore.write(
          _userKey,
          jsonEncode(UserLocal.fromEntity(user).toJson()),
        );
        // A fresh session ends any unresolved deletion attempt from an old visit.
        await _secureStore.delete('app.deleteAccount.idempotencyKey');
      } catch (_) {
        if (revision == sessionRevision) {
          ++_sessionRevision;
          await _clearStoredSession();
        }
        rethrow;
      }
    });
  }

  /// Updates only the cached user (session refresh), keeping the stored
  /// token pair untouched.
  Future<void> updateCachedUser(UserEntity user) {
    final revision = sessionRevision;
    return _serialize(() async {
      if (revision != sessionRevision) return;
      await _secureStore.write(
        _userKey,
        jsonEncode(UserLocal.fromEntity(user).toJson()),
      );
    });
  }

  /// Returns whether both tokens needed for an authenticated session exist.
  ///
  /// This check intentionally does not parse the cached user. It is used by
  /// forced logout to avoid sending another authenticated request after the
  /// token interceptor has already cleared the token pair.
  Future<bool> hasSession() => _serialize(() async {
    final accessToken = await _secureStore.read(
      TokenInterceptor.accessTokenKey,
    );
    final refreshToken = await _secureStore.read(
      TokenInterceptor.refreshTokenKey,
    );
    return accessToken?.isNotEmpty == true && refreshToken?.isNotEmpty == true;
  });

  /// Clears the persisted session.
  Future<void> clear() {
    ++_sessionRevision;
    return _serialize(_clearStoredSession);
  }

  Future<void> _clearStoredSession() async {
    await _secureStore.delete(TokenInterceptor.accessTokenKey);
    await _secureStore.delete(TokenInterceptor.refreshTokenKey);
    await _secureStore.delete(_userKey);
  }
}
