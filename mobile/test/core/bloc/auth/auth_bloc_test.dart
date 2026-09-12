import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';
import 'package:lifelight/domain/auth/entities/entitlement_entity.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/domain/user/i_user_repository.dart';

void main() {
  test(
    'keeps AuthOnboardingRequired when an intermediate snapshot arrives',
    () async {
      final bloc = _bloc();
      const updatedUser = UserEntity(
        id: 'user-1',
        isNewUser: false,
        hasCompletedOnboarding: false,
        language: 'vi',
        name: 'Linh',
      );

      bloc.add(const AuthEvent.onboardingSnapshotUpdated(updatedUser));
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state, const AuthState.onboardingRequired(updatedUser));
      await bloc.close();
    },
  );

  test(
    'authenticates only from the already-saved completed onboarding session',
    () async {
      final bloc = _bloc();
      const user = UserEntity(
        id: 'user-1',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'vi',
      );
      const session = AuthSessionEntity(
        accessToken: 'access',
        refreshToken: 'refresh',
        user: user,
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'vi',
        entitlement: EntitlementEntity(
          plan: 'free',
          preferredInterpretationStyle: OnboardingReadingVoice.digitalSoulmate,
          preferredInterpretationLength: OnboardingReadingLengthEnum.brief,
          ahaConsumed: false,
        ),
      );

      bloc.add(const AuthEvent.onboardingSessionSaved(session));
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state, const AuthState.authenticated(user));
      await bloc.close();
    },
  );
}

AuthBloc _bloc() => AuthBloc(
  _UnusedAuthRepository(),
  LocalAuthSessionStore(_InMemorySecureStore()),
  _UnusedUserRepository(),
);

final class _UnusedAuthRepository implements IAuthRepository {
  @override
  Future<AuthSessionEntity> loginWithSocial({
    required String provider,
    required String idToken,
    required String language,
    String? timezone,
  }) => throw UnimplementedError();

  @override
  Future<void> logout() => throw UnimplementedError();
}

final class _UnusedUserRepository implements IUserRepository {
  @override
  Future<UserEntity> fetchMe() => throw UnimplementedError();
}

final class _InMemorySecureStore implements SecureStore {
  @override
  Future<void> delete(String key) async {}

  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {}
}
