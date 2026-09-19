import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';

part 'login_event.dart';
part 'login_state.dart';
part 'login_bloc.freezed.dart';

/// Runs social login: gets a provider id token, exchanges it for a session,
/// and persists it locally. On success the screen forwards the resolved
/// [UserEntity] to the app-scoped `AuthBloc`.
@injectable
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc(
    this._socialAuthService,
    this._authRepository,
    this._localAuthSession,
  ) : super(const LoginState()) {
    on<LoginSocialRequested>(_onSocialRequested);
  }

  final ISocialAuthService _socialAuthService;
  final IAuthRepository _authRepository;
  final LocalAuthSessionStore _localAuthSession;

  Future<void> _onSocialRequested(
    LoginSocialRequested event,
    Emitter<LoginState> emit,
  ) async {
    emit(state.copyWith(status: AppBlocStatus.loading, error: null));
    try {
      final result = await _socialAuthService.signIn(event.provider);
      final session = await _authRepository.loginWithSocial(
        provider: event.provider,
        idToken: result.idToken,
        language: event.language,
        timezone: event.timezone,
        authorizationCode: result.authorizationCode,
        fullName: result.fullName,
      );
      final resolvedSession = session.copyWith(
        user: session.user.copyWith(plan: session.entitlement.plan),
      );
      await _localAuthSession.save(resolvedSession);
      emit(
        state.copyWith(status: AppBlocStatus.success, session: resolvedSession),
      );
    } on SocialSignInCancelledException {
      // The user dismissed the provider sheet: nothing failed, so return to
      // idle without an error for the screen to announce.
      emit(state.copyWith(status: AppBlocStatus.initial, error: null));
    } on ApiException catch (e) {
      emit(state.copyWith(status: AppBlocStatus.failure, error: e));
    } catch (e) {
      // A native SDK fault (missing id token, misconfigured client) reaches
      // here. It is a genuine failure and must stay visible — classifying it
      // as a client error would hide it behind the cancellation path.
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          error: ApiException.error(e).copyWith(
            kind: ApiExceptionKind.unknown,
          ),
        ),
      );
    }
  }
}
