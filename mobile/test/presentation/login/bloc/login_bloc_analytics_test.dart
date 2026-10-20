import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/analytics/analytics_event.dart';
import 'package:lifelight/core/analytics/analytics_user_property.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/presentation/login/bloc/login_bloc/login_bloc.dart';

import '../../../core/analytics/fake_analytics_service.dart';

void main() {
  test('a returning user reports login, never sign_up (Sheet 1 #2)', () async {
    final analytics = FakeAnalyticsService();
    final bloc = _bloc(analytics, isNewUser: false);
    addTearDown(bloc.close);

    await _signIn(bloc, SocialAuthProvider.google);

    expect(analytics.parametersOf(AnalyticsEvent.login), {'method': 'google'});
    expect(analytics.logged(AnalyticsEvent.signUp), isFalse);
  });

  test('a first-time user reports sign_up, never login (Sheet 1 #1)', () async {
    final analytics = FakeAnalyticsService();
    final bloc = _bloc(analytics, isNewUser: true);
    addTearDown(bloc.close);

    await _signIn(bloc, SocialAuthProvider.apple);

    expect(analytics.parametersOf(AnalyticsEvent.signUp), {'method': 'apple'});
    expect(analytics.logged(AnalyticsEvent.login), isFalse);
  });

  test('the signed-in identity is published as user properties', () async {
    final analytics = FakeAnalyticsService();
    final bloc = _bloc(analytics, isNewUser: false);
    addTearDown(bloc.close);

    await _signIn(bloc, SocialAuthProvider.facebook);

    expect(analytics.propertyOf(AnalyticsUserProperty.userId), 'user-1');
    expect(analytics.propertyOf(AnalyticsUserProperty.authMethod), 'facebook');
    expect(
      analytics.propertyOf(AnalyticsUserProperty.plan),
      isNull,
      reason: 'a sign-in snapshot is not a changed entitlement',
    );
  });

  test('a cancelled provider sheet reports nothing', () async {
    final analytics = FakeAnalyticsService();
    final bloc = LoginBloc(
      _CancellingSocialAuthService(),
      _StubAuthRepository(isNewUser: false),
      analytics,
    );
    addTearDown(bloc.close);

    await _signIn(bloc, SocialAuthProvider.google);

    expect(analytics.names, isEmpty);
    expect(analytics.userProperties, isEmpty);
  });

  test('a failed sign-in reports nothing', () async {
    final analytics = FakeAnalyticsService();
    final bloc = LoginBloc(
      _StubSocialAuthService(),
      _FailingAuthRepository(),
      analytics,
    );
    addTearDown(bloc.close);

    await _signIn(bloc, SocialAuthProvider.google);

    expect(analytics.names, isEmpty);
  });
}

LoginBloc _bloc(FakeAnalyticsService analytics, {required bool isNewUser}) =>
    LoginBloc(
      _StubSocialAuthService(),
      _StubAuthRepository(isNewUser: isNewUser),
      analytics,
    );

Future<void> _signIn(LoginBloc bloc, SocialAuthProvider provider) async {
  bloc.add(LoginEvent.socialRequested(provider: provider, language: 'en'));
  await bloc.stream.firstWhere(
    (state) => state.status != AppBlocStatus.loading,
  );
}

final class _StubSocialAuthService implements ISocialAuthService {
  @override
  Future<SocialSignInResult> signIn(SocialAuthProvider provider) async =>
      const SocialSignInResult(idToken: 'provider-id-token');

  @override
  Future<void> signOut() async {}
}

final class _CancellingSocialAuthService implements ISocialAuthService {
  @override
  Future<SocialSignInResult> signIn(SocialAuthProvider provider) async =>
      throw const SocialSignInCancelledException();

  @override
  Future<void> signOut() async {}
}

final class _StubAuthRepository implements IAuthRepository {
  _StubAuthRepository({required this.isNewUser});

  final bool isNewUser;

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
  }) async => UserEntity(
    id: 'user-1',
    isNewUser: isNewUser,
    hasCompletedOnboarding: true,
    language: language,
  );
}

final class _FailingAuthRepository implements IAuthRepository {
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
  }) async => throw const AppFailure(AppFailureReason.unknown);
}
