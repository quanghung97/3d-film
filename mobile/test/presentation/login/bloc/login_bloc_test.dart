import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';
import 'package:lifelight/domain/auth/entities/entitlement_entity.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/entities/linked_provider_entity.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/presentation/login/bloc/login_bloc/login_bloc.dart';

void main() {
  test(
    'forwards the captured provider authorization code to the repository',
    () async {
      final socialAuthService = _StubSocialAuthService(
        const SocialSignInResult(
          idToken: 'provider-id-token',
          authorizationCode: 'provider-authorization-code',
        ),
      );
      final authRepository = _RecordingAuthRepository();
      final bloc = LoginBloc(
        socialAuthService,
        authRepository,
        LocalAuthSessionStore(_InMemorySecureStore()),
      );
      addTearDown(bloc.close);

      bloc.add(
        const LoginEvent.socialRequested(
          provider: SocialAuthProvider.google,
          language: 'en',
        ),
      );
      await bloc.stream.firstWhere(
        (state) => state.status != AppBlocStatus.loading,
      );

      expect(
        authRepository.receivedAuthorizationCode,
        'provider-authorization-code',
      );
    },
  );

  test(
    'signs in successfully when the provider returns no authorization code',
    () async {
      final socialAuthService = _StubSocialAuthService(
        const SocialSignInResult(idToken: 'provider-id-token'),
      );
      final authRepository = _RecordingAuthRepository();
      final bloc = LoginBloc(
        socialAuthService,
        authRepository,
        LocalAuthSessionStore(_InMemorySecureStore()),
      );
      addTearDown(bloc.close);

      bloc.add(
        const LoginEvent.socialRequested(
          provider: SocialAuthProvider.facebook,
          language: 'en',
        ),
      );
      final state = await bloc.stream.firstWhere(
        (state) => state.status != AppBlocStatus.loading,
      );

      expect(state.status, AppBlocStatus.success);
      expect(authRepository.receivedAuthorizationCode, isNull);
    },
  );
}

final class _StubSocialAuthService implements ISocialAuthService {
  _StubSocialAuthService(this.result);

  final SocialSignInResult result;

  @override
  Future<SocialSignInResult> signIn(String provider) async => result;
}

final class _RecordingAuthRepository implements IAuthRepository {
  @override
  Future<LinkedProviderEntity> linkProvider({
    required String provider,
    required String idToken,
    String? authorizationCode,
  }) => throw UnimplementedError();

  @override
  Future<void> unlinkProvider(String provider) => throw UnimplementedError();

  String? receivedAuthorizationCode;

  @override
  Future<void> logout() => throw UnimplementedError();

  @override
  Future<AuthSessionEntity> loginWithSocial({
    required String provider,
    required String idToken,
    required String language,
    String? timezone,
    String? authorizationCode,
  }) async {
    receivedAuthorizationCode = authorizationCode;
    return const AuthSessionEntity(
      accessToken: 'access',
      refreshToken: 'refresh',
      user: UserEntity(
        id: 'user-1',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'en',
      ),
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'en',
      entitlement: EntitlementEntity(
        plan: PaymentPlan.free,
        preferredInterpretationStyle: ReadingVoiceEnum.digitalSoulmate,
        preferredInterpretationLength: ReadingDepthEnum.brief,
        ahaConsumed: false,
      ),
    );
  }
}

final class _InMemorySecureStore implements SecureStore {
  @override
  Future<void> delete(String key) async {}

  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {}
}
