import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';

part 'synastry_letters_bloc.freezed.dart';
part 'synastry_letters_event.dart';
part 'synastry_letters_state.dart';

/// Statuses S-10-02 lists: a turn only appears once it has a result. Pending
/// belongs to S-10-01/F-05 and `failed` has no letter to show.
const _listedStatuses = {
  SynastryTurnStatus.answeredSealed,
  SynastryTurnStatus.answeredOpened,
  SynastryTurnStatus.answeredLocked,
};

/// Loads and paginates the Synastry letters inbox, optionally focusing one
/// notified turn.
@injectable
class SynastryLettersBloc
    extends Bloc<SynastryLettersEvent, SynastryLettersState> {
  SynastryLettersBloc(this._repository) : super(const SynastryLettersState()) {
    on<SynastryLettersStarted>(_onFirstPageRequested);
    on<SynastryLettersRefreshed>(_onFirstPageRequested);
    on<SynastryLettersLoadMoreRequested>(_onLoadMoreRequested);
  }

  /// Upper bound on the pages scanned to find a notified turn beyond page 1.
  /// Mirrors `SynastryWorkflowBloc._maxPairingPages`.
  static const _maxFocusSearchPages = 5;

  final ISynastryRepository _repository;
  var _requestVersion = 0;

  Future<void> _onFirstPageRequested(
    SynastryLettersEvent event,
    Emitter<SynastryLettersState> emit,
  ) async {
    if (event is SynastryLettersStarted &&
        state.status.isLoading &&
        state.turns.isEmpty) {
      return;
    }

    // A refresh preserves whatever turn is currently focused; only an
    // explicit `started(turnId: ...)` sets a new focus target.
    final requestedTurnId = event is SynastryLettersStarted
        ? event.turnId
        : state.focusedTurnId;

    final requestVersion = ++_requestVersion;
    emit(
      state.copyWith(
        status: AppBlocStatus.loading,
        error: null,
        isLoadingMore: false,
      ),
    );

    try {
      final profiles = await _repository.getProfiles();
      if (emit.isDone || requestVersion != _requestVersion) return;

      final turns = <SynastryTurn>[];
      var page = 1;
      var hasNextPage = false;
      // With no turn to find, one page is enough.
      var found = requestedTurnId == null;
      while (true) {
        final result = await _repository.getTurns(page: page);
        if (emit.isDone || requestVersion != _requestVersion) return;
        turns.addAll(
          result.turns.where((t) => _listedStatuses.contains(t.status)),
        );
        hasNextPage = result.hasNextPage;
        found = found || turns.any((t) => t.id == requestedTurnId);
        if (found || !hasNextPage || page >= _maxFocusSearchPages) break;
        page++;
      }

      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          turns: turns,
          page: page,
          hasNextPage: hasNextPage,
          isLoadingMore: false,
          profilesById: {for (final profile in profiles) profile.id: profile},
          // An unfound/malformed turnId leaves nothing focused rather than
          // pointing at a row that isn't on screen.
          focusedTurnId: found ? requestedTurnId : null,
          error: null,
        ),
      );
    } on AppFailure catch (error) {
      if (emit.isDone || requestVersion != _requestVersion) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          isLoadingMore: false,
          error: error,
        ),
      );
    }
  }

  Future<void> _onLoadMoreRequested(
    SynastryLettersLoadMoreRequested event,
    Emitter<SynastryLettersState> emit,
  ) async {
    if (state.status.isLoading || state.isLoadingMore || !state.hasNextPage) {
      return;
    }

    final requestVersion = ++_requestVersion;
    final nextPage = state.page + 1;
    emit(state.copyWith(isLoadingMore: true, error: null));

    try {
      final result = await _repository.getTurns(page: nextPage);
      if (emit.isDone || requestVersion != _requestVersion) return;

      final knownIds = state.turns.map((t) => t.id).toSet();
      final newTurns = result.turns
          .where((t) => _listedStatuses.contains(t.status))
          .where((t) => knownIds.add(t.id));

      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          turns: [...state.turns, ...newTurns],
          page: nextPage,
          hasNextPage: result.hasNextPage,
          isLoadingMore: false,
          error: null,
        ),
      );
    } on AppFailure catch (error) {
      if (emit.isDone || requestVersion != _requestVersion) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          isLoadingMore: false,
          error: error,
        ),
      );
    }
  }
}
