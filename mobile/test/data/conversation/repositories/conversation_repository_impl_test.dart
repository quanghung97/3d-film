import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/conversation/apis/conversation_api.dart';
import 'package:lifelight/data/conversation/models/requests/create_conversation_request.dart';
import 'package:lifelight/data/conversation/models/responses/conversation_summary_response.dart';
import 'package:lifelight/data/conversation/models/responses/send_message_result_response.dart';
import 'package:lifelight/data/conversation/repositories/conversation_repository_impl.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';

void main() {
  test(
    'maps a cursor-paginated conversation envelope to domain values',
    () async {
      final api = _ConversationApi();
      final repository = ConversationRepositoryImpl(api);

      final page = await repository.getConversations(
        after: 'cursor-before',
        limit: 10,
      );

      expect(api.requestedAfter, 'cursor-before');
      expect(api.requestedLimit, 10);
      expect(page.conversations, hasLength(1));
      expect(page.conversations.single.id, 'conversation-1');
      expect(
        page.conversations.single.latestGenerationStatus,
        ConversationGenerationStatus.generating,
      );
      expect(page.endCursor, 'cursor-next');
      expect(page.hasNextPage, isTrue);
    },
  );

  test('creates a conversation and maps the accepted result', () async {
    final api = _ConversationApi();
    final repository = ConversationRepositoryImpl(api);
    final input = CreateConversationInput(
      clientMessageId: '550e8400-e29b-41d4-a716-446655440000',
      message: 'What should I focus on next?',
      language: 'en',
      currentLatitude: 10.8231,
      currentLongitude: 106.6297,
    );

    final result = await repository.createConversation(input);

    expect(api.createdRequest?.toJson(), {
      'clientMessageId': '550e8400-e29b-41d4-a716-446655440000',
      'message': 'What should I focus on next?',
      'language': 'en',
      'currentLatitude': 10.8231,
      'currentLongitude': 106.6297,
    });
    expect(result.conversationId, 'conversation-1');
    expect(result.userMessageId, 'message-user-1');
    expect(result.assistantMessageId, 'message-assistant-1');
    expect(result.generationStatus, ConversationGenerationStatus.queued);
    expect(result.latestEventSequence, 1);
  });

  test('translates an unsuccessful conversation envelope to ApiException', () {
    final repository = ConversationRepositoryImpl(
      _ConversationApi()
        ..listResponse = const ApiResponse(
          success: false,
          message: 'Conversation quota exhausted',
          error: ApiError(code: 'QUOTA-001'),
        ),
    );

    expect(
      repository.getConversations,
      throwsA(
        isA<ApiException>()
            .having((error) => error.code, 'code', 'QUOTA-001')
            .having(
              (error) => error.message,
              'message',
              'Conversation quota exhausted',
            ),
      ),
    );
  });
}

final class _ConversationApi implements ConversationApi {
  String? requestedAfter;
  int? requestedLimit;
  CreateConversationRequest? createdRequest;
  ApiResponse<List<ConversationSummaryResponse>>? listResponse;

  @override
  Future<ApiResponse<List<ConversationSummaryResponse>>> getConversations({
    required int limit,
    String? after,
  }) async {
    requestedAfter = after;
    requestedLimit = limit;
    if (listResponse case final response?) return response;
    return ApiResponse(
      success: true,
      message: 'Conversations loaded',
      data: [
        ConversationSummaryResponse(
          id: 'conversation-1',
          title: 'Morning guidance',
          latestMessagePreview: 'Generating a clear answer.',
          latestGenerationStatus: ConversationGenerationStatus.generating,
          hasUnreadReply: false,
          lastMessageAt: DateTime.utc(2026, 9, 14, 9, 30),
          createdAt: DateTime.utc(2026, 9, 14, 9),
        ),
      ],
      meta: const ApiPaginationMeta(
        limit: 10,
        hasNextPage: true,
        hasPrevPage: true,
        endCursor: 'cursor-next',
      ),
    );
  }

  @override
  Future<ApiResponse<SendMessageResultResponse>> createConversation(
    CreateConversationRequest request,
  ) async {
    createdRequest = request;
    return const ApiResponse(
      success: true,
      message: 'Accepted',
      data: SendMessageResultResponse(
        conversationId: 'conversation-1',
        userMessageId: 'message-user-1',
        assistantMessageId: 'message-assistant-1',
        generationStatus: ConversationGenerationStatus.queued,
        latestEventSequence: 1,
      ),
    );
  }
}
