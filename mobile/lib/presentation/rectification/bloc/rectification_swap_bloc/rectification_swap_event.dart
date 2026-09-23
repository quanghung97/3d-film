part of 'rectification_swap_bloc.dart';

@freezed
sealed class RectificationSwapEvent with _$RectificationSwapEvent {
  /// Screen mount: loads the applied session's candidates from the
  /// recommendation endpoint (`GET /rectification/recommended`).
  const factory RectificationSwapEvent.started() = RectificationSwapStarted;

  /// Tapping a deck row: changes the *local* selection only — no network
  /// call yet, mirroring Figma's static "already selected" row. Committed by
  /// [RectificationSwapApplyRequested].
  const factory RectificationSwapEvent.optionSelected(String proposedTimeId) =
      RectificationSwapOptionSelected;

  /// `Áp dụng phương án mới`: commits the locally selected proposal via
  /// `IRectificationRepository.swap`, free inside the window
  /// (`REQ-RECT-003`) and rejected with a typed quota failure outside it.
  const factory RectificationSwapEvent.applyRequested() =
      RectificationSwapApplyRequested;
}
