import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/presentation/login/bloc/login_bloc/login_bloc.dart';

void main() {
  for (final reactivate in [false, true]) {
    test('pending deletion waits for choice: reactivate=$reactivate', () async {
      final native = _StubSocialAuthService(
        const SocialSignInResult(idToken: 'same-verified-provider-token'),
      );
      final repository = _RecordingAuthRepository()..needsReactivation = true;
      final bloc = LoginBloc(native, repository, const NoopAnalyticsService());
      addTearDown(bloc.close);
      bloc.add(
        const LoginEvent.socialRequested(
          provider: SocialAuthProvider.google,
          language: 'vi',
        ),
      );
      final pending = await bloc.stream.firstWhere(
        (state) => state.status != AppBlocStatus.loading,
      );
      expect(pending.requiresReactivation, isTrue);
      expect(pending.user, isNull);
      expect(repository.reactivationChoices, [false]);
      expect(
        pending.toString(),
        isNot(contains('same-verified-provider-token')),
      );

      bloc.add(LoginEvent.reactivationChosen(reactivate: reactivate));
      final result = await bloc.stream.firstWhere(
        (state) =>
            !state.requiresReactivation &&
            state.status != AppBlocStatus.loading,
      );
      expect(
        repository.reactivationChoices,
        reactivate ? [false, true] : [false],
      );
      expect(
        result.status,
        reactivate ? AppBlocStatus.success : AppBlocStatus.initial,
      );
      expect(native.signInCalls, 1);
    });
  }

  test('redacts native provider credentials from diagnostics', () {
    const result = SocialSignInResult(
      idToken: 'provider-id-token-secret',
      authorizationCode: 'authorization-code-secret',
    );

    expect(result.toString(), isNot(contains('provider-id-token-secret')));
    expect(result.toString(), isNot(contains('authorization-code-secret')));
  });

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
        const NoopAnalyticsService(),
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
        const NoopAnalyticsService(),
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
      expect(state.toString(), isNot(contains('access-token-secret')));
      expect(state.toString(), isNot(contains('refresh-token-secret')));
    },
  );

  test(
    'routes the chosen provider to the native service and the request',
    () async {
      // The provider the user tapped selects which native SDK runs AND which
      // identity the backend verifies. If those two ever disagree the wrong
      // account is signed in, so both hand-offs are asserted together.
      final socialAuthService = _StubSocialAuthService(
        const SocialSignInResult(idToken: 'provider-id-token'),
      );
      final authRepository = _RecordingAuthRepository();
      final bloc = LoginBloc(
        socialAuthService,
        authRepository,
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);

      bloc.add(
        const LoginEvent.socialRequested(
          provider: SocialAuthProvider.facebook,
          language: 'en',
        ),
      );
      await bloc.stream.firstWhere(
        (state) => state.status != AppBlocStatus.loading,
      );

      expect(socialAuthService.receivedProvider, SocialAuthProvider.facebook);
      expect(authRepository.receivedProvider, SocialAuthProvider.facebook);
    },
  );

  test(
    'forwards the captured provider display name to the repository',
    () async {
      // Apple exposes the name on the credential and only on the first
      // authorization, so the bloc must pass it through or it is lost for good.
      final socialAuthService = _StubSocialAuthService(
        const SocialSignInResult(
          idToken: 'provider-id-token',
          fullName: 'Apple Alice',
        ),
      );
      final authRepository = _RecordingAuthRepository();
      final bloc = LoginBloc(
        socialAuthService,
        authRepository,
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);

      bloc.add(
        const LoginEvent.socialRequested(
          provider: SocialAuthProvider.apple,
          language: 'en',
        ),
      );
      await bloc.stream.firstWhere(
        (state) => state.status != AppBlocStatus.loading,
      );

      expect(authRepository.receivedFullName, 'Apple Alice');
    },
  );
}

final class _StubSocialAuthService implements ISocialAuthService {
  _StubSocialAuthService(this.result);

  final SocialSignInResult result;

  SocialAuthProvider? receivedProvider;
  int signInCalls = 0;

  @override
  Future<SocialSignInResult> signIn(SocialAuthProvider provider) async {
    signInCalls++;
    receivedProvider = provider;
    return result;
  }

  @override
  Future<void> signOut() async {}
}

final class _RecordingAuthRepository implements IAuthRepository {
  bool needsReactivation = false;
  final reactivationChoices = <bool>[];
  SocialAuthProvider? receivedProvider;
  String? receivedAuthorizationCode;
  String? receivedFullName;

  @override
  Future<void> logout() => throw UnimplementedError();

  @override
  Future<UserEntity> loginWithSocial({
    required SocialAuthProvider provider,
    required String idToken,
    required String language,
    String? timezone,
    String? authorizationCode,
    String? fullName,
    bool reactivateAccount = false,
  }) async {
    reactivationChoices.add(reactivateAccount);
    if (needsReactivation && !reactivateAccount) {
      throw const AppFailure(AppFailureReason.accountReactivationRequired);
    }
    receivedProvider = provider;
    receivedAuthorizationCode = authorizationCode;
    receivedFullName = fullName;
    return const UserEntity(
      id: 'user-1',
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'en',
    );
  }
}
