import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/ask/apis/ask_api.dart';
import 'package:lifelight/data/ask/models/requests/create_ask_turn_request.dart';
import 'package:lifelight/data/ask/models/responses/ask_turn_response.dart';
import 'package:lifelight/data/ask/repositories/ask_repository_impl.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';

void main() {
  test('maps the Ask turns envelope to domain turns', () async {
    final repository = AskRepositoryImpl(_AskApi());

    final turns = await repository.getTurns();

    expect(turns, hasLength(1));
    expect(turns.single.id, 'turn-1');
    expect(turns.single.status, AskTurnStatus.answered);
  });

  test('submits an Ask question through the existing API contract', () async {
    final api = _AskApi();
    final repository = AskRepositoryImpl(api);

    final turn = await repository.submitTurn('What should I focus on?');

    expect(api.submittedRequest?.toJson(), {
      'question': 'What should I focus on?',
    });
    expect(turn.id, 'turn-2');
    expect(turn.status, AskTurnStatus.pending);
  });
}

final class _AskApi implements AskApi {
  CreateAskTurnRequest? submittedRequest;

  @override
  Future<ApiResponse<List<AskTurnResponse>>> getTurns() async => ApiResponse(
    success: true,
    message: 'Ask turns loaded',
    data: [
      AskTurnResponse(
        id: 'turn-1',
        sessionId: 'session-1',
        question: 'What should I focus on?',
        status: AskTurnStatus.answered,
        mode: AskMode.vedic,
        createdAt: DateTime.utc(2026, 9, 14, 8),
      ),
    ],
  );

  @override
  Future<ApiResponse<AskTurnResponse>> submitTurn(
    CreateAskTurnRequest request,
  ) async {
    submittedRequest = request;
    return ApiResponse(
      success: true,
      message: 'Ask turn accepted',
      data: AskTurnResponse(
        id: 'turn-2',
        sessionId: 'session-1',
        question: request.question,
        status: AskTurnStatus.pending,
        mode: AskMode.vedic,
        createdAt: DateTime.utc(2026, 9, 14, 8),
      ),
    );
  }
}
