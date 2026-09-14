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
    on<AskLetterListStarted>(_onLoadRequested);
    on<AskLetterListRefreshed>(_onLoadRequested);
  }

  final IAskRepository _askRepository;

  Future<void> _onLoadRequested(
    AskLetterListEvent event,
    Emitter<AskLetterListState> emit,
  ) async {
    emit(state.copyWith(status: AppBlocStatus.loading, error: null));

    try {
      final turns = await _askRepository.getTurns();
      if (emit.isDone) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          turns: turns,
          error: null,
        ),
      );
    } on ApiException catch (error) {
      if (emit.isDone) return;
      emit(state.copyWith(status: AppBlocStatus.failure, error: error));
    }
  }
}
