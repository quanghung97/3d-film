part of 'synastry_workflow_bloc.dart';

@freezed
sealed class SynastryWorkflowEvent with _$SynastryWorkflowEvent {
  const factory SynastryWorkflowEvent.started() = SynastryWorkflowStarted;
  const factory SynastryWorkflowEvent.refreshed() = SynastryWorkflowRefreshed;
  const factory SynastryWorkflowEvent.profileSelected(String profileId) =
      SynastryWorkflowProfileSelected;

  /// A saved partner was tapped: select them and send their reading, the way
  /// saving a new partner does. One event because it is one user action.
  const factory SynastryWorkflowEvent.profileOpened(String profileId) =
      SynastryWorkflowProfileOpened;
  const factory SynastryWorkflowEvent.intentSelected(
    SynastryRelationshipIntent intent,
  ) = SynastryWorkflowIntentSelected;
  const factory SynastryWorkflowEvent.windowSelected(
    SynastryWindowPreset windowPreset,
  ) = SynastryWorkflowWindowSelected;

  /// The create-partner sheet was saved: create the partner, then spend a turn
  /// on their reading. One event because it is one user action.
  const factory SynastryWorkflowEvent.partnerSaved({
    required CreateSynastryProfile input,
    required SynastryRelationshipIntent intent,
    required SynastryWindowPreset windowPreset,
  }) = SynastryWorkflowPartnerSaved;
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
