import 'package:astara/core/logging/app_talker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:astara/core/analytics/i_analytics_service.dart';
import 'package:astara/core/analytics/event_tracking_manager.dart';
import 'package:astara/core/auth/i_social_auth_service.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/services/device_timezone_service.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/auth/entities/social_auth_provider.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/auth/i_auth_repository.dart';

part 'login_event.dart';
part 'login_state.dart';
part 'login_bloc.freezed.dart';

/// Runs social login: gets a provider id token, exchanges it for a session,
/// and persists it through the repository. On success the screen forwards the
/// [UserEntity] to the app-scoped `AuthBloc`.
@injectable
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc(
    this._socialAuthService,
    this._authRepository,
    this._analytics, {
    DeviceTimezoneService? deviceTimezoneService,
  }) : // Keep the public parameter name for Injectable.
       // ignore: prefer_initializing_formals
       _deviceTimezoneService = deviceTimezoneService,
       super(const LoginState()) {
    on<LoginSocialRequested>(_onSocialRequested);
    on<LoginReactivationChosen>(_onReactivationChosen);
  }

  final ISocialAuthService _socialAuthService;
  final IAuthRepository _authRepository;
  final IAnalyticsService _analytics;
  final DeviceTimezoneService? _deviceTimezoneService;
  ({
    LoginSocialRequested request,
    SocialSignInResult credential,
    String? timezone,
  })?
  _pendingReactivation;

  Future<void> _onSocialRequested(
    LoginSocialRequested event,
    Emitter<LoginState> emit,
  ) async {
    if (state.status.isLoading || state.requiresReactivation) return;
    _pendingReactivation = null;
    emit(state.copyWith(status: AppBlocStatus.loading, error: null));
    try {
      final result = await _socialAuthService.signIn(event.provider);
      final timezone = await _deviceTimezoneService?.getCurrentTimezone();
      _pendingReactivation = (
        request: event,
        credential: result,
        timezone: timezone ?? event.timezone,
      );
      final user = await _authRepository.loginWithSocial(
        provider: event.provider,
        idToken: result.idToken,
        language: event.language,
        timezone: timezone ?? event.timezone,
        authorizationCode: result.authorizationCode,
        fullName: result.fullName,
      );
      _pendingReactivation = null;
      _reportSignIn(user, event.provider);
      emit(state.copyWith(status: AppBlocStatus.success, user: user));
    } on SocialSignInCancelledException catch (exception) {
      appTalker.info(
        'LoginBloc: social login cancelled by user',
        exception.toString(),
      );

      // The user dismissed the provider sheet: nothing failed, so return to
      // idle without an error for the screen to announce.
      emit(state.copyWith(status: AppBlocStatus.initial, error: null));
    } on AppFailure catch (failure) {
      if (failure.reason == AppFailureReason.accountReactivationRequired &&
          _pendingReactivation != null) {
        emit(
          state.copyWith(
            status: AppBlocStatus.initial,
            requiresReactivation: true,
            error: null,
          ),
        );
        return;
      }
      _pendingReactivation = null;
      emit(state.copyWith(status: AppBlocStatus.failure, error: failure));
    } catch (error) {
      _pendingReactivation = null;

      appTalker.error('LoginBloc: unexpected error during social login', error);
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

  Future<void> _onReactivationChosen(
    LoginReactivationChosen event,
    Emitter<LoginState> emit,
  ) async {
    final pending = _pendingReactivation;
    if (pending == null || !state.requiresReactivation) return;
    _pendingReactivation = null;
    if (!event.reactivate) {
      emit(
        state.copyWith(
          status: AppBlocStatus.initial,
          requiresReactivation: false,
          error: null,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: AppBlocStatus.loading,
        requiresReactivation: false,
        error: null,
      ),
    );
    try {
      final user = await _authRepository.loginWithSocial(
        provider: pending.request.provider,
        idToken: pending.credential.idToken,
        language: pending.request.language,
        timezone: pending.timezone,
        fullName: pending.credential.fullName,
        authorizationCode: pending.credential.authorizationCode,
        reactivateAccount: true,
      );
      _reportSignIn(user, pending.request.provider);
      emit(state.copyWith(status: AppBlocStatus.success, user: user));
    } on AppFailure catch (failure) {
      emit(state.copyWith(status: AppBlocStatus.failure, error: failure));
    } catch (_) {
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
    EventTrackingManager(_analytics).reportSignIn(user, provider);
  }
}
