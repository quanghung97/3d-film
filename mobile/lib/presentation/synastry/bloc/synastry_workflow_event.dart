part of 'synastry_workflow_bloc.dart';

@freezed
sealed class SynastryWorkflowEvent with _$SynastryWorkflowEvent {
  const factory SynastryWorkflowEvent.started() = SynastryWorkflowStarted;
  const factory SynastryWorkflowEvent.refreshed() = SynastryWorkflowRefreshed;
  const factory SynastryWorkflowEvent.profileSelected(String profileId) =
      SynastryWorkflowProfileSelected;
  const factory SynastryWorkflowEvent.intentSelected(
    SynastryRelationshipIntent intent,
  ) = SynastryWorkflowIntentSelected;
  const factory SynastryWorkflowEvent.windowSelected(
    SynastryWindowPreset windowPreset, {
    //* Optional input for creating a new synastry profile
    CreateSynastryProfile? input,
  }) = SynastryWorkflowWindowSelected;
  const factory SynastryWorkflowEvent.modeSelected(
    AstrologyMode astrologyMode,
  ) = SynastryWorkflowModeSelected;
  const factory SynastryWorkflowEvent.submissionRequested() =
      SynastryWorkflowSubmissionRequested;
  const factory SynastryWorkflowEvent.profileCreated(
    CreateSynastryProfile input,
  ) = SynastryWorkflowProfileCreated;
  const factory SynastryWorkflowEvent.submissionHandled() =
      SynastryWorkflowSubmissionHandled;

  /// One tick of the accepted turn's status poll (see the bloc's timer).
  const factory SynastryWorkflowEvent.pendingTurnPolled() =
      SynastryWorkflowPendingTurnPolled;
}
