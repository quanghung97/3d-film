import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/analytics/analytics_event.dart';
import 'package:lifelight/core/analytics/analytics_param.dart';
import 'package:lifelight/core/analytics/analytics_reporting.dart';
import 'package:lifelight/core/analytics/analytics_user_property.dart';
import 'package:lifelight/core/analytics/analytics_value.dart';
import 'package:lifelight/core/analytics/i_analytics_service.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';

part 'login_event.dart';
part 'login_state.dart';
part 'login_bloc.freezed.dart';

/// Runs social login: gets a provider id token, exchanges it for a session,
/// and persists it through the repository. On success the screen forwards the
/// [UserEntity] to the app-scoped `AuthBloc`.
@injectable
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc(this._socialAuthService, this._authRepository, this._analytics)
    : super(const LoginState()) {
    on<LoginSocialRequested>(_onSocialRequested);
  }

  final ISocialAuthService _socialAuthService;
  final IAuthRepository _authRepository;
  final IAnalyticsService _analytics;

  Future<void> _onSocialRequested(
    LoginSocialRequested event,
    Emitter<LoginState> emit,
  ) async {
    emit(state.copyWith(status: AppBlocStatus.loading, error: null));
    try {
      final result = await _socialAuthService.signIn(event.provider);
      final user = await _authRepository.loginWithSocial(
        provider: event.provider,
        idToken: result.idToken,
        language: event.language,
        timezone: event.timezone,
        authorizationCode: result.authorizationCode,
        fullName: result.fullName,
      );
      _reportSignIn(user, event.provider);
      emit(state.copyWith(status: AppBlocStatus.success, user: user));
    } on SocialSignInCancelledException {
      // The user dismissed the provider sheet: nothing failed, so return to
      // idle without an error for the screen to announce.
      emit(state.copyWith(status: AppBlocStatus.initial, error: null));
    } on AppFailure catch (failure) {
      emit(state.copyWith(status: AppBlocStatus.failure, error: failure));
    } catch (_) {
      // A native SDK fault (missing id token, misconfigured client) reaches
      // here. It is a genuine failure and must stay visible, so it gets the
      // announced `unknown` reason rather than the silent `cancelled` one.
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          error: const AppFailure(AppFailureReason.unknown),
        ),
      );
    }
  }

  /// Sheet 1 #1 `sign_up` / #2 `login`, plus the Sheet 3 identity properties.
  ///
  /// Which of the two fires is decided by the backend's `isNewUser`, not by
  /// anything the client can infer: the same tapped button creates an account
  /// or resumes one, and only the exchange knows which happened.
  void _reportSignIn(UserEntity user, SocialAuthProvider provider) {
    final method = provider.analyticsValue;
    unawaited(
      _analytics.logEvent(
        user.isNewUser ? AnalyticsEvent.signUp : AnalyticsEvent.login,
        parameters: {AnalyticsParam.method: method},
      ),
    );
    unawaited(
      _analytics.setUserProperty(
        AnalyticsUserProperty.userId,
        AnalyticsValue.text(user.id),
      ),
    );
    unawaited(
      _analytics.setUserProperty(AnalyticsUserProperty.authMethod, method),
    );
    unawaited(
      _analytics.setUserProperty(
        AnalyticsUserProperty.plan,
        user.plan.analyticsValue,
      ),
    );
  }
}
