import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/core/constants/app_error_code_constants.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';

part 'journal_change_pin_event.dart';
part 'journal_change_pin_state.dart';

/// Drives the change-PIN sheet (UC-JOUR-W-03, S-07-01 §4a).
///
/// Three PINs are collected **sequentially on one sheet** rather than as three
/// simultaneous fields: the numeric keypad can only fill one at a time, so
/// three visible boxes would leave two of them permanently inert.
@injectable
class JournalChangePinBloc
    extends Bloc<JournalChangePinEvent, JournalChangePinState> {
  JournalChangePinBloc(this._repository)
    : super(const JournalChangePinState()) {
    on<JournalChangePinStarted>(_onStarted);
    on<JournalChangePinLockCountdownTicked>(_onLockCountdownTicked);
    on<JournalChangePinDigitEntered>(_onDigitEntered);
    on<JournalChangePinDeletePressed>(_onDeletePressed);
  }

  final IJournalRepository _repository;

  Timer? _lockTimer;

  static const int _pinLength = AppConstants.pinSetupMaxLength;

  /// Probes the session so a running lockout is reported before the user
  /// types anything.
  ///
  /// `getPinStatus` reports a lockout without requiring journal content access.
  /// A missing PIN opens setup rather than a change-PIN keypad. An expired
  /// unlock window still permits changing an existing PIN.
  Future<void> _onStarted(
    JournalChangePinStarted event,
    Emitter<JournalChangePinState> emit,
  ) async {
    emit(state.copyWith(probing: true, statusFailed: false));
    try {
      final status = await _repository.getPinStatus();
      if (emit.isDone) return;
      final lockedUntil = status.lockedUntil;
      if (lockedUntil != null) {
        _startLockCountdown(lockedUntil, emit);
      } else {
        emit(state.copyWith(probing: false, needsSetup: !status.set));
      }
    } on ApiException {
      if (emit.isDone) return;
      emit(state.copyWith(probing: false, statusFailed: true));
    }
  }

  /// Renders the lockout as a live countdown, ticked locally.
  ///
  /// The deadline is fixed the moment the backend issues it, so re-fetching
  /// every second would be pure waste — and would keep failing with the same
  /// `AUTH-004` anyway.
  void _startLockCountdown(
    DateTime? lockedUntil,
    Emitter<JournalChangePinState> emit,
  ) {
    final deadline = lockedUntil ?? DateTime.now().toUtc();
    _lockTimer?.cancel();
    emit(
      state.copyWith(
        probing: false,
        pin: '',
        currentPin: '',
        newPin: '',
        step: JournalChangePinStep.current,
        submitting: false,
        error: JournalChangePinError.locked,
        lockedUntil: deadline,
        lockRemaining: _remaining(deadline),
      ),
    );
    _lockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      add(const JournalChangePinEvent.lockCountdownTicked());
    });
  }

  Duration _remaining(DateTime lockedUntil) {
    final remaining = lockedUntil.difference(DateTime.now().toUtc());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  void _onLockCountdownTicked(
    JournalChangePinLockCountdownTicked event,
    Emitter<JournalChangePinState> emit,
  ) {
    final deadline = state.lockedUntil;
    if (deadline == null) {
      _lockTimer?.cancel();
      return;
    }
    final remaining = _remaining(deadline);
    if (remaining == Duration.zero) {
      // The lockout expired while the screen was open: hand the keypad back
      // rather than making the user leave and return.
      _lockTimer?.cancel();
      emit(state.copyWith(clearError: true, clearLock: true));
      return;
    }
    emit(state.copyWith(lockRemaining: remaining));
  }

  @override
  Future<void> close() {
    _lockTimer?.cancel();
    return super.close();
  }

  Future<void> _onDigitEntered(
    JournalChangePinDigitEntered event,
    Emitter<JournalChangePinState> emit,
  ) async {
    // A submit in flight owns the whole screen: further keypresses must not
    // start another step or fire a second request. The opening probe is the
    // same — until it answers, a locked journal would refuse anything typed.
    if (state.probing ||
        state.statusFailed ||
        state.needsSetup ||
        state.isLocked ||
        state.submitting ||
        state.isSuccess) {
      return;
    }
    if (state.pin.length >= _pinLength) return;

    final pin = state.pin + event.digit.toString();
    if (pin.length < _pinLength) {
      emit(state.copyWith(pin: pin, clearError: true));
      return;
    }

    switch (state.step) {
      case JournalChangePinStep.current:
        emit(
          state.copyWith(
            currentPin: pin,
            pin: '',
            step: JournalChangePinStep.newPin,
            clearError: true,
          ),
        );
      case JournalChangePinStep.newPin:
        emit(
          state.copyWith(
            newPin: pin,
            pin: '',
            step: JournalChangePinStep.confirm,
            clearError: true,
          ),
        );
      case JournalChangePinStep.confirm:
        if (pin != state.newPin) {
          // Purely local: the user mistyped their own new PIN, so there is
          // nothing to ask the server. Only the new/confirm pair is redone —
          // re-entering the current PIN would be busywork.
          emit(
            state.copyWith(
              pin: '',
              newPin: '',
              step: JournalChangePinStep.newPin,
              error: JournalChangePinError.mismatch,
            ),
          );
          return;
        }
        await _submit(confirmPin: pin, emit: emit);
    }
  }

  Future<void> _submit({
    required String confirmPin,
    required Emitter<JournalChangePinState> emit,
  }) async {
    emit(state.copyWith(pin: confirmPin, submitting: true, clearError: true));
    try {
      await _repository.changePin(
        currentPin: state.currentPin,
        newPin: state.newPin,
        confirmNewPin: confirmPin,
      );
      if (emit.isDone) return;
      emit(state.copyWith(submitting: false, isSuccess: true, pin: ''));
    } on ApiException catch (e) {
      if (emit.isDone) return;
      // A lockout goes through the same countdown path as the opening probe,
      // so the timer starts no matter which request discovered it.
      if (e.code == AppErrorCodeConstants.journalTemporarilyLocked) {
        _startLockCountdown(e.lockedUntil, emit);
        return;
      }
      emit(_failureState(e));
    }
  }

  /// Maps a refusal onto the step the user has to return to. Every branch
  /// clears the collected digits: nothing is retained from a refused attempt.
  ///
  /// `AUTH-004` is handled by the caller — it starts a timer, which a pure
  /// state mapper cannot.
  JournalChangePinState _failureState(ApiException e) {
    if (e.code == AppErrorCodeConstants.validationFailed &&
        e.meta['reason'] == 'wrong_current_pin') {
      return state.copyWith(
        submitting: false,
        pin: '',
        currentPin: '',
        newPin: '',
        step: JournalChangePinStep.current,
        error: JournalChangePinError.wrongCurrentPin,
      );
    }
    return state.copyWith(
      submitting: false,
      pin: '',
      currentPin: '',
      newPin: '',
      step: JournalChangePinStep.current,
      error: JournalChangePinError.unknown,
      apiError: e,
    );
  }

  void _onDeletePressed(
    JournalChangePinDeletePressed event,
    Emitter<JournalChangePinState> emit,
  ) {
    if (state.probing || state.submitting || state.pin.isEmpty) return;
    emit(
      state.copyWith(
        pin: state.pin.substring(0, state.pin.length - 1),
        clearError: true,
      ),
    );
  }
}
