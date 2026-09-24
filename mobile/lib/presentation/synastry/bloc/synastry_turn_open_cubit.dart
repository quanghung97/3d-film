import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';

part 'synastry_turn_open_cubit.freezed.dart';
part 'synastry_turn_open_state.dart';

/// F-06: owns the single "open this sealed turn" round trip
/// (`POST /synastry/:id/open`) for one route-scoped envelope screen.
///
/// This is deliberately its own cubit rather than folded into
/// [ISynastryRepository]'s other consumers: [SynastryLettersBloc] owns
/// paginated list/focus state with a different lifetime (the whole inbox
/// route) and failure behavior (silent retry via refresh), while opening one
/// turn is a single command/response scoped to one envelope screen — a
/// Cubit fits per the "simple command/state transition" guidance, and a
/// shared bloc would mix two unrelated failure/retry semantics onto one
/// state class.
@injectable
class SynastryTurnOpenCubit extends Cubit<SynastryTurnOpenState> {
  SynastryTurnOpenCubit(this._repository)
    : super(const SynastryTurnOpenState());

  final ISynastryRepository _repository;

  /// Synchronous rapid-double-tap guard, mirroring
  /// `RectificationEntryCubit._isResolving`: a guard read from `state` would
  /// race the second tap against the first one's in-flight emit; a plain
  /// field set before the first `await` cannot.
  bool _isOpening = false;

  /// Opens [turnId]. The backend is idempotent for an already-opened turn
  /// (`SynastryService.openTurn`: it neither spends anything nor errors on a
  /// repeat call), so this guard exists to avoid firing a second in-flight
  /// request from a double tap, not to protect the account state itself.
  Future<void> open(String turnId) async {
    if (_isOpening) return;

    _isOpening = true;
    emit(state.copyWith(status: AppBlocStatus.loading, error: null));

    try {
      final turn = await _repository.openTurn(turnId);
      if (isClosed) return;
      emit(
        state.copyWith(status: AppBlocStatus.success, turn: turn, error: null),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(state.copyWith(status: AppBlocStatus.failure, error: error));
    } finally {
      _isOpening = false;
    }
  }
}
