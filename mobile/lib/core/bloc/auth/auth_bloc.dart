import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/storage/secure_store.dart';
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
  AuthBloc(this._authRepository, this._localAuthSession, this._secureStore)
    : super(const AuthState.initial()) {
    on<AuthStartupRequested>(_onStartupRequested);
    on<AuthLoginSucceeded>(_onLoginSucceeded);
    on<AuthOnboardingSeen>(_onOnboardingSeen);
    on<AuthLoggedOut>(_onLoggedOut);
  }

  final IAuthRepository _authRepository;
  final LocalAuthSessionStore _localAuthSession;
  final SecureStore _secureStore;

  static const _hasSeenOnboardingKey = 'app.has_seen_onboarding';

  Future<void> _onStartupRequested(
    AuthStartupRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());

    final session = await _localAuthSession.read();
    if (session != null) {
      emit(AuthState.authenticated(session.cachedUser));
      return;
    }

    await _emitUnauthenticated(emit);
  }

  Future<void> _onLoginSucceeded(
    AuthLoginSucceeded event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthState.authenticated(event.user));
  }

  Future<void> _onOnboardingSeen(
    AuthOnboardingSeen event,
    Emitter<AuthState> emit,
  ) async {
    await _secureStore.write(_hasSeenOnboardingKey, 'true');
    final current = state;
    if (current is AuthUnauthenticated) {
      emit(const AuthState.unauthenticated(hasSeenOnboarding: true));
    }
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
    final hasSeenOnboarding = await _secureStore.read(_hasSeenOnboardingKey);
    emit(
      AuthState.unauthenticated(hasSeenOnboarding: hasSeenOnboarding == 'true'),
    );
  }
}
