import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/network/token_interceptor.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';

void main() {
  test('saved and refreshed sessions retain the exact chart mode', () async {
    final store = LocalAuthSessionStore(_MemorySecureStore());
    final user = _user(userName: 'Linh').copyWith(mode: AstrologyMode.vedic);
    await store.save(
      accessToken: 'access',
      refreshToken: 'refresh',
      user: user,
    );
    expect((await store.read())!.cachedUser.astrologyMode, AstrologyMode.vedic);
    await store.updateCachedUser(user.copyWith(mode: AstrologyMode.western));
    expect(
      (await store.read())!.cachedUser.astrologyMode,
      AstrologyMode.western,
    );
  });

  test(
    'session revision invalidates mutations before replacement writes begin',
    () async {
      final secureStore = _MemorySecureStore();
      final store = LocalAuthSessionStore(secureStore);
      final original = store.sessionRevision;
      final save = _save(store, userName: 'Linh');
      expect(store.sessionRevision, original + 1);
      await save;
      await store.updateCachedUser(_user(userName: 'Updated'));
      await secureStore.write(TokenInterceptor.accessTokenKey, 'rotated-token');
      expect(store.sessionRevision, original + 1);
      final clear = store.clear();
      expect(store.sessionRevision, original + 2);
      await clear;
    },
  );

  test(
    'save and read keep both token values with the canonical user',
    () async {
      final secureStore = _MemorySecureStore();
      final store = LocalAuthSessionStore(secureStore);

      await _save(store, userName: 'Linh');
      final cached = await store.read();

      expect(
        secureStore.values[TokenInterceptor.accessTokenKey],
        'access-token',
      );
      expect(
        secureStore.values[TokenInterceptor.refreshTokenKey],
        'refresh-token',
      );
      expect(cached?.accessToken, 'access-token');
      expect(cached?.refreshToken, 'refresh-token');
      expect(cached?.cachedUser.name, 'Linh');
    },
  );

  test('updateCachedUser preserves the stored token pair', () async {
    final secureStore = _MemorySecureStore()
      ..values[TokenInterceptor.accessTokenKey] = 'existing-access'
      ..values[TokenInterceptor.refreshTokenKey] = 'existing-refresh';
    final store = LocalAuthSessionStore(secureStore);

    await store.updateCachedUser(_user(userName: 'Updated'));

    expect(
      secureStore.values[TokenInterceptor.accessTokenKey],
      'existing-access',
    );
    expect(
      secureStore.values[TokenInterceptor.refreshTokenKey],
      'existing-refresh',
    );
    final userJson =
        jsonDecode(secureStore.values['app.user']!) as Map<String, dynamic>;
    expect(userJson['name'], 'Updated');
  });

  test('read requires the stored refresh token', () async {
    final secureStore = _MemorySecureStore();
    final store = LocalAuthSessionStore(secureStore);

    await _save(store, userName: 'Linh');
    secureStore.values.remove(TokenInterceptor.refreshTokenKey);

    expect(await store.read(), isNull);
  });

  test('removes a partial session when a secure write fails', () async {
    final secureStore = _MemorySecureStore()..failOnWrite = 3;
    final store = LocalAuthSessionStore(secureStore);

    await expectLater(_save(store, userName: 'Linh'), throwsStateError);

    expect(secureStore.values, isEmpty);
  });

  test('hasSession reflects whether both token values are present', () async {
    final secureStore = _MemorySecureStore();
    final store = LocalAuthSessionStore(secureStore);

    expect(await store.hasSession(), isFalse);

    secureStore.values[TokenInterceptor.accessTokenKey] = 'access-token';
    secureStore.values[TokenInterceptor.refreshTokenKey] = 'refresh-token';

    expect(await store.hasSession(), isTrue);
  });

  test('clear removes access token, refresh token, and cached user', () async {
    final secureStore = _MemorySecureStore()
      ..values[TokenInterceptor.accessTokenKey] = 'access-token'
      ..values[TokenInterceptor.refreshTokenKey] = 'refresh-token'
      ..values['app.user'] = '{}';
    final store = LocalAuthSessionStore(secureStore);

    await store.clear();

    expect(secureStore.values, isEmpty);
    expect(
      secureStore.deleted,
      containsAll([
        TokenInterceptor.accessTokenKey,
        TokenInterceptor.refreshTokenKey,
        'app.user',
      ]),
    );
  });
  test(
    'rotation retains the session identity and accepts an omitted replacement refresh token',
    () async {
      final store = LocalAuthSessionStore(_MemorySecureStore());
      await _save(store, userName: 'Linh');
      final revision = store.sessionRevision;

      expect(
        await store.rotateTokens(
          expectedRevision: revision,
          accessToken: 'rotated-access',
          refreshToken: '',
        ),
        isTrue,
      );

      final session = await store.read();
      expect(store.sessionRevision, revision);
      expect(session?.accessToken, 'rotated-access');
      expect(session?.refreshToken, 'refresh-token');
      expect(session?.cachedUser.name, 'Linh');
    },
  );

  test(
    'stale rotation and credential deletion cannot mutate a new session',
    () async {
      final store = LocalAuthSessionStore(_MemorySecureStore());
      await _save(store, userName: 'Old');
      final revision = store.sessionRevision;
      await store.clear();
      await _save(store, userName: 'Replacement');

      expect(
        await store.rotateTokens(
          expectedRevision: revision,
          accessToken: 'old-rotated',
          refreshToken: 'old-rotated-refresh',
        ),
        isFalse,
      );
      expect(await store.clearTokens(expectedRevision: revision), isFalse);

      final session = await store.read();
      expect(session?.accessToken, 'access-token');
      expect(session?.refreshToken, 'refresh-token');
      expect(session?.cachedUser.name, 'Replacement');
    },
  );

  test(
    'a failed save does not block the replacement session storage queue',
    () async {
      final secureStore = _MemorySecureStore()..failOnWrite = 2;
      final store = LocalAuthSessionStore(secureStore);
      await expectLater(_save(store, userName: 'Old'), throwsStateError);

      await _save(store, userName: 'Replacement');

      expect((await store.read())?.cachedUser.name, 'Replacement');
      expect(await store.hasSession(), isTrue);
    },
  );
}

Future<void> _save(LocalAuthSessionStore store, {required String userName}) =>
    store.save(
      accessToken: 'access-token',
      refreshToken: 'refresh-token',
      user: _user(userName: userName),
    );

UserEntity _user({required String userName}) {
  return UserEntity(
    id: 'user-1',
    isNewUser: false,
    hasCompletedOnboarding: false,
    language: 'vi',
    name: userName,
  );
}

final class _MemorySecureStore implements SecureStore {
  final Map<String, String> values = {};
  final List<String> deleted = [];
  int? failOnWrite;
  int writes = 0;

  @override
  Future<void> delete(String key) async {
    deleted.add(key);
    values.remove(key);
  }

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    writes++;
    if (writes == failOnWrite) throw StateError('Secure storage unavailable');
    values[key] = value;
  }
}
