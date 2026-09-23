part of 'synastry_workflow_bloc.dart';

@freezed
abstract class SynastryWorkflowState with _$SynastryWorkflowState {
  const factory SynastryWorkflowState({
    @Default(AppBlocStatus.initial) AppBlocStatus status,
    @Default(<SynastryProfile>[]) List<SynastryProfile> profiles,
    SynastryWallet? wallet,
    String? selectedProfileId,
    SynastryRelationshipIntent? relationshipIntent,
    @Default(AstrologyMode.western) AstrologyMode astrologyMode,
    @Default(SynastryWindowPreset.threeYears) SynastryWindowPreset windowPreset,
    @Default(false) bool isSubmitting,
    SynastryTurn? pendingTurn,
    ApiException? error,
  }) = _SynastryWorkflowState;
}

extension SynastryWorkflowStateX on SynastryWorkflowState {
  bool get canSubmit =>
      selectedProfileId != null &&
      relationshipIntent != null &&
      wallet != null &&
      !wallet!.contentLocked &&
      wallet!.turnsRemaining > 0 &&
      !isSubmitting;
}
