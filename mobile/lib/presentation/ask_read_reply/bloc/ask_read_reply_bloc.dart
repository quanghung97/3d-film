import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/domain/ask/i_ask_repository.dart';

part 'ask_read_reply_bloc.freezed.dart';
part 'ask_read_reply_event.dart';
part 'ask_read_reply_state.dart';

@injectable
class AskReadReplyBloc extends Bloc<AskReadReplyEvent, AskReadReplyState> {
  AskReadReplyBloc(this._askRepository) : super(const AskReadReplyState()) {
    on<AskReadReplyStarted>(_onStarted);
  }

  final IAskRepository _askRepository;

  Future<void> _onStarted(
    AskReadReplyStarted event,
    Emitter<AskReadReplyState> emit,
  ) async {
    if (state.status.isLoading) return;

    emit(state.copyWith(status: AppBlocStatus.loading, error: null));

    try {
      final turn = await _askRepository.openTurn(event.turnId);
      if (emit.isDone) return;
      emit(
        state.copyWith(status: AppBlocStatus.success, turn: turn, error: null),
      );
    } on ApiException catch (error) {
      if (emit.isDone) return;
      emit(state.copyWith(status: AppBlocStatus.failure, error: error));
    }
  }
}
