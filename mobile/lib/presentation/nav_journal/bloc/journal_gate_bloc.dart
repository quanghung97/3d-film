import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/core/analytics/analytics_events.dart';
import 'package:lifelight/core/analytics/i_analytics_service.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/core/constants/app_error_code_constants.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:injectable/injectable.dart';

part 'journal_gate_event.dart';
part 'journal_gate_state.dart';

/// Gates journal access behind the PIN set/unlock/lock/forgot-PIN state
/// machine (Flow G, brainstorm §3): `checking → needSetPin → confirmPin →
/// unlocked`, `checking → needUnlock → {unlocked, locked, reauth}`,
/// `locked/needUnlock → reauth → needSetPin(isReset)`.
///
/// ## What "checking" actually does
///
/// It probes a guarded journal endpoint (`getEntries(page: 1, limit: 1)`)
/// and reads the outcome off `ApiException`, per
/// `contracts/journal/wire-golden.json` / `journal.service.ts`
/// `assertUnlocked()`:
/// - success → [JournalGateUnlocked]
/// - `VAL-001` / `reason: journal_pin_required` → [JournalGateNeedSetPin]
///   (no hash set yet)
/// - `AUTH-013` → [JournalGateNeedUnlock] (hash set, session not unlocked —
///   an ordinary re-lock, e.g. after the 15-minute idle window)
/// - `AUTH-004` → [JournalGateLocked] (too many wrong attempts; `lockedUntil`
///   comes off the exception)
///
/// This used to be unsafe: `assertUnlocked()` threw `AUTH-001` for the
/// "not unlocked yet" case, which is also the code
/// `AppErrorCodeConstants.requiresForceLogout` uses — so probing before
/// unlock force-logged the whole app out. The backend now throws the
/// dedicated `AUTH-013` for that case (deliberately excluded from
/// `requiresForceLogout`, mapped to `ApiExceptionKind.locked` rather than
/// `unauthorized`), so the probe is safe. See the regression test asserting
/// AUTH-013 never reaches a logout path.
@injectable
class JournalGateBloc extends Bloc<JournalGateEvent, JournalGateState> {
  JournalGateBloc(
    this._journalRepository,
    this._socialAuthService,
    this._authRepository,
    this._authBloc,
    this._localAuthSession,
    this._analytics,
  ) : super(const JournalGateChecking()) {
    on<JournalGateStarted>(_onStarted);
    on<JournalGatePinDigitEntered>(_onDigitEntered);
    on<JournalGatePinDeletePressed>(_onDeletePressed);
    on<JournalGateForgotPinRequested>(_onForgotPinRequested);
    on<JournalGateReauthRequested>(_onReauthRequested);
    on<JournalGateSuccessAcknowledged>(_onSuccessAcknowledged);
    on<JournalGateLockCountdownTicked>(_onLockCountdownTicked);
  }

  final IJournalRepository _journalRepository;
  final ISocialAuthService _socialAuthService;
  final IAuthRepository _authRepository;
  final AuthBloc _authBloc;
  final LocalAuthSessionStore _localAuthSession;
  final IAnalyticsService _analytics;

  Timer? _lockTimer;

  static const int _pinLength = AppConstants.pinSetupMaxLength;

  Future<void> _onStarted(
    JournalGateStarted event,
    Emitter<JournalGateState> emit,
  ) async {
    emit(const JournalGateChecking());
    try {
      await _journalRepository.getEntries(limit: 1);
      if (emit.isDone) return;
      emit(const JournalGateUnlocked());
    } on ApiException catch (e) {
      if (emit.isDone) return;
      if (e.code == AppErrorCodeConstants.journalUnlockRequired) {
        emit(const JournalGateNeedUnlock());
        return;
      }
      if (e.code == AppErrorCodeConstants.journalTemporarilyLocked) {
        _startLockCountdown(e.lockedUntil ?? DateTime.now().toUtc(), emit);
        return;
      }
      if (e.code == AppErrorCodeConstants.validationFailed &&
          e.meta['reason'] == 'journal_pin_required') {
        emit(const JournalGateNeedSetPin());
        return;
      }
      // An ambiguous/unexpected failure (network hiccup, AUTH-001 dead
      // session already handled globally by `TokenInterceptor`, ...)
      // defaults to the set-PIN screen rather than getting stuck on
      // `checking`. If a PIN turns out to already be set, `setPin`'s own
      // `journal_pin_already_set` response reconciles this — see
      // `_submitPin`.
      emit(JournalGateNetworkError(error: e));
    }
  }

  Future<void> _onDigitEntered(
    JournalGatePinDigitEntered event,
    Emitter<JournalGateState> emit,
  ) async {
    final digit = event.digit.toString();
    switch (state) {
      case final JournalGateNeedSetPin s:
        if (s.submitting || s.pin.length >= _pinLength) return;
        final pin = s.pin + digit;
        if (pin.length < _pinLength) {
          emit(JournalGateNeedSetPin(pin: pin, isReset: s.isReset));
          return;
        }
        emit(JournalGateConfirmPin(firstPin: pin, isReset: s.isReset));

      case final JournalGateConfirmPin s:
        if (s.submitting || s.pin.length >= _pinLength) return;
        final pin = s.pin + digit;
        if (pin.length < _pinLength) {
          emit(
            JournalGateConfirmPin(
              firstPin: s.firstPin,
              pin: pin,
              isReset: s.isReset,
            ),
          );
          return;
        }
        if (pin != s.firstPin) {
          emit(
            JournalGateNeedSetPin(
              isReset: s.isReset,
              error: ApiException.customError(
                code: AppErrorCodeConstants.validationFailed,
                meta: const {'reason': 'pin_mismatch'},
              ),
            ),
          );
          return;
        }
        await _submitPin(pin: pin, isReset: s.isReset, emit: emit);

      case final JournalGateNeedUnlock s:
        if (s.submitting || s.pin.length >= _pinLength) return;
        final pin = s.pin + digit;
        if (pin.length < _pinLength) {
          emit(JournalGateNeedUnlock(pin: pin));
          return;
        }
        await _submitUnlock(pin: pin, emit: emit);

      default:
        return;
    }
  }

  Future<void> _submitPin({
    required String pin,
    required bool isReset,
    required Emitter<JournalGateState> emit,
  }) async {
    emit(
      JournalGateConfirmPin(
        firstPin: pin,
        pin: pin,
        isReset: isReset,
        submitting: true,
      ),
    );
    try {
      if (isReset) {
        await _journalRepository.resetPin(pin: pin, confirmPin: pin);
      } else {
        await _journalRepository.setPin(pin: pin, confirmPin: pin);
      }
      if (emit.isDone) return;
      if (!isReset) {
        // Activation KPI (`10-event-tracking.md`). A reset replaces an
        // existing PIN, so it is not an activation and deliberately does not
        // fire here.
        unawaited(_analytics.logEvent(AnalyticsEvents.journalPinSet));
      }
      emit(const JournalGateSuccess());
    } on ApiException catch (e) {
      if (emit.isDone) return;
      if (!isReset &&
          e.code == AppErrorCodeConstants.validationFailed &&
          e.meta['reason'] == 'journal_pin_already_set') {
        // The `checking` probe can be stale by the time this submits (e.g.
        // set on another device in between) — reconcile instead of
        // surfacing a confusing "already set" failure.
        emit(const JournalGateNeedUnlock());
        return;
      }
      if (isReset &&
          e.code == AppErrorCodeConstants.accessRestricted &&
          e.meta['reason'] == 'reauth_required') {
        // `resetPin` requires a re-auth stamped within the backend's 5-minute
        // window (`journal.service.ts` `hasFreshReauth`). Falling through to
        // needSetPin here would deadlock: nothing in that state can mint a new
        // stamp, so every retry would hit the same 403. Send the user back to
        // the one screen that can — re-auth.
        emit(JournalGateReauth(error: e));
        return;
      }
      emit(JournalGateNeedSetPin(isReset: isReset, error: e));
    }
  }

  Future<void> _submitUnlock({
    required String pin,
    required Emitter<JournalGateState> emit,
  }) async {
    emit(JournalGateNeedUnlock(pin: pin, submitting: true));
    try {
      await _journalRepository.unlock(pin: pin);
      if (emit.isDone) return;
      unawaited(
        _analytics.logEvent(
          AnalyticsEvents.journalUnlock,
          parameters: {
            AnalyticsEvents.paramSuccess: AnalyticsEvents.flag(value: true),
          },
        ),
      );
      emit(const JournalGateUnlocked());
    } on ApiException catch (e) {
      if (emit.isDone) return;
      unawaited(
        _analytics.logEvent(
          AnalyticsEvents.journalUnlock,
          parameters: {
            AnalyticsEvents.paramSuccess: AnalyticsEvents.flag(value: false),
            // Derived from the backend's countdown rather than tallied here:
            // the counter is server-side and survives a restart, so a local
            // tally would reset and under-report. Absent (e.g. on the locking
            // response) means "unknown", not zero.
            if (e.attemptsLeft case final left?)
              AnalyticsEvents.paramFailCount:
                  AppConstants.journalPinMaxWrongAttempts - left,
          },
        ),
      );
      if (e.isLocked) {
        unawaited(_analytics.logEvent(AnalyticsEvents.journalLocked3h));
        _startLockCountdown(e.lockedUntil ?? DateTime.now().toUtc(), emit);
        return;
      }
      emit(JournalGateNeedUnlock(error: e));
    }
  }

  void _startLockCountdown(
    DateTime lockedUntil,
    Emitter<JournalGateState> emit,
  ) {
    _lockTimer?.cancel();
    emit(
      JournalGateLocked(
        lockedUntil: lockedUntil,
        remaining: _remaining(lockedUntil),
      ),
    );
    _lockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      add(const JournalGateLockCountdownTicked());
    });
  }

  Duration _remaining(DateTime lockedUntil) {
    final remaining = lockedUntil.difference(DateTime.now().toUtc());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  void _onLockCountdownTicked(
    JournalGateLockCountdownTicked event,
    Emitter<JournalGateState> emit,
  ) {
    final current = state;
    if (current is! JournalGateLocked) {
      _lockTimer?.cancel();
      return;
    }
    final remaining = _remaining(current.lockedUntil);
    if (remaining == Duration.zero) {
      _lockTimer?.cancel();
      // Countdown expiry alone re-derives to needUnlock; no API call.
      emit(const JournalGateNeedUnlock());
      return;
    }
    emit(
      JournalGateLocked(lockedUntil: current.lockedUntil, remaining: remaining),
    );
  }

  Future<void> _onDeletePressed(
    JournalGatePinDeletePressed event,
    Emitter<JournalGateState> emit,
  ) async {
    switch (state) {
      case final JournalGateNeedSetPin s when s.pin.isNotEmpty && !s.submitting:
        emit(
          JournalGateNeedSetPin(
            pin: s.pin.substring(0, s.pin.length - 1),
            isReset: s.isReset,
          ),
        );
      case final JournalGateConfirmPin s when s.pin.isNotEmpty && !s.submitting:
        emit(
          JournalGateConfirmPin(
            firstPin: s.firstPin,
            pin: s.pin.substring(0, s.pin.length - 1),
            isReset: s.isReset,
          ),
        );
      case final JournalGateNeedUnlock s when s.pin.isNotEmpty && !s.submitting:
        emit(JournalGateNeedUnlock(pin: s.pin.substring(0, s.pin.length - 1)));
      default:
        return;
    }
  }

  void _onForgotPinRequested(
    JournalGateForgotPinRequested event,
    Emitter<JournalGateState> emit,
  ) {
    // `unlocked` is accepted too, for the Profile → change-PIN → "Forgot your
    // PIN?" entry point: the user is deep in the app with a live session, so
    // gating on needUnlock/locked alone would make that link silently do
    // nothing. The backend still demands a fresh IdP re-auth before
    // `resetPin` will write (Mục 2), so widening this weakens nothing.
    //
    // `checking` is accepted for the route's own entry point: Settings pushes
    // `Routes.journalPin` with `extra: true` to open straight on re-auth, and
    // the bloc is still on its initial state at that moment. Probing first
    // would only re-derive the `AUTH-004` the caller is trying to escape.
    //
    // Still refused mid-set/confirm: the forgot flow ENDS in set-a-new-PIN,
    // so accepting it there would loop the user back to where they are.
    if (state is! JournalGateNeedUnlock &&
        state is! JournalGateLocked &&
        state is! JournalGateUnlocked &&
        state is! JournalGateChecking) {
      return;
    }
    _lockTimer?.cancel();
    emit(const JournalGateReauth());
  }

  /// **Q-11**: real IdP re-auth via `AuthService.social()` — never
  /// `refresh()`, which the backend deliberately does not clear the journal
  /// lock for (a stolen 30-day refresh token must not be able to reset the
  /// lockout).
  ///
  /// The re-authenticated identity is compared against the currently
  /// signed-in account **before** the new session is adopted or the flow
  /// proceeds to set-a-new-PIN. A mismatch is surfaced as an error and
  /// nothing is persisted — this account must not silently switch, and the
  /// journal PIN must never end up gating someone else's journal.
  Future<void> _onReauthRequested(
    JournalGateReauthRequested event,
    Emitter<JournalGateState> emit,
  ) async {
    emit(const JournalGateReauth(submitting: true));
    try {
      final result = await _socialAuthService.signIn(event.provider);
      final session = await _authRepository.loginWithSocial(
        provider: event.provider,
        idToken: result.idToken,
        language: _authBloc.state.user?.language ?? 'en',
        authorizationCode: result.authorizationCode,
        fullName: result.fullName,
      );

      final currentUserId = _authBloc.state.user?.id;
      if (currentUserId == null || session.user.id != currentUserId) {
        if (emit.isDone) return;
        emit(
          JournalGateReauth(
            error: ApiException.customError(errorMessage: 'account_mismatch'),
          ),
        );
        return;
      }

      await _localAuthSession.save(session);
      _authBloc.add(AuthEvent.sessionAdopted(session));
      if (emit.isDone) return;
      // Re-derived, not resumed: force a fresh set/confirm/reset round-trip
      // rather than assuming any previous unlocked state still holds after
      // this global auth-state mutation.
      emit(const JournalGateNeedSetPin(isReset: true));
    } on SocialSignInCancelledException {
      if (emit.isDone) return;
      emit(const JournalGateReauth());
    } on ApiException catch (e) {
      if (emit.isDone) return;
      emit(JournalGateReauth(error: e));
    }
  }

  void _onSuccessAcknowledged(
    JournalGateSuccessAcknowledged event,
    Emitter<JournalGateState> emit,
  ) {
    if (state is! JournalGateSuccess) return;
    emit(const JournalGateUnlocked());
  }

  @override
  Future<void> close() {
    _lockTimer?.cancel();
    return super.close();
  }
}
