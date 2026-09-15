import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_page_entity.dart';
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
    expect(bloc.state.hasNextPage, isFalse);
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

  test('appends the next page and stops at the server boundary', () async {
    final repository = _PagedAskRepository();
    final bloc = AskLetterListBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const AskLetterListEvent.started());
    await Future<void>.delayed(Duration.zero);
    bloc.add(const AskLetterListEvent.loadMoreRequested());
    await Future<void>.delayed(Duration.zero);

    expect(repository.requestedPages, [1, 2]);
    expect(bloc.state.turns.map((turn) => turn.id), ['turn-1', 'turn-2']);
    expect(bloc.state.page, 2);
    expect(bloc.state.hasNextPage, isFalse);

    bloc.add(const AskLetterListEvent.loadMoreRequested());
    await Future<void>.delayed(Duration.zero);
    expect(repository.requestedPages, [1, 2]);
  });

  test('retains loaded turns when loading the next page fails', () async {
    final repository = _PagedAskRepository()..failNextPage = true;
    final bloc = AskLetterListBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const AskLetterListEvent.started());
    await Future<void>.delayed(Duration.zero);
    bloc.add(const AskLetterListEvent.loadMoreRequested());
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.status, AppBlocStatus.failure);
    expect(bloc.state.turns, [_turn]);
    expect(bloc.state.isLoadingMore, isFalse);
    expect(bloc.state.hasNextPage, isTrue);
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
  Future<AskTurnPageEntity> getTurns({int page = 1, int limit = 20}) async {
    if (error != null) throw error!;
    return AskTurnPageEntity(turns: [_turn], hasNextPage: false);
  }

  @override
  Future<AskTurnEntity> openTurn(String turnId) => throw UnimplementedError();

  @override
  Future<AskTurnEntity> submitTurn(String question) =>
      throw UnimplementedError();
}

final class _PagedAskRepository implements IAskRepository {
  final requestedPages = <int>[];
  bool failNextPage = false;

  @override
  Future<AskTurnPageEntity> getTurns({int page = 1, int limit = 20}) async {
    requestedPages.add(page);
    if (page == 2 && failNextPage) {
      failNextPage = false;
      throw ApiException.customError(errorMessage: 'offline');
    }
    return page == 1
        ? AskTurnPageEntity(turns: [_turn], hasNextPage: true)
        : AskTurnPageEntity(turns: [_turn2], hasNextPage: false);
  }

  @override
  Future<AskTurnEntity> openTurn(String turnId) => throw UnimplementedError();

  @override
  Future<AskTurnEntity> submitTurn(String question) =>
      throw UnimplementedError();
}

final _turn2 = AskTurnEntity(
  id: 'turn-2',
  sessionId: 'session-1',
  question: 'How should I begin?',
  status: AskTurnStatus.answered,
  mode: AskMode.vedic,
  createdAt: DateTime.utc(2026, 9, 13, 8),
);
