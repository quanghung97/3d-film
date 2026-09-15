import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_page_entity.dart';
import 'package:lifelight/domain/ask/i_ask_repository.dart';
import 'package:lifelight/presentation/ask_priest/bloc/ask_priest_bloc.dart';

void main() {
  test('submits a letter through the compose-only Ask BLoC', () async {
    final repository = _AskRepository();
    final bloc = AskPriestBloc(repository);
    final states = <AskPriestState>[];
    final subscription = bloc.stream.listen(states.add);

    bloc.add(const AskPriestEvent.submitted('What should I focus on?'));
    await Future<void>.delayed(Duration.zero);

    expect(repository.submittedQuestion, 'What should I focus on?');
    expect(states.map((state) => state.status), [
      AppBlocStatus.loading,
      AppBlocStatus.success,
    ]);
    expect(bloc.state.submittedTurn?.id, 'turn-1');

    await subscription.cancel();
    await bloc.close();
  });
}

final class _AskRepository implements IAskRepository {
  String? submittedQuestion;

  @override
  Future<AskTurnPageEntity> getTurns({int page = 1, int limit = 20}) =>
      throw UnimplementedError();

  @override
  Future<AskTurnEntity> openTurn(String turnId) => throw UnimplementedError();

  @override
  Future<AskTurnEntity> submitTurn(String question) async {
    submittedQuestion = question;
    return AskTurnEntity(
      id: 'turn-1',
      sessionId: 'session-1',
      question: question,
      status: AskTurnStatus.pending,
      mode: AskMode.vedic,
      createdAt: DateTime.utc(2026, 9, 14, 8),
    );
  }
}
