import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/services/device_timezone_service.dart';
import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/presentation/login/bloc/login_bloc/login_bloc.dart';

void main() {
  for (final zone in <String?>['Asia/Ho_Chi_Minh', null]) {
    test(
      'login forwards detected timezone $zone without blocking on unavailable detection',
      () async {
        final repository = _Repository();
        final bloc = LoginBloc(
          _SocialAuth(),
          repository,
          const NoopAnalyticsService(),
          deviceTimezoneService: _Detector(zone),
        );
        bloc.add(
          const LoginEvent.socialRequested(
            provider: SocialAuthProvider.google,
            language: 'en',
          ),
        );
        await bloc.stream.firstWhere(
          (state) => state.status == AppBlocStatus.success,
        );
        expect(repository.timezone, zone);
        await bloc.close();
      },
    );
  }
}

class _Detector extends DeviceTimezoneService {
  _Detector(this.zone);
  final String? zone;
  @override
  Future<String?> getCurrentTimezone() async => zone;
}

class _SocialAuth implements ISocialAuthService {
  @override
  Future<SocialSignInResult> signIn(SocialAuthProvider provider) async =>
      const SocialSignInResult(idToken: 'test-provider-token');
  @override
  Future<void> signOut() async {}
}

class _Repository implements IAuthRepository {
  String? timezone;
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
    this.timezone = timezone;
    return UserEntity(
      id: 'test-user',
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: language,
    );
  }

  @override
  Future<void> logout() async {}
}
