import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/domain/ask/i_ask_repository.dart';

part 'ask_priest_bloc.freezed.dart';
part 'ask_priest_event.dart';
part 'ask_priest_state.dart';

@injectable
class AskPriestBloc extends Bloc<AskPriestEvent, AskPriestState> {
  AskPriestBloc(this._askRepository) : super(const AskPriestState()) {
    on<AskPriestSubmitted>(_onSubmitted);
  }

  final IAskRepository _askRepository;

  Future<void> _onSubmitted(
    AskPriestSubmitted event,
    Emitter<AskPriestState> emit,
  ) async {
    emit(state.copyWith(status: AppBlocStatus.loading, error: null));

    try {
      final turn = await _askRepository.submitTurn(event.question);
      if (emit.isDone) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          submittedTurn: turn,
          error: null,
        ),
      );
    } on ApiException catch (error) {
      if (emit.isDone) return;
      emit(state.copyWith(status: AppBlocStatus.failure, error: error));
    }
  }
}
