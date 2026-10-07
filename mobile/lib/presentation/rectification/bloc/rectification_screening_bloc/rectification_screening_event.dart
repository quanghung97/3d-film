part of 'rectification_screening_bloc.dart';

@freezed
sealed class RectificationScreeningEvent with _$RectificationScreeningEvent {
  /// The "From" bound was picked from the time sheet.
  const factory RectificationScreeningEvent.rangeStartChanged(TimeOfDay time) =
      RectificationScreeningRangeStartChanged;

  /// The "To" bound was picked from the time sheet.
  const factory RectificationScreeningEvent.rangeEndChanged(TimeOfDay time) =
      RectificationScreeningRangeEndChanged;

  /// The expandable-note trigger was tapped.
  const factory RectificationScreeningEvent.noteToggled() =
      RectificationScreeningNoteToggled;

  const factory RectificationScreeningEvent.noteChanged(String note) =
      RectificationScreeningNoteChanged;
}
