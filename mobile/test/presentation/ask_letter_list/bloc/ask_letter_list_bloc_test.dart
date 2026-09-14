import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/domain/ask/i_ask_repository.dart';
import 'package:lifelight/presentation/ask_letter_list/bloc/ask_letter_list_bloc.dart';

void main() {
  test('started loads Ask turns through AppBlocStatus', () async {
    final bloc = AskLetterListBloc(_AskRepository());
    final states = <AskLetterListState>[];
    final subscription = bloc.stream.listen(states.add);

    bloc.add(const AskLetterListEvent.started());
    await Future<void>.delayed(Duration.zero);

    expect(states.map((state) => state.status), [
      AppBlocStatus.loading,
      AppBlocStatus.success,
    ]);
    expect(bloc.state.turns, [_turn]);
    expect(bloc.state.error, isNull);

    await subscription.cancel();
    await bloc.close();
  });

  test('refresh retains loaded turns when the request fails', () async {
    final repository = _AskRepository();
    final bloc = AskLetterListBloc(repository);
    bloc.add(const AskLetterListEvent.started());
    await Future<void>.delayed(Duration.zero);

    repository.error = ApiException.customError(errorMessage: 'offline');
    final states = <AskLetterListState>[];
    final subscription = bloc.stream.listen(states.add);
    bloc.add(const AskLetterListEvent.refreshed());
    await Future<void>.delayed(Duration.zero);

    expect(states[0].status, AppBlocStatus.loading);
    expect(states[0].turns, [_turn]);
    expect(states[1].status, AppBlocStatus.failure);
    expect(states[1].turns, [_turn]);
    expect(states[1].error?.message, 'offline');

    await subscription.cancel();
    await bloc.close();
  });
}

final _turn = AskTurnEntity(
  id: 'turn-1',
  sessionId: 'session-1',
  question: 'What should I focus on?',
  status: AskTurnStatus.answered,
  mode: AskMode.vedic,
  createdAt: DateTime.utc(2026, 9, 14, 8),
);

final class _AskRepository implements IAskRepository {
  ApiException? error;

  @override
  Future<List<AskTurnEntity>> getTurns() async {
    if (error != null) throw error!;
    return [_turn];
  }

  @override
  Future<AskTurnEntity> submitTurn(String question) =>
      throw UnimplementedError();
}
