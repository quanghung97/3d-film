import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:astara/core/analytics/event_tracking_manager.dart';
import 'package:astara/core/auth/i_social_auth_service.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/constants/app_error_code_constants.dart';
import 'package:astara/core/notifications/push_notification_service.dart';
import 'package:astara/core/services/device_timezone_service.dart';
import 'package:astara/core/storage/film_opening_state.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/auth/i_auth_repository.dart';
import 'package:astara/domain/conversation/i_conversation_cache.dart';
import 'package:astara/domain/astrology/i_life_map_chart_cache.dart';
import 'package:astara/domain/film/i_film_playback_cache.dart';
import 'package:astara/domain/transit/i_upcoming_transit_cache.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';

import 'package:astara/domain/user/i_user_repository.dart';
import 'package:astara/shared/extensions/string_extensions.dart';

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
  AuthBloc(
    this._authRepository,
    this._localAuthSession,
    this._userRepository,
    this._paymentRepository, {
    IConversationCache? conversationCache,
    IUpcomingTransitCache? upcomingTransitCache,
    ILifeMapChartCache? lifeMapChartCache,
    IFilmPlaybackCache? filmPlaybackCache,
    ISocialAuthService? socialAuthService,
    PushNotificationService? pushNotificationService,
    DeviceTimezoneService? deviceTimezoneService,
    EventTrackingManager? eventTracking,
  })
    // Keep the public parameter name for Injectable while keeping the field
    // private to the auth coordinator.
    // ignore: prefer_initializing_formals
    : _conversationCache = conversationCache,
       // ignore: prefer_initializing_formals
       _upcomingTransitCache = upcomingTransitCache,
       // ignore: prefer_initializing_formals
       _lifeMapChartCache = lifeMapChartCache,
       // ignore: prefer_initializing_formals
       _filmPlaybackCache = filmPlaybackCache,
       // ignore: prefer_initializing_formals
       _socialAuthService = socialAuthService,
       // ignore: prefer_initializing_formals
       _pushNotificationService = pushNotificationService,
       // ignore: prefer_initializing_formals
       _deviceTimezoneService = deviceTimezoneService,
       // ignore: prefer_initializing_formals
       _eventTracking = eventTracking,
       super(const AuthState.initial()) {
    on<AuthStartupRequested>(_onStartupRequested);
    on<AuthLanguageSyncRequested>(_onLanguageSyncRequested);
    on<AuthLanguageRefreshRequested>(_onLanguageRefreshRequested);
    on<AuthTimezoneRefreshRequested>(_onTimezoneRefreshRequested);
    on<AuthEntitlementRefreshRequested>(_onEntitlementRefreshRequested);
    on<AuthEntitlementSnapshotReceived>(_onEntitlementSnapshotReceived);
    on<AuthEntitlementSnapshotApplied>(_onEntitlementSnapshotApplied);
    on<AuthLoginSucceeded>(_onLoginSucceeded);
    on<AuthUserUpdated>(_onUserUpdated);
    on<AuthOnboardingSnapshotUpdated>(_onOnboardingSnapshotUpdated);
    on<AuthOnboardingSessionSaved>(_onOnboardingSessionSaved);
    on<AuthLoggedOut>(_onLoggedOut);
    on<AuthSessionExpired>(_onSessionExpired);
    on<AuthDeleteAccount>(_onDeleteAccount);
  }

  final IAuthRepository _authRepository;
  final LocalAuthSessionStore _localAuthSession;
  final IUserRepository _userRepository;
  final IPaymentRepository _paymentRepository;
  final IConversationCache? _conversationCache;
  final IUpcomingTransitCache? _upcomingTransitCache;
  final ILifeMapChartCache? _lifeMapChartCache;
  final IFilmPlaybackCache? _filmPlaybackCache;
  final ISocialAuthService? _socialAuthService;
  final PushNotificationService? _pushNotificationService;
  final DeviceTimezoneService? _deviceTimezoneService;
  final EventTrackingManager? _eventTracking;

  /// Identifies work that may still write account caches during this login.
  int get cacheSessionRevision => _cacheSessionRevision;
  int _cacheSessionRevision = 0;
  bool get isEndingSession =>
      _sessionTeardownInProgress || _accountDeletionInProgress;

  AppLanguageChoice? _effectiveLanguage;
  int _languageSessionId = 0;
  int _languageIntent = 0;
  bool _languageSyncRunning = false;
  bool _languageSyncPending = false;
  int? _runningLanguageSessionId;
  bool _languageAdoptingSession = false;
  int _languageAckSequence = 0;
  int _languageAcknowledgementRevision = 0;
  AppLanguageChoice? _acknowledgedLanguage;

  void _invalidateLanguageSync() {
    ++_languageSessionId;
    _languageSyncPending = false;
    _languageAcknowledgementRevision = 0;
    _acknowledgedLanguage = null;
  }

  Future<void> _onLanguageSyncRequested(
    AuthLanguageSyncRequested event,
    Emitter<AuthState> emit,
  ) async {
    final changed = _effectiveLanguage != event.language;
    _effectiveLanguage = event.language;
    if (changed) ++_languageIntent;
    if (_languageSyncRunning &&
        !changed &&
        _runningLanguageSessionId == _languageSessionId) {
      return;
    }
    _languageSyncPending = true;
    await _drainLanguageSync(emit);
  }

  Future<void> _onLanguageRefreshRequested(
    AuthLanguageRefreshRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (_effectiveLanguage == null ||
        (_languageSyncRunning &&
            _runningLanguageSessionId == _languageSessionId)) {
      return;
    }
    _languageSyncPending = true;
    await _drainLanguageSync(emit);
  }

  Future<void> _drainLanguageSync(Emitter<AuthState> emit) async {
    if (_languageSyncRunning) return;
    _languageSyncRunning = true;
    try {
      while (_languageSyncPending && !emit.isDone && !isClosed) {
        _languageSyncPending = false;
        final language = _effectiveLanguage;
        final owner = state.user?.id;
        final sessionId = _languageSessionId;
        _runningLanguageSessionId = sessionId;
        final revision = _localAuthSession.sessionRevision;
        final intent = _languageIntent;
        bool current() =>
            !isClosed &&
            !isEndingSession &&
            !_languageAdoptingSession &&
            owner != null &&
            state.user?.id == owner &&
            sessionId == _languageSessionId &&
            revision == _localAuthSession.sessionRevision &&
            intent == _languageIntent &&
            _effectiveLanguage == language;
        if (language == null || owner == null || !current()) continue;
        try {
          final hasSession = await _localAuthSession.hasSession();
          if (!hasSession || !current() || emit.isDone) continue;
          final snapshot = await _userRepository.updateLanguage(
            language,
            isSessionCurrent: current,
          );
          if (!current() ||
              emit.isDone ||
              snapshot.id != owner ||
              snapshot.language != language.code) {
            continue;
          }
          try {
            final saved = await _localAuthSession.updateCachedLanguage(
              userId: owner,
              expectedRevision: revision,
              language: language,
              isCurrent: current,
            );
            if (!saved) continue;
          } on Object {
            // Account acknowledgement is still real when the optional cached
            // profile cannot be written; the independent local choice survives.
          }
          if (!current() || emit.isDone) continue;
          if (_acknowledgedLanguage != language) {
            _acknowledgedLanguage = language;
            _languageAcknowledgementRevision = ++_languageAckSequence;
          }
          switch (state) {
            case final AuthAuthenticated latest:
              emit(
                latest.copyWith(
                  user: latest.user.copyWith(language: language.code),
                  acknowledgedLanguage: language,
                  languageAcknowledgementRevision:
                      _languageAcknowledgementRevision,
                ),
              );
            case final AuthOnboardingRequired latest:
              emit(
                latest.copyWith(
                  user: latest.user.copyWith(language: language.code),
                  acknowledgedLanguage: language,
                  languageAcknowledgementRevision:
                      _languageAcknowledgementRevision,
                ),
              );
            default:
              break;
          }
        } on AppFailure catch (failure) {
          if (current() && failure.requiresSignOut) {
            add(AuthEvent.sessionExpired(_reasonFor(failure)));
          }
          // Ordinary failure keeps the choice/session and waits for a trigger.
        }
      }
    } finally {
      _languageSyncRunning = false;
    }
  }

  /// Called after the root's empty frame has disposed old Home controllers.
  /// Owner fences drain writes already in progress before the refreshed Home
  /// can read again. Conversation/paid data and credential revisions stay intact.
  Future<bool> clearLocalizedContentCaches({required String userId}) async {
    final revision = _localAuthSession.sessionRevision;
    bool current() =>
        !isClosed &&
        !isEndingSession &&
        state.user?.id == userId &&
        revision == _localAuthSession.sessionRevision;
    if (!current()) return false;
    try {
      await _upcomingTransitCache?.clearOwner(ownerUserId: userId);
    } on Object {
      /* Read-cache cleanup is best effort. */
    }
    if (!current()) return false;
    try {
      await _lifeMapChartCache?.clearOwner(ownerUserId: userId);
    } on Object {
      /* Independent of the other read cache. */
    }
    return current();
  }

  int _timezoneSessionId = 0;
  String? _confirmedTimezone;
  bool _timezoneRefreshRunning = false;
  bool _timezoneRefreshPending = false;

  void _invalidateTimezoneSync() {
    ++_timezoneSessionId;
    _confirmedTimezone = null;
    _timezoneRefreshPending = false;
  }

  bool _ownsTimezoneSync(int sessionId, String? userId) =>
      !isClosed &&
      !_accountDeletionInProgress &&
      !_sessionTeardownInProgress &&
      sessionId == _timezoneSessionId &&
      state.user?.id == userId;

  Future<void> _onTimezoneRefreshRequested(
    AuthTimezoneRefreshRequested event,
    Emitter<AuthState> emit,
  ) async {
    final detector = _deviceTimezoneService;
    if (detector == null ||
        _accountDeletionInProgress ||
        _sessionTeardownInProgress) {
      return;
    }
    _timezoneRefreshPending = true;
    if (_timezoneRefreshRunning) return;
    _timezoneRefreshRunning = true;
    try {
      while (_timezoneRefreshPending && !emit.isDone && !isClosed) {
        _timezoneRefreshPending = false;
        final sessionId = _timezoneSessionId;
        final sessionRevision = _localAuthSession.sessionRevision;
        final userId = state.user?.id;
        bool isSessionCurrent() =>
            _ownsTimezoneSync(sessionId, userId) &&
            sessionRevision == _localAuthSession.sessionRevision;
        final timezone = await detector.getCurrentTimezone();
        if (emit.isDone || !isSessionCurrent()) continue;
        if (userId == null ||
            timezone == null ||
            timezone == _confirmedTimezone) {
          continue;
        }
        final hasSession = await _localAuthSession.hasSession();
        if (!hasSession || emit.isDone || !isSessionCurrent()) {
          continue;
        }
        try {
          final snapshot = await _userRepository.updateTimezone(
            timezone,
            isSessionCurrent: isSessionCurrent,
          );
          if (emit.isDone || !isSessionCurrent()) continue;
          final savedTimezone = snapshot.timezone;
          if (snapshot.id != userId || savedTimezone == null) continue;
          _confirmedTimezone = savedTimezone;
          // A late response must not replace newer profile or entitlement data.
          switch (state) {
            case final AuthAuthenticated current:
              emit(
                current.copyWith(
                  user: current.user.copyWith(timezone: savedTimezone),
                ),
              );
            case final AuthOnboardingRequired current:
              emit(
                current.copyWith(
                  user: current.user.copyWith(timezone: savedTimezone),
                ),
              );
            default:
              break;
          }
        } on AppFailure catch (failure) {
          if (!isSessionCurrent()) continue;
          if (failure.requiresSignOut) {
            add(AuthEvent.sessionExpired(_reasonFor(failure)));
          }
          // Keep the previous acknowledgement; a future foreground trigger retries.
        }
      }
    } finally {
      _timezoneRefreshRunning = false;
    }
  }

  int _entitlementRequestId = 0;

  // On cold start, /users/me may already say Free before the payment snapshot
  // confirms why. Retain the same account's previous cached tier until then.
  ({String ownerId, int revision, PaymentPlan plan})?
  _startupEntitlementBaseline;

  bool _ownsEntitlementRequest(int requestId, String userId, int revision) =>
      !isClosed &&
      !isEndingSession &&
      requestId == _entitlementRequestId &&
      state.user?.id == userId &&
      revision == _localAuthSession.sessionRevision;

  /// The user whose device token is already registered, so a re-emission of
  /// `authenticated` does not re-POST it. Cleared on teardown.
  String? _pushRegisteredForUserId;

  /// Blocks stale auth work while an account deletion is tearing down the
  /// session. The server revokes the bearer token as part of deletion, so a
  /// concurrent 401 must not start a second teardown.
  bool _accountDeletionInProgress = false;

  /// Prevents user-initiated logout and forced session expiry from tearing
  /// down the same session concurrently and emitting two auth transitions.
  bool _sessionTeardownInProgress = false;

  Future<void> _onStartupRequested(
    AuthStartupRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (_accountDeletionInProgress) return;
    _startupEntitlementBaseline = null;

    _invalidateTimezoneSync();
    _invalidateLanguageSync();
    final startupSession = _languageSessionId;
    final startupRevision = _localAuthSession.sessionRevision;
    bool startupCurrent() =>
        !emit.isDone &&
        !isEndingSession &&
        startupSession == _languageSessionId &&
        startupRevision == _localAuthSession.sessionRevision;
    final previousOwnerId = state.user?.id;
    emit(const AuthState.loading());

    UserEntity? user;
    final session = await _localAuthSession.read();
    if (!startupCurrent()) return;

    try {
      if (!(session?.accessToken ?? '').isNullOrEmpty) {
        user = await _userRepository.fetchMe();
        if (!startupCurrent()) return;
        _confirmedTimezone = user.timezone;
      } else {
        user = session?.cachedUser;
      }
    } on AppFailure catch (e) {
      if (!startupCurrent()) return;
      if (e.requiresSignOut) {
        await _clearOwnerCaches(previousOwnerId ?? session?.cachedUser.id);
        if (!startupCurrent()) return;
        emit(_unauthenticatedFor(e));
        return;
      }
      user = session?.cachedUser;
    }

    if (!startupCurrent()) return;

    if (user case final currentUser?) {
      await _clearOwnerCachesIfAccountChanged(previousOwnerId, currentUser.id);
      if (!startupCurrent()) return;
      _acknowledgedLanguage = AppLanguageChoice.fromCode(currentUser.language);
      if (session?.cachedUser.id == currentUser.id) {
        _startupEntitlementBaseline = (
          ownerId: currentUser.id,
          revision: startupRevision,
          plan: session!.cachedUser.plan,
        );
      }
      _emitUserState(emit, currentUser, isColdStartSession: true);
      add(const AuthEvent.entitlementRefreshRequested());
      add(const AuthEvent.timezoneRefreshRequested());
      add(const AuthEvent.languageRefreshRequested());
      return;
    }

    await _clearOwnerCaches(previousOwnerId);
    if (!startupCurrent()) return;
    emit(const AuthState.unauthenticated());
    add(const AuthEvent.timezoneRefreshRequested());
    add(const AuthEvent.languageRefreshRequested());
  }

  Future<void> _onEntitlementRefreshRequested(
    AuthEntitlementRefreshRequested event,
    Emitter<AuthState> emit,
  ) async {
    final user = state.user;
    if (user == null || isEndingSession) return;
    // Home and Ask can request the same initial hydration in one frame.
    // Known-snapshot refreshes remain latest-request-wins.
    if (state.paymentState == null && state.isRefreshingEntitlement) return;

    final requestId = ++_entitlementRequestId;
    final userId = user.id;
    final revision = _localAuthSession.sessionRevision;
    _emitUserState(emit, user, isRefreshingEntitlement: true);
    try {
      final snapshot = await _paymentRepository.getEntitlement();
      if (emit.isDone ||
          !_ownsEntitlementRequest(requestId, userId, revision)) {
        return;
      }
      add(
        AuthEvent.entitlementSnapshotReceived(
          userId: userId,
          requestId: requestId,
          snapshot: snapshot,
        ),
      );
    } on AppFailure catch (error) {
      if (emit.isDone ||
          !_ownsEntitlementRequest(requestId, userId, revision)) {
        return;
      }
      if (error.requiresSignOut) {
        final clearing = _localAuthSession.clear();
        final clearedRevision = _localAuthSession.sessionRevision;
        await clearing;
        if (emit.isDone ||
            !_ownsEntitlementRequest(requestId, userId, clearedRevision)) {
          return;
        }
        await _clearOwnerCaches(userId);
        if (emit.isDone ||
            !_ownsEntitlementRequest(requestId, userId, clearedRevision)) {
          return;
        }
        emit(_unauthenticatedFor(error));
        return;
      }
      _emitUserState(emit, user, entitlementRefreshError: error);
    }
  }

  Future<void> _onEntitlementSnapshotReceived(
    AuthEntitlementSnapshotReceived event,
    Emitter<AuthState> emit,
  ) async {
    final revision = _localAuthSession.sessionRevision;
    if (!_ownsEntitlementRequest(event.requestId, event.userId, revision)) {
      return;
    }
    final user = state.user;
    if (user == null) return;

    final updatedUser = _userWithEntitlement(user, event.snapshot);
    try {
      await _localAuthSession.updateCachedUser(updatedUser);
    } catch (_) {
      // The verified snapshot remains authoritative in memory for this session.
    }
    if (emit.isDone ||
        !_ownsEntitlementRequest(event.requestId, event.userId, revision)) {
      return;
    }
    _reportEntitlementDrop(user, event.snapshot);
    _emitUserState(emit, updatedUser, paymentState: event.snapshot);
  }

  Future<void> _onEntitlementSnapshotApplied(
    AuthEntitlementSnapshotApplied event,
    Emitter<AuthState> emit,
  ) async {
    final user = state.user;
    if (user == null || isEndingSession) return;

    final requestId = ++_entitlementRequestId;
    final revision = _localAuthSession.sessionRevision;
    final updatedUser = _userWithEntitlement(user, event.snapshot);
    try {
      await _localAuthSession.updateCachedUser(updatedUser);
    } catch (_) {
      // The verified snapshot remains authoritative in memory for this session.
    }
    if (emit.isDone || !_ownsEntitlementRequest(requestId, user.id, revision)) {
      return;
    }
    _reportEntitlementDrop(user, event.snapshot);
    _emitUserState(emit, updatedUser, paymentState: event.snapshot);
  }

  void _reportEntitlementDrop(
    UserEntity user,
    PaymentStateSnapshotEntity snapshot,
  ) {
    final startup = _startupEntitlementBaseline;
    _startupEntitlementBaseline = null;
    final cachedPlan =
        startup != null &&
            startup.ownerId == user.id &&
            startup.revision == _localAuthSession.sessionRevision
        ? startup.plan
        : null;
    final previousPlan =
        state.paymentState?.entitlement.plan ??
        (user.plan == PaymentPlan.pro ? user.plan : cachedPlan ?? user.plan);
    if (previousPlan == PaymentPlan.pro &&
        snapshot.entitlement.plan == PaymentPlan.free &&
        snapshot.subscription?.status == StoreSubscriptionStatus.expired) {
      unawaited(_eventTracking?.reportSubscriptionDropped(previousPlan));
    }
  }

  UserEntity _userWithEntitlement(
    UserEntity user,
    PaymentStateSnapshotEntity snapshot,
  ) => user.copyWith(plan: snapshot.entitlement.plan);

  void _emitUserState(
    Emitter<AuthState> emit,
    UserEntity user, {
    PaymentStateSnapshotEntity? paymentState,
    AppFailure? entitlementRefreshError,
    bool? isColdStartSession,
    bool isRefreshingEntitlement = false,
  }) {
    if (emit.isDone || isEndingSession) return;
    if (_acknowledgedLanguage != null && state.user?.id == user.id) {
      user = user.copyWith(language: _acknowledgedLanguage!.code);
    }
    final shouldUseColdStartProfileCheck =
        isColdStartSession ??
        switch (state) {
          AuthOnboardingRequired(:final isColdStartSession) =>
            isColdStartSession,
          _ => false,
        };

    // A refresh keeps the previous snapshot on screen while it runs, so the
    // quota copy does not blank out between two known-good values.
    final resolvedPaymentState = paymentState ?? state.paymentState;

    if (!user.hasCompletedOnboarding || user.needsBirthTimeCompletion) {
      emit(
        AuthState.onboardingRequired(
          user,
          languageAcknowledgementRevision: _languageAcknowledgementRevision,
          acknowledgedLanguage: _acknowledgedLanguage,
          paymentState: resolvedPaymentState,
          entitlementRefreshError: entitlementRefreshError,
          isColdStartSession: shouldUseColdStartProfileCheck,
          isRefreshingEntitlement: isRefreshingEntitlement,
        ),
      );
      return;
    }

    // A usable session exists from here on, so the device can be registered
    // for push. Guarded by user id — this method re-runs on every entitlement
    // refresh (see _registerPushTokenFor).
    _registerPushTokenFor(user.id);

    emit(
      AuthState.authenticated(
        user,
        languageAcknowledgementRevision: _languageAcknowledgementRevision,
        acknowledgedLanguage: _acknowledgedLanguage,
        paymentState: resolvedPaymentState,
        entitlementRefreshError: entitlementRefreshError,
        isRefreshingEntitlement: isRefreshingEntitlement,
      ),
    );
  }

  Future<void> _onLoginSucceeded(
    AuthLoginSucceeded event,
    Emitter<AuthState> emit,
  ) async {
    _accountDeletionInProgress = false;
    _sessionTeardownInProgress = false;
    _startupEntitlementBaseline = null;
    _languageAdoptingSession = true;

    ++_entitlementRequestId;
    _invalidateTimezoneSync();
    _invalidateLanguageSync();
    _confirmedTimezone = event.user.timezone;
    // Login adopts the already rendered local language; server synchronization
    // must not treat that same choice as a new UI-language change.
    _acknowledgedLanguage = _effectiveLanguage;
    final adoptionSession = _languageSessionId;
    final adoptionRevision = _localAuthSession.sessionRevision;
    await _clearOwnerCachesIfAccountChanged(state.user?.id, event.user.id);
    if (emit.isDone ||
        isEndingSession ||
        adoptionSession != _languageSessionId ||
        adoptionRevision != _localAuthSession.sessionRevision) {
      if (adoptionSession == _languageSessionId) {
        _languageAdoptingSession = false;
      }
      return;
    }
    _emitUserState(emit, event.user, isColdStartSession: false);
    _languageAdoptingSession = false;
    add(const AuthEvent.timezoneRefreshRequested());
    add(const AuthEvent.languageRefreshRequested());
  }

  Future<void> _onUserUpdated(
    AuthUserUpdated event,
    Emitter<AuthState> emit,
  ) async {
    if (state case final AuthAuthenticated current) {
      if (event.user != null) {
        if (event.user!.id != current.user.id) return;
        final revision = _localAuthSession.sessionRevision;
        await _localAuthSession.updateCachedUser(event.user!);
        if (emit.isDone ||
            isEndingSession ||
            revision != _localAuthSession.sessionRevision) {
          return;
        }
        if (state case final AuthAuthenticated latest
            when latest.user.id == current.user.id) {
          emit(
            latest.copyWith(
              user: event.user!.copyWith(
                language: _acknowledgedLanguage?.code ?? event.user!.language,
              ),
            ),
          );
        }
      }
    }

    if (event.user == null && state.isAuthenticated) {
      final revision = _localAuthSession.sessionRevision;
      final user = await _userRepository.fetchMe();
      if (emit.isDone ||
          isEndingSession ||
          revision != _localAuthSession.sessionRevision) {
        return;
      }
      await _localAuthSession.updateCachedUser(user);
      if (emit.isDone ||
          isEndingSession ||
          revision != _localAuthSession.sessionRevision) {
        return;
      }
      emit(
        (state as AuthAuthenticated).copyWith(
          user: user.copyWith(
            language: _acknowledgedLanguage?.code ?? user.language,
          ),
        ),
      );
    }
  }

  void _onOnboardingSnapshotUpdated(
    AuthOnboardingSnapshotUpdated event,
    Emitter<AuthState> emit,
  ) {
    final user = event.user;
    // A verified birth time finishes a legacy journal onboarding without a new
    // session, so its snapshot adopts the existing session directly.
    if (user.hasCompletedOnboarding && !user.needsBirthTimeCompletion) {
      _emitUserState(emit, user, isColdStartSession: false);
      return;
    }
    emit(
      AuthState.onboardingRequired(
        event.user.copyWith(
          language: _acknowledgedLanguage?.code ?? event.user.language,
        ),
        languageAcknowledgementRevision: _languageAcknowledgementRevision,
        acknowledgedLanguage: _acknowledgedLanguage,
        paymentState: state.paymentState,
        isRefreshingEntitlement: state.isRefreshingEntitlement,
        isColdStartSession:
            state is AuthOnboardingRequired &&
            (state as AuthOnboardingRequired).isColdStartSession,
      ),
    );
  }

  Future<void> _onOnboardingSessionSaved(
    AuthOnboardingSessionSaved event,
    Emitter<AuthState> emit,
  ) async {
    _accountDeletionInProgress = false;
    _sessionTeardownInProgress = false;
    _startupEntitlementBaseline = null;

    _languageAdoptingSession = true;
    _invalidateTimezoneSync();
    _invalidateLanguageSync();
    final user = event.user;
    _confirmedTimezone = user.timezone;
    final adoptionSession = _languageSessionId;
    final adoptionRevision = _localAuthSession.sessionRevision;
    await _clearOwnerCachesIfAccountChanged(state.user?.id, user.id);
    if (emit.isDone ||
        isEndingSession ||
        adoptionSession != _languageSessionId ||
        adoptionRevision != _localAuthSession.sessionRevision) {
      if (adoptionSession == _languageSessionId) {
        _languageAdoptingSession = false;
      }
      return;
    }
    _emitUserState(emit, user, isColdStartSession: false);
    _languageAdoptingSession = false;
    add(const AuthEvent.timezoneRefreshRequested());
    add(const AuthEvent.languageRefreshRequested());
  }

  Future<void> _onLoggedOut(
    AuthLoggedOut event,
    Emitter<AuthState> emit,
  ) async {
    if (_sessionTeardownInProgress || state is AuthUnauthenticated) return;
    _sessionTeardownInProgress = true;
    ++_cacheSessionRevision;
    _invalidateTimezoneSync();
    _invalidateLanguageSync();

    if (state is AuthAuthenticated) {
      emit(
        (state as AuthAuthenticated).copyWith(
          logoutStatus: AppBlocStatus.loading,
          logoutError: null,
        ),
      );
    }
    var ownerId = state.user?.id;
    try {
      if (ownerId == null) {
        try {
          ownerId = (await _localAuthSession.read())?.cachedUser.id;
        } catch (_) {
          // A malformed cached profile must not prevent remote logout.
        }
      }
      // The backend revokes the bearer on logout, so unregister first.
      await _unregisterPushToken();
      if (await _localAuthSession.hasSession()) {
        await _authRepository.logout();
      }
    } on AppFailure {
      // A network/server failure must not keep the user signed in locally.
    } finally {
      await _clearAllDataAndLogout(ownerId, emit, reason: event.reason);
    }
  }

  /// Tears down a session the backend has already rejected.
  ///
  /// Unlike [_onLoggedOut] this never calls the logout endpoint: the
  /// credential is dead, so the call could only earn another 401. The reason
  /// carries the backend's own code so the user is told their session ended
  /// rather than that they signed out successfully.
  Future<void> _onSessionExpired(
    AuthSessionExpired event,
    Emitter<AuthState> emit,
  ) async {
    if (_accountDeletionInProgress ||
        _sessionTeardownInProgress ||
        state is AuthUnauthenticated) {
      return;
    }
    _sessionTeardownInProgress = true;
    ++_cacheSessionRevision;
    _invalidateTimezoneSync();
    _invalidateLanguageSync();

    var ownerId = state.user?.id;
    if (ownerId == null) {
      try {
        ownerId = (await _localAuthSession.read())?.cachedUser.id;
      } catch (_) {
        // A malformed cached profile must not prevent the teardown.
      }
    }

    await _unregisterPushToken();
    await _clearAllDataAndLogout(
      ownerId,
      emit,
      reason: event.code ?? AppErrorCodeConstants.sessionExpiredReason,
    );
  }

  Future<void> _onDeleteAccount(
    AuthDeleteAccount event,
    Emitter<AuthState> emit,
  ) async {
    if (_accountDeletionInProgress) return;
    _accountDeletionInProgress = true;
    _invalidateTimezoneSync();
    _invalidateLanguageSync();

    if (state is AuthAuthenticated) {
      emit(
        (state as AuthAuthenticated).copyWith(
          deleteAccountStatus: AppBlocStatus.loading,
          deleteAccountError: null,
        ),
      );
    }
    var ownerId = state.user?.id;
    try {
      if (ownerId == null) {
        try {
          ownerId = (await _localAuthSession.read())?.cachedUser.id;
        } catch (_) {
          // A malformed cached profile must not prevent remote account deletion.
        }
      }

      await _userRepository.deleteAccount();
      unawaited(_eventTracking?.reportAccountDeleted());
      ++_cacheSessionRevision;
      try {
        await _pushNotificationService?.deleteCurrentToken();
      } catch (_) {
        // A native token failure must not strand a deleted account locally.
      }

      await _clearAllDataAndLogout(
        ownerId,
        emit,
        reason: AppErrorCodeConstants.deleteAccountReason,
      );
    } on AppFailure catch (e) {
      _accountDeletionInProgress = false;
      if (state is AuthAuthenticated) {
        emit(
          (state as AuthAuthenticated).copyWith(
            deleteAccountStatus: AppBlocStatus.failure,
            deleteAccountError: e,
          ),
        );
      }
    } catch (_) {
      _accountDeletionInProgress = false;
      // Backstop for a failure that never reached the repository boundary. The
      // cause is not a typed AppFailure, so deleteAccountError
      // is deliberately NOT set — the UI falls back to a generic message rather
      // than a fabricated or stale one. It cannot go stale: the `loading` emit
      // at the top of this handler already resets it each attempt (Freezed's
      // generated copyWith uses a sentinel, so an explicit null really clears).
      //
      // The status must still resolve out of `loading` so the user is never
      // stranded on an indeterminate spinner not knowing whether the account
      // was deleted. Session and local data are preserved, same as above.
      if (state is AuthAuthenticated) {
        emit(
          (state as AuthAuthenticated).copyWith(
            deleteAccountStatus: AppBlocStatus.failure,
          ),
        );
      }
    }
  }

  Future<void> _clearAllDataAndLogout(
    String? ownerId,
    Emitter<AuthState> emit, {
    required String reason,
  }) async {
    _pushRegisteredForUserId = null;
    try {
      await _localAuthSession.clear();
    } catch (_) {
      // A storage failure must not skip account cache cleanup or sign-out.
    } finally {
      try {
        await FilmOpeningState.clear();
      } catch (_) {
        // Film playback state must not block account sign-out.
      }
      await _clearProviderSession();
      await _clearOwnerCaches(ownerId);
      await _emitUnauthenticated(emit, reason: reason);
    }
  }

  /// Registers this device for push against [userId], once per signed-in user.
  ///
  /// Driven by the user id rather than by state type: `_emitUserState` re-emits
  /// `authenticated` on every entitlement refresh, and registering there
  /// unguarded would re-POST the token on each one. Keying on the id still
  /// covers the cases that matter — cold start (which restores a session
  /// without a login event), fresh login, and account switch.
  void _registerPushTokenFor(String userId) {
    if (_pushRegisteredForUserId == userId) return;
    _pushRegisteredForUserId = userId;
    unawaited(_registerPushToken());
  }

  Future<void> _registerPushToken() async {
    try {
      await _pushNotificationService?.registerCurrentToken();
    } catch (_) {
      // Best effort: losing push must not affect the user's session state.
    }
  }

  /// Stops push delivery to this device for the departing session.
  Future<void> _unregisterPushToken() async {
    try {
      await _pushNotificationService?.unregisterCurrentToken();
    } catch (_) {
      // Best effort: a failure must not keep the user signed in locally. The
      // server prunes the row when FCM reports the token dead.
    }
  }

  /// Drops the native provider session so the next sign-in can choose a
  /// different account instead of silently reusing the cached one.
  Future<void> _clearProviderSession() async {
    try {
      await _socialAuthService?.signOut();
    } catch (_) {
      // Best effort: a provider SDK failure must not keep the user signed in
      // locally, and the app's own tokens are already cleared above.
    }
  }

  Future<void> _clearOwnerCachesIfAccountChanged(
    String? previousOwnerId,
    String nextOwnerId,
  ) async {
    if (previousOwnerId != null && previousOwnerId != nextOwnerId) {
      ++_cacheSessionRevision;
      await _clearOwnerCaches(previousOwnerId);
    }
  }

  /// Removes the owner's cached conversations, transits, charts and Film.
  Future<void> _clearOwnerCaches(String? ownerId) async {
    if (ownerId == null || ownerId.isEmpty) return;
    try {
      await _conversationCache?.clearOwner(ownerUserId: ownerId);
    } catch (_) {
      // Cache cleanup is best effort and must not block auth state changes.
    }
    try {
      await _upcomingTransitCache?.clearOwner(ownerUserId: ownerId);
    } catch (_) {
      // Same as above, and independent of it.
    }
    try {
      await _lifeMapChartCache?.clearOwner(ownerUserId: ownerId);
    } catch (_) {
      // A different cache's failure must not prevent period-cache cleanup.
    }
    try {
      await _filmPlaybackCache?.clearOwner(ownerUserId: ownerId);
    } catch (_) {
      // Independent of the other owner caches.
    }
  }

  Future<void> _emitUnauthenticated(
    Emitter<AuthState> emit, {
    required String reason,
  }) async {
    emit(AuthState.unauthenticated(reason: reason));
  }

  /// The unauthenticated state for a 401 raised inside this bloc.
  ///
  /// Carries the same reason the token interceptor reports for the same dead
  /// session, so the two teardown paths produce one equal state — which the
  /// bloc collapses into a single emission, and therefore a single redirect.
  AuthState _unauthenticatedFor(AppFailure failure) =>
      AuthState.unauthenticated(reason: _reasonFor(failure));

  /// The sign-out reason sentinel for [failure].
  ///
  /// The interceptor reports this channel as the backend's own code, so the two
  /// teardown paths must agree on the same string for the same dead session —
  /// otherwise the bloc emits two unequal states and the user gets two
  /// redirects. A failure with no session-specific reason falls back to the
  /// generic expired sentinel, exactly as a null code did.
  static String _reasonFor(AppFailure failure) => switch (failure.reason) {
    AppFailureReason.invalidSession => AppErrorCodeConstants.invalidSession,
    AppFailureReason.expiredSession =>
      AppErrorCodeConstants.invalidRefreshToken,
    AppFailureReason.revokedSession => AppErrorCodeConstants.sessionRevoked,
    _ => AppErrorCodeConstants.sessionExpiredReason,
  };
}
