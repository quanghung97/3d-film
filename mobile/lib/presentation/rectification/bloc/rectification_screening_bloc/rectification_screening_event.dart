part of 'rectification_screening_bloc.dart';

@freezed
sealed class RectificationScreeningEvent with _$RectificationScreeningEvent {
  /// One of the three SRS `V-05` screening cases was tapped.
  const factory RectificationScreeningEvent.caseSelected(
    BirthTimeKnowledgeCase knowledgeCase,
  ) = RectificationScreeningCaseSelected;

  /// The inline [AppTimePicker] (only mounted for [BirthTimeKnowledgeCase.knownTime])
  /// settled on a new time.
  const factory RectificationScreeningEvent.timeChanged(TimeOfDay time) =
      RectificationScreeningTimeChanged;

  /// A `chips-grid-time` chip was tapped (cases `estimatedWindow`/`unknown`).
  const factory RectificationScreeningEvent.periodSelected(BirthPeriod period) =
      RectificationScreeningPeriodSelected;

  /// `section-date`'s own expandable-note trigger (Figma `286:1085`).
  const factory RectificationScreeningEvent.caseNoteToggled() =
      RectificationScreeningCaseNoteToggled;

  const factory RectificationScreeningEvent.caseNoteChanged(String note) =
      RectificationScreeningCaseNoteChanged;

  /// `section-time-estimate`'s own expandable-note trigger (Figma `286:1095`),
  /// independent of [caseNoteToggled].
  const factory RectificationScreeningEvent.periodNoteToggled() =
      RectificationScreeningPeriodNoteToggled;

  const factory RectificationScreeningEvent.periodNoteChanged(String note) =
      RectificationScreeningPeriodNoteChanged;

  /// Submits the resolved case, starting the rectification session.
  const factory RectificationScreeningEvent.continueRequested() =
      RectificationScreeningContinueRequested;
}
