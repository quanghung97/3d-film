import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/domain/user/i_user_repository.dart';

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
  AuthBloc(this._authRepository, this._localAuthSession, this._userRepository)
    : super(const AuthState.initial()) {
    on<AuthStartupRequested>(_onStartupRequested);
    on<AuthLoginSucceeded>(_onLoginSucceeded);
    on<AuthOnboardingSnapshotUpdated>(_onOnboardingSnapshotUpdated);
    on<AuthOnboardingSessionSaved>(_onOnboardingSessionSaved);
    on<AuthLoggedOut>(_onLoggedOut);
  }

  final IAuthRepository _authRepository;
  final LocalAuthSessionStore _localAuthSession;
  final IUserRepository _userRepository;

  Future<void> _onStartupRequested(
    AuthStartupRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());

    UserEntity? user;

    try {
      //* Fetch user data by API user/me
      user = await _userRepository.fetchMe();
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        emit(const AuthState.unauthenticated());
        return;
      }

      final session = await _localAuthSession.read();
      user = session?.cachedUser;
    }

    if (user != null) {
      add(AuthEvent.loginSucceeded(user));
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
      emit(AuthState.onboardingRequired(event.user));
      return;
    }

    emit(AuthState.authenticated(event.user));
  }

  void _onOnboardingSnapshotUpdated(
    AuthOnboardingSnapshotUpdated event,
    Emitter<AuthState> emit,
  ) {
    emit(AuthState.onboardingRequired(event.user));
  }

  void _onOnboardingSessionSaved(
    AuthOnboardingSessionSaved event,
    Emitter<AuthState> emit,
  ) {
    emit(AuthState.authenticated(event.session.user));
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

const mockUserStep1 = UserEntity(
  id: 'user_001',
  isNewUser: true,
  hasCompletedOnboarding: false,
  language: 'en',
  name: 'John Doe',
  gender: Gender.male,
  sexualOrientation: SexualOrientation.heterosexual,
);

final mockUserStep2 = mockUserStep1.copyWith(birthDate: DateTime(1995, 8, 20));

final mockUserStep3 = mockUserStep2.copyWith(
  birthCity: mockBirthPlace.city,
  birthLatitude: mockBirthPlace.latitude,
  birthLongitude: mockBirthPlace.longitude,
);

final mockUserStep4 = mockUserStep3.copyWith(
  birthTimeKnowledge: BirthTimeKnowledge.known,
  birthHour: 8,
  birthMinute: 30,
);

final mockUserStep5 = mockUserStep4.copyWith(
  interests: const [OnboardingInterest.spiritual],
);

final mockUserStep6 = mockUserStep5.copyWith(
  readingVoice: OnboardingReadingVoice.digitalSoulmate,
);

final mockUserStep7 = mockUserStep6.copyWith(
  readingLength: OnboardingReadingLengthEnum.brief,
);

final mockUserStep8 = mockUserStep7.copyWith(
  isNewUser: false,
  consentAccepted: true,
  hasCompletedOnboarding: true,
);

const mockBirthPlace = BirthPlaceEntity(
  placeId: 158874958,
  displayName: 'Hanoi, Vietnam',
  latitude: 21.028511,
  longitude: 105.804817,
  city: 'Hanoi',
  country: 'Vietnam',
);
