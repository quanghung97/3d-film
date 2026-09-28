import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/core/analytics/analytics_event.dart';
import 'package:lifelight/core/analytics/analytics_param.dart';
import 'package:lifelight/core/analytics/analytics_value.dart';
import 'package:lifelight/core/analytics/i_analytics_service.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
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
/// A canonical auth user snapshot tells the client whether the account has
/// ever configured a PIN. For the first-time setup path that avoids an
/// unnecessary status request. Older snapshots without that additive field
/// still fall back to the un-gated `GET /journal/pin/status` endpoint.
@injectable
class JournalGateBloc extends Bloc<JournalGateEvent, JournalGateState> {
  JournalGateBloc(
    this._journalRepository,
    this._socialAuthService,
    this._authBloc,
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
  final AuthBloc _authBloc;
  final IAnalyticsService _analytics;

  Timer? _lockTimer;
  String? _resetToken;

  static const int _pinLength = AppConstants.pinSetupMaxLength;

  Future<void> _onStarted(
    JournalGateStarted event,
    Emitter<JournalGateState> emit,
  ) async {
    if (_authBloc.state.user?.hasJournalPin == false) {
      emit(const JournalGateNeedSetPin());
      return;
    }
    emit(const JournalGateChecking());
    try {
      final status = await _journalRepository.getPinStatus();
      if (emit.isDone) return;
      if (!status.set) {
        emit(const JournalGateNeedSetPin());
        return;
      }
      final lockedUntil = status.lockedUntil;
      if (lockedUntil != null) {
        _startLockCountdown(lockedUntil, emit);
        return;
      }
      if (event.requirePin || !status.unlocked) {
        emit(const JournalGateNeedUnlock());
        return;
      }
      emit(const JournalGateUnlocked());
    } on AppFailure catch (failure) {
      if (emit.isDone) return;
      emit(JournalGateNetworkError(error: failure));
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
              error: const AppFailure(AppFailureReason.journalPinMismatch),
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
        final token = _resetToken;
        if (token == null) {
          emit(const JournalGateReauth());
          return;
        }
        await _journalRepository.resetPin(
          pin: pin,
          confirmPin: pin,
          resetToken: token,
        );
        _resetToken = null;
      } else {
        await _journalRepository.setPin(pin: pin, confirmPin: pin);
      }
      if (emit.isDone) return;
      if (!isReset) {
        _authBloc.add(const AuthEvent.userUpdated());
        // Activation KPI (`10-event-tracking.md`). A reset replaces an
        // existing PIN, so it is not an activation and deliberately does not
        // fire here.
        unawaited(_analytics.logEvent(AnalyticsEvent.journalPinSet));
      }
      emit(JournalGateSuccess(isReset: isReset));
    } on AppFailure catch (failure) {
      if (emit.isDone) return;
      if (!isReset && failure.reason == AppFailureReason.journalPinAlreadySet) {
        // The `checking` probe can be stale by the time this submits (e.g.
        // set on another device in between) — reconcile instead of
        // surfacing a confusing "already set" failure.
        emit(const JournalGateNeedUnlock());
        return;
      }
      if (isReset && failure.reason == AppFailureReason.journalReauthRequired) {
        // `resetPin` requires a re-auth stamped within the backend's 5-minute
        // window (`journal.service.ts` `hasFreshReauth`). Falling through to
        // needSetPin here would deadlock: nothing in that state can mint a new
        // stamp, so every retry would hit the same 403. Send the user back to
        // the one screen that can — re-auth.
        _resetToken = null;
        emit(JournalGateReauth(error: failure));
        return;
      }
      emit(JournalGateNeedSetPin(isReset: isReset, error: failure));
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
          AnalyticsEvent.journalUnlock,
          parameters: {
            AnalyticsParam.success: const AnalyticsValue.flag(value: true),
          },
        ),
      );
      emit(const JournalGateUnlocked());
    } on AppFailure catch (failure) {
      if (emit.isDone) return;
      unawaited(
        _analytics.logEvent(
          AnalyticsEvent.journalUnlock,
          parameters: {
            AnalyticsParam.success: const AnalyticsValue.flag(value: false),
            // Derived from the backend's countdown rather than tallied here:
            // the counter is server-side and survives a restart, so a local
            // tally would reset and under-report. Absent (e.g. on the locking
            // response) means "unknown", not zero.
            if (failure.attemptsLeft case final left?)
              AnalyticsParam.failCount: AnalyticsValue.count(
                AppConstants.journalPinMaxWrongAttempts - left,
              ),
          },
        ),
      );
      if (failure.isJournalLockedOut) {
        unawaited(_analytics.logEvent(AnalyticsEvent.journalLocked3h));
        _startLockCountdown(
          failure.lockedUntil ?? DateTime.now().toUtc(),
          emit,
        );
        return;
      }
      emit(JournalGateNeedUnlock(error: failure));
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

  /// Reauth verifies identity server-side and never adopts a login session.
  Future<void> _onReauthRequested(
    JournalGateReauthRequested event,
    Emitter<JournalGateState> emit,
  ) async {
    if (state is! JournalGateReauth || state.isSubmitting) return;
    final userId = _authBloc.state.user?.id;
    if (userId == null) return;
    _resetToken = null;
    emit(const JournalGateReauth(submitting: true));
    try {
      final result = await _socialAuthService.signIn(event.provider);
      if (emit.isDone || _authBloc.state.user?.id != userId) return;
      final token = await _journalRepository.reauthenticatePin(
        provider: event.provider,
        idToken: result.idToken,
      );
      if (emit.isDone || _authBloc.state.user?.id != userId) return;
      _resetToken = token;
      emit(const JournalGateNeedSetPin(isReset: true));
    } on SocialSignInCancelledException {
      if (!emit.isDone) emit(const JournalGateReauth());
    } on AppFailure catch (failure) {
      if (!emit.isDone) emit(JournalGateReauth(error: failure));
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
    _resetToken = null;
    return super.close();
  }
}
