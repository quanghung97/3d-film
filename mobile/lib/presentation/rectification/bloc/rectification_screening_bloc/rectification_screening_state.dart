part of 'rectification_screening_bloc.dart';

@freezed
abstract class RectificationScreeningState with _$RectificationScreeningState {
  const factory RectificationScreeningState({
    /// Local start of the window the user believes they were born in; `null`
    /// until picked.
    TimeOfDay? rangeStart,

    /// Local end of that window; `null` until picked.
    TimeOfDay? rangeEnd,
    @Default(false) bool noteExpanded,
    @Default('') String note,
  }) = _RectificationScreeningState;
}

extension RectificationScreeningStateX on RectificationScreeningState {
  /// Both bounds are picked.
  bool get hasRange => rangeStart != null && rangeEnd != null;

  /// Length of the picked window, wrapping past midnight (`22:00 -> 01:00` is
  /// three hours). `null` until both bounds are picked.
  Duration? get rangeDuration {
    if (!hasRange) return null;
    final start = rangeStart!.hour * 60 + rangeStart!.minute;
    final end = rangeEnd!.hour * 60 + rangeEnd!.minute;
    return Duration(minutes: (end - start) % Duration.minutesPerDay);
  }

  /// The picked window is empty or longer than
  /// [RectificationConstants.maxEstimatedWindowHours]. Never true while a
  /// bound is still missing, so no error shows before the user has finished.
  bool get hasInvalidRange {
    final duration = rangeDuration;
    if (duration == null) return false;
    return duration == Duration.zero ||
        duration >
            const Duration(
              hours: RectificationConstants.maxEstimatedWindowHours,
            );
  }

  /// Continue stays disabled until both bounds form a valid window.
  bool get canContinue => hasRange && !hasInvalidRange;
}
