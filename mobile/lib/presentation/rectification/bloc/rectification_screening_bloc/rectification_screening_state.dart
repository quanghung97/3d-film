part of 'rectification_screening_bloc.dart';

@freezed
abstract class RectificationScreeningState with _$RectificationScreeningState {
  const factory RectificationScreeningState({
    /// SRS `V-05`'s unresolved-until-chosen screening case; `null` before the
    /// user picks one of the three radio options.
    BirthTimeKnowledgeCase? selectedCase,

    /// Only meaningful once [selectedCase] is [BirthTimeKnowledgeCase.knownTime].
    TimeOfDay? pickedTime,

    /// Only meaningful once [selectedCase] is [BirthTimeKnowledgeCase.estimatedWindow]
    /// or [BirthTimeKnowledgeCase.unknown].
    BirthPeriod? selectedPeriod,
    @Default(false) bool caseNoteExpanded,
    @Default('') String caseNote,
    @Default(false) bool periodNoteExpanded,
    @Default('') String periodNote,
    @Default(AppBlocStatus.initial) AppBlocStatus status,

    /// Set once [IRectificationRepository.startSession] yields its
    /// `session_started` event; carried for the Q&A screen (Task 4).
    String? sessionId,
    ApiException? error,
  }) = _RectificationScreeningState;
}

extension RectificationScreeningStateX on RectificationScreeningState {
  /// SRS `V-03`: only case 1 (`knownTime`) expands the inline picker.
  bool get showsTimePicker => selectedCase == BirthTimeKnowledgeCase.knownTime;

  /// SRS `V-03`: the period-chip section hides only for case 1; it stays
  /// visible by default (nothing resolved yet) and for cases 2/3.
  bool get showsPeriodChips => selectedCase != BirthTimeKnowledgeCase.knownTime;

  bool get isSubmitting => status == AppBlocStatus.loading;

  /// SRS `V-01`/`V-05`: Continue stays disabled until the active case has a
  /// resolved time range — no case, no submit.
  bool get canContinue => switch (selectedCase) {
    BirthTimeKnowledgeCase.knownTime => pickedTime != null,
    BirthTimeKnowledgeCase.estimatedWindow ||
    BirthTimeKnowledgeCase.unknown => selectedPeriod != null,
    null => false,
  };
}
