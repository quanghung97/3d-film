import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/entities/synastry_wallet.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';

part 'synastry_workflow_bloc.freezed.dart';
part 'synastry_workflow_event.dart';
part 'synastry_workflow_state.dart';

/// Owns the Synastry tab's profiles, wallet, selection and submission.
@injectable
class SynastryWorkflowBloc
    extends Bloc<SynastryWorkflowEvent, SynastryWorkflowState> {
  SynastryWorkflowBloc(this._repository)
    : super(const SynastryWorkflowState()) {
    on<SynastryWorkflowStarted>(_onLoad);
    on<SynastryWorkflowRefreshed>(_onLoad);
    on<SynastryWorkflowProfileSelected>(_onProfileSelected);
    on<SynastryWorkflowIntentSelected>(_onIntentSelected);
    on<SynastryWorkflowWindowSelected>(_onWindowSelected);
    on<SynastryWorkflowModeSelected>(_onModeSelected);
    on<SynastryWorkflowSubmissionRequested>(_onSubmit);
    on<SynastryWorkflowProfileCreated>(_onProfileCreated);
    on<SynastryWorkflowSubmissionHandled>(_onSubmissionHandled);
  }

  /// Upper bound on the reading pages scanned to pair partners with their
  /// newest reading. The profile cap is small, so this covers far more
  /// readings than a partner list can need.
  static const _maxPairingPages = 5;

  final ISynastryRepository _repository;
  var _loadVersion = 0;

  Future<void> _onLoad(
    SynastryWorkflowEvent event,
    Emitter<SynastryWorkflowState> emit,
  ) async {
    if (event is SynastryWorkflowStarted && state.status.isSuccess) return;
    final requestVersion = ++_loadVersion;
    emit(state.copyWith(status: AppBlocStatus.loading, error: null));
    try {
      final profilesAndWallet = await Future.wait<Object>([
        _repository.getProfiles(),
        _repository.getWallet(),
      ]);
      if (emit.isDone || requestVersion != _loadVersion) return;
      final profiles = profilesAndWallet[0] as List<SynastryProfile>;
      final wallet = profilesAndWallet[1] as SynastryWallet;
      final selectedId = state.selectedProfileId;
      final latestTurns = await _loadLatestTurns();
      if (emit.isDone || requestVersion != _loadVersion) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          profiles: profiles,
          wallet: wallet,
          latestTurns: latestTurns,
          selectedProfileId:
              profiles.any(
                (p) =>
                    p.id == selectedId &&
                    p.status == SynastryProfileStatus.active,
              )
              ? selectedId
              : null,
          error: null,
        ),
      );
    } on ApiException catch (error) {
      if (emit.isDone || requestVersion != _loadVersion) return;
      emit(state.copyWith(status: AppBlocStatus.failure, error: error));
    } catch (error, stackTrace) {
      if (emit.isDone || requestVersion != _loadVersion) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          error: ApiException.error(error, stackTrace),
        ),
      );
    }
  }

  /// Newest reading per partner, paired across the paginated reading list.
  ///
  /// A partner's only reading can sit well past the first page once other
  /// partners accumulate newer ones, so this follows `hasNextPage` instead of
  /// pairing from page one alone. The scan is bounded by
  /// [_maxPairingPages]; beyond that a partner simply has no paired reading
  /// rather than the tab issuing unbounded requests.
  ///
  /// The pairing is a supporting detail of the partner list, so a failure
  /// here leaves the partners and wallet usable rather than failing the tab.
  Future<Map<String, SynastryTurn>> _loadLatestTurns() async {
    final latest = <String, SynastryTurn>{};
    try {
      for (var page = 1; page <= _maxPairingPages; page++) {
        final result = await _repository.getTurns(page: page);
        for (final turn in result.turns) {
          final current = latest[turn.profileId];
          if (current == null || turn.createdAt.isAfter(current.createdAt)) {
            latest[turn.profileId] = turn;
          }
        }
        if (!result.hasNextPage) break;
      }
      return latest;
    } on Object {
      // Keep whatever pages already resolved; a later page failing should not
      // discard the partners this scan already paired.
      return latest;
    }
  }

  void _onProfileSelected(
    SynastryWorkflowProfileSelected event,
    Emitter<SynastryWorkflowState> emit,
  ) {
    if (!state.profiles.any(
      (p) =>
          p.id == event.profileId && p.status == SynastryProfileStatus.active,
    )) {
      return;
    }
    emit(state.copyWith(selectedProfileId: event.profileId, error: null));
  }

  void _onIntentSelected(
    SynastryWorkflowIntentSelected event,
    Emitter<SynastryWorkflowState> emit,
  ) => emit(state.copyWith(relationshipIntent: event.intent));

  void _onWindowSelected(
    SynastryWorkflowWindowSelected event,
    Emitter<SynastryWorkflowState> emit,
  ) {
    emit(state.copyWith(windowPreset: event.windowPreset));

    if (event.input != null) {
      add(SynastryWorkflowEvent.profileCreated(event.input!));
    }
  }

  void _onModeSelected(
    SynastryWorkflowModeSelected event,
    Emitter<SynastryWorkflowState> emit,
  ) => emit(state.copyWith(astrologyMode: event.astrologyMode));

  Future<void> _onSubmit(
    SynastryWorkflowSubmissionRequested event,
    Emitter<SynastryWorkflowState> emit,
  ) async {
    if (state.isSubmitting || !state.canSubmit) return;
    final profileId = state.selectedProfileId!;
    final intent = state.relationshipIntent!;
    final mode = state.astrologyMode;
    final window = state.windowPreset;
    emit(state.copyWith(submitStatus: AppBlocStatus.loading, error: null));
    try {
      final pending = await _repository.submitTurn(
        profileId: profileId,
        relationshipIntent: intent,
        astrologyMode: mode,
        windowPreset: window,
      );
      if (emit.isDone) return;
      emit(
        state.copyWith(
          submitStatus: AppBlocStatus.success,
          pendingTurn: pending,
        ),
      );
    } on ApiException catch (error) {
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: AppBlocStatus.failure, error: error));
    } catch (error, stackTrace) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          submitStatus: AppBlocStatus.failure,
          error: ApiException.error(error, stackTrace),
        ),
      );
    }
  }

  Future<void> _onProfileCreated(
    SynastryWorkflowProfileCreated event,
    Emitter<SynastryWorkflowState> emit,
  ) async {
    if (state.isCreatingProfile) return;
    emit(
      state.copyWith(
        createProfileStatus: AppBlocStatus.loading,
        profileCreatedId: null,
        error: null,
      ),
    );
    try {
      final profile = await _repository.createProfile(event.input);
      if (emit.isDone) return;
      emit(
        state.copyWith(
          createProfileStatus: AppBlocStatus.success,
          profiles: [profile, ...state.profiles],
          selectedProfileId: profile.id,
          profileCreatedId: profile.id,
          wallet: await _repository.getWallet(),
          error: null,
        ),
      );
    } on ApiException catch (error) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          createProfileStatus: AppBlocStatus.failure,
          error: error,
        ),
      );
    } catch (error, stackTrace) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          createProfileStatus: AppBlocStatus.failure,
          error: ApiException.error(error, stackTrace),
        ),
      );
    }
  }

  void _onSubmissionHandled(
    SynastryWorkflowSubmissionHandled event,
    Emitter<SynastryWorkflowState> emit,
  ) => emit(state.copyWith(pendingTurn: null));
}
