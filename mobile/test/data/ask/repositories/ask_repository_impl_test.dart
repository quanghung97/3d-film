import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/ask/apis/ask_api.dart';
import 'package:lifelight/data/ask/models/requests/create_ask_turn_request.dart';
import 'package:lifelight/data/ask/models/responses/ask_turn_response.dart';
import 'package:lifelight/data/ask/repositories/ask_repository_impl.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';

void main() {
  test('maps the Ask turns envelope to domain turns', () async {
    final api = _AskApi();
    final repository = AskRepositoryImpl(api);

    final page = await repository.getTurns(page: 2, limit: 10);

    expect(api.requestedPage, 2);
    expect(api.requestedLimit, 10);
    expect(page.turns, hasLength(1));
    expect(page.turns.single.id, 'turn-1');
    expect(page.turns.single.status, AskTurnStatus.answered);
    expect(page.turns.single.answer, '**Focus** on steady work.');
    expect(page.hasNextPage, isTrue);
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

  test('opens a turn by id and maps the revealed answer', () async {
    final api = _AskApi();
    final repository = AskRepositoryImpl(api);

    final turn = await repository.openTurn('turn-1');

    expect(api.openedTurnId, 'turn-1');
    expect(turn.answer, 'Focus on steady work.');
    expect(turn.envelopeOpenedAt, isNotNull);
  });
}

final class _AskApi implements AskApi {
  CreateAskTurnRequest? submittedRequest;
  String? openedTurnId;
  int? requestedPage;
  int? requestedLimit;

  @override
  Future<ApiResponse<List<AskTurnResponse>>> getTurns({
    required int page,
    required int limit,
  }) async {
    requestedPage = page;
    requestedLimit = limit;
    return ApiResponse(
      success: true,
      message: 'Ask turns loaded',
      data: [
        AskTurnResponse(
          id: 'turn-1',
          sessionId: 'session-1',
          question: 'What should I focus on?',
          answerPreview: '**Focus** on steady work.',
          status: AskTurnStatus.answered,
          mode: AskMode.vedic,
          createdAt: DateTime.utc(2026, 9, 14, 8),
        ),
      ],
      meta: ApiPaginationMeta(
        limit: limit,
        hasNextPage: true,
        hasPrevPage: page > 1,
        page: page,
        total: 2,
        totalPages: 2,
      ),
    );
  }

  @override
  Future<ApiResponse<AskTurnResponse>> openTurn(String turnId) async {
    openedTurnId = turnId;
    return ApiResponse(
      success: true,
      message: 'Ask turn opened',
      data: AskTurnResponse(
        id: turnId,
        sessionId: 'session-1',
        question: 'What should I focus on?',
        answer: 'Focus on steady work.',
        status: AskTurnStatus.answered,
        mode: AskMode.vedic,
        envelopeOpenedAt: DateTime.utc(2026, 9, 14, 9),
        createdAt: DateTime.utc(2026, 9, 14, 8),
      ),
    );
  }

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
