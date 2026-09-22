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
    on<JournalChangePinDigitEntered>(_onDigitEntered);
    on<JournalChangePinDeletePressed>(_onDeletePressed);
  }

  final IJournalRepository _repository;

  static const int _pinLength = AppConstants.pinSetupMaxLength;

  Future<void> _onDigitEntered(
    JournalChangePinDigitEntered event,
    Emitter<JournalChangePinState> emit,
  ) async {
    // A submit in flight owns the whole sheet: further keypresses must not
    // start another step or fire a second request.
    if (state.submitting || state.isSuccess) return;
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
      emit(_failureState(e));
    }
  }

  /// Maps a refusal onto the step the user has to return to. Every branch
  /// clears the collected digits: nothing is retained from a refused attempt.
  JournalChangePinState _failureState(ApiException e) {
    if (e.code == AppErrorCodeConstants.journalTemporarilyLocked) {
      return state.copyWith(
        submitting: false,
        pin: '',
        currentPin: '',
        newPin: '',
        step: JournalChangePinStep.current,
        error: JournalChangePinError.locked,
        lockedUntil: e.lockedUntil,
      );
    }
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
    if (state.submitting || state.pin.isEmpty) return;
    emit(
      state.copyWith(
        pin: state.pin.substring(0, state.pin.length - 1),
        clearError: true,
      ),
    );
  }
}
