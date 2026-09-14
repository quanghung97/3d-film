import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/network/token_interceptor.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';
import 'package:lifelight/domain/auth/entities/entitlement_entity.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';

void main() {
  test(
    'save and read keep both token values with the canonical user',
    () async {
      final secureStore = _MemorySecureStore();
      final store = LocalAuthSessionStore(secureStore);

      await store.save(_session(userName: 'Linh'));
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

    await store.updateCachedUser(_session(userName: 'Updated').user);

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

    await store.save(_session(userName: 'Linh'));
    secureStore.values.remove(TokenInterceptor.refreshTokenKey);

    expect(await store.read(), isNull);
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
}

AuthSessionEntity _session({required String userName}) {
  return AuthSessionEntity(
    accessToken: 'access-token',
    refreshToken: 'refresh-token',
    user: UserEntity(
      id: 'user-1',
      isNewUser: false,
      hasCompletedOnboarding: false,
      language: 'vi',
      name: userName,
    ),
    isNewUser: false,
    hasCompletedOnboarding: false,
    language: 'vi',
    entitlement: const EntitlementEntity(
      plan: PaymentPlan.free,
      preferredInterpretationStyle: OnboardingReadingVoice.beginnerFriendly,
      preferredInterpretationLength: OnboardingReadingLengthEnum.brief,
      ahaConsumed: false,
    ),
  );
}

final class _MemorySecureStore implements SecureStore {
  final Map<String, String> values = {};
  final List<String> deleted = [];

  @override
  Future<void> delete(String key) async {
    deleted.add(key);
    values.remove(key);
  }

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}
