import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/data/auth/auth_session_coordinator.dart';
import 'package:lifelight/data/auth/models/responses/auth_session_response.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';

void main() {
  test(
    'persists credentials once before returning a credential-free session',
    () async {
      final secureStore = _CountingSecureStore();
      final coordinator = AuthSessionCoordinator(
        LocalAuthSessionStore(secureStore),
      );

      final session = await coordinator.persist(_response());

      expect(secureStore.writes, 3);
      expect(session.user.id, 'user-1');
      expect(session.user.plan, PaymentPlan.pro);
      expect(session.toString(), isNot(contains('access-token-secret')));
      expect(session.toString(), isNot(contains('refresh-token-secret')));
    },
  );

  test('does not return a user when credential persistence fails', () async {
    final secureStore = _CountingSecureStore()..failure = StateError('offline');
    final coordinator = AuthSessionCoordinator(
      LocalAuthSessionStore(secureStore),
    );

    await expectLater(coordinator.persist(_response()), throwsStateError);
    expect(secureStore.writes, 1);
  });
}

AuthSessionResponse _response() => AuthSessionResponse.fromJson({
  'access_token': 'access-token-secret',
  'refresh_token': 'refresh-token-secret',
  'token_type': 'Bearer',
  'expires_in': 3600,
  'user': {
    'user_id': 'user-1',
    'is_new_user': false,
    'has_completed_onboarding': true,
    'language': 'en',
  },
  'entitlement': {
    'plan': 'pro',
    'preferred_interpretation_style': 'digital_soulmate',
    'preferred_interpretation_length': 'brief',
    'aha_consumed': false,
  },
});

final class _CountingSecureStore implements SecureStore {
  int writes = 0;
  Object? failure;

  @override
  Future<void> delete(String key) async {}

  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {
    writes++;
    final error = failure;
    if (error != null) throw error;
  }
}
