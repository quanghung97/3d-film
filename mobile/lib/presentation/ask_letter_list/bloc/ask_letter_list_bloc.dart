import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/domain/ask/i_ask_repository.dart';

part 'ask_letter_list_bloc.freezed.dart';
part 'ask_letter_list_event.dart';
part 'ask_letter_list_state.dart';

@injectable
class AskLetterListBloc extends Bloc<AskLetterListEvent, AskLetterListState> {
  AskLetterListBloc(this._askRepository) : super(const AskLetterListState()) {
    on<AskLetterListStarted>(_onFirstPageRequested);
    on<AskLetterListRefreshed>(_onFirstPageRequested);
    on<AskLetterListLoadMoreRequested>(_onLoadMoreRequested);
  }

  final IAskRepository _askRepository;
  var _requestVersion = 0;

  Future<void> _onFirstPageRequested(
    AskLetterListEvent event,
    Emitter<AskLetterListState> emit,
  ) async {
    if (state.status.isLoading && state.turns.isEmpty) return;

    final requestVersion = ++_requestVersion;
    emit(
      state.copyWith(
        status: AppBlocStatus.loading,
        error: null,
        isLoadingMore: false,
      ),
    );

    try {
      final result = await _askRepository.getTurns();
      if (emit.isDone || requestVersion != _requestVersion) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          turns: result.turns,
          page: 1,
          hasNextPage: result.hasNextPage,
          isLoadingMore: false,
          error: null,
        ),
      );
    } on ApiException catch (error) {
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
    AskLetterListLoadMoreRequested event,
    Emitter<AskLetterListState> emit,
  ) async {
    if (state.status.isLoading ||
        state.isLoadingMore ||
        !state.hasNextPage ||
        state.turns.isEmpty) {
      return;
    }

    final requestVersion = ++_requestVersion;
    final nextPage = state.page + 1;
    emit(state.copyWith(isLoadingMore: true, error: null));

    try {
      final result = await _askRepository.getTurns(page: nextPage);
      if (emit.isDone || requestVersion != _requestVersion) return;

      final existingIds = state.turns.map((turn) => turn.id).toSet();
      final appendedTurns = [
        ...state.turns,
        ...result.turns.where((turn) => existingIds.add(turn.id)),
      ];
      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          turns: appendedTurns,
          page: nextPage,
          hasNextPage: result.hasNextPage,
          isLoadingMore: false,
          error: null,
        ),
      );
    } on ApiException catch (error) {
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
