import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_page_entity.dart';
import 'package:lifelight/domain/ask/i_ask_repository.dart';
import 'package:lifelight/presentation/ask_read_reply/bloc/ask_read_reply_bloc.dart';

void main() {
  test('opens the requested turn and exposes the revealed reply', () async {
    final repository = _AskRepository();
    final bloc = AskReadReplyBloc(repository);
    final states = <AskReadReplyState>[];
    final subscription = bloc.stream.listen(states.add);

    bloc.add(const AskReadReplyEvent.started('turn-1'));
    await Future<void>.delayed(Duration.zero);

    expect(repository.openedTurnId, 'turn-1');
    expect(states.map((state) => state.status), [
      AppBlocStatus.loading,
      AppBlocStatus.success,
    ]);
    expect(bloc.state.turn, _turn);
    expect(bloc.state.error, isNull);

    await subscription.cancel();
    await bloc.close();
  });

  test('maps an opening failure to the reader failure state', () async {
    final repository = _AskRepository()
      ..openingError = ApiException.customError(errorMessage: 'offline');
    final bloc = AskReadReplyBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const AskReadReplyEvent.started('turn-1'));
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.status, AppBlocStatus.failure);
    expect(bloc.state.turn, isNull);
    expect(bloc.state.error?.message, 'offline');
  });
}

final _turn = AskTurnEntity(
  id: 'turn-1',
  sessionId: 'session-1',
  question: 'What should I focus on?',
  answer: 'Focus on steady work.',
  status: AskTurnStatus.answered,
  mode: AskMode.vedic,
  envelopeOpenedAt: DateTime.utc(2026, 9, 14, 9),
  answeredAt: DateTime.utc(2026, 9, 14, 8, 30),
  createdAt: DateTime.utc(2026, 9, 14, 8),
);

final class _AskRepository implements IAskRepository {
  String? openedTurnId;
  ApiException? openingError;

  @override
  Future<AskTurnPageEntity> getTurns({int page = 1, int limit = 20}) =>
      throw UnimplementedError();

  @override
  Future<AskTurnEntity> openTurn(String turnId) async {
    openedTurnId = turnId;
    if (openingError != null) throw openingError!;
    return _turn;
  }

  @override
  Future<AskTurnEntity> submitTurn(String question) =>
      throw UnimplementedError();
}
