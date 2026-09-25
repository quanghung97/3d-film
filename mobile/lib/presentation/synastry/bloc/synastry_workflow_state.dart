part of 'synastry_workflow_bloc.dart';

@freezed
abstract class SynastryWorkflowState with _$SynastryWorkflowState {
  const factory SynastryWorkflowState({
    /// Loading the tab's partners, wallet and paired readings.
    @Default(AppBlocStatus.initial) AppBlocStatus status,

    /// Sending one reading request; independent of [status] and
    /// [createProfileStatus] because all three can be in flight separately.
    @Default(AppBlocStatus.initial) AppBlocStatus submitStatus,

    /// Saving a new partner from the one-step sheet.
    @Default(AppBlocStatus.initial) AppBlocStatus createProfileStatus,
    @Default(<SynastryProfile>[]) List<SynastryProfile> profiles,
    SynastryWallet? wallet,
    String? selectedProfileId,
    SynastryRelationshipIntent? relationshipIntent,
    @Default(AstrologyMode.western) AstrologyMode astrologyMode,
    @Default(SynastryWindowPreset.threeYears) SynastryWindowPreset windowPreset,

    /// Newest reading per partner id, paired client-side for the F-03 list.
    @Default(<String, SynastryTurn>{}) Map<String, SynastryTurn> latestTurns,

    /// Id of the partner the last creation saved, so the sheet closes only
    /// after the API confirmed it.
    String? profileCreatedId,
    SynastryTurn? pendingTurn,
    ApiException? error,
  }) = _SynastryWorkflowState;
}

extension SynastryWorkflowStateX on SynastryWorkflowState {
  bool get isSubmitting => submitStatus.isLoading;

  bool get isCreatingProfile => createProfileStatus.isLoading;

  /// The most recent reading for [profileId], or null when none exists.
  SynastryTurn? latestTurnFor(String profileId) => latestTurns[profileId];

  bool get canSubmit =>
      selectedProfileId != null &&
      relationshipIntent != null &&
      wallet != null &&
      !wallet!.contentLocked &&
      wallet!.turnsRemaining > 0 &&
      !isSubmitting;
}
