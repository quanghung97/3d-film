import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';
part 'auth_bloc.freezed.dart';

/// App-scoped authentication state that drives the GoRouter redirect.
///
/// On [AuthStartupRequested] the cold-start landing is resolved from local
/// cache alone — no network call gates app entry. A cached
/// [LocalAuthSession] emits `authenticated` immediately; with none, the
/// device-local `hasSeenOnboarding` flag decides Onboarding vs Welcome/Login.
///
/// Registered as a `@lazySingleton` so the single instance is provided once
/// at the app root and reused across every route.
@lazySingleton
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._authRepository, this._localAuthSession)
    : super(const AuthState.initial()) {
    on<AuthStartupRequested>(_onStartupRequested);
    on<AuthLoginSucceeded>(_onLoginSucceeded);
    on<AuthLoggedOut>(_onLoggedOut);
  }

  final IAuthRepository _authRepository;
  final LocalAuthSessionStore _localAuthSession;

  Future<void> _onStartupRequested(
    AuthStartupRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());

    final session = await _localAuthSession.read();
    if (session != null) {
      add(AuthEvent.loginSucceeded(session.cachedUser));
      return;
    }

    emit(const AuthState.unauthenticated());
  }

  Future<void> _onLoginSucceeded(
    AuthLoginSucceeded event,
    Emitter<AuthState> emit,
  ) async {
    // Check that user has complete onboarding before marking as authenticated.

    if (!event.user.hasCompletedOnboarding) {
      emit(const AuthState.onboardingRequired());
      return;
    }

    emit(AuthState.authenticated(event.user));
  }

  Future<void> _onLoggedOut(
    AuthLoggedOut event,
    Emitter<AuthState> emit,
  ) async {
    await _authRepository.logout();
    await _localAuthSession.clear();
    await _emitUnauthenticated(emit);
  }

  Future<void> _emitUnauthenticated(Emitter<AuthState> emit) async {
    emit(const AuthState.unauthenticated());
  }
}
