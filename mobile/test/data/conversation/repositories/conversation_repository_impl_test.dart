import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/conversation/apis/conversation_api.dart';
import 'package:lifelight/data/conversation/datasources/conversation_stream_data_source.dart';
import 'package:lifelight/data/conversation/models/requests/create_conversation_request.dart';
import 'package:lifelight/data/conversation/models/requests/create_message_request.dart';
import 'package:lifelight/data/conversation/models/requests/mark_conversation_read_request.dart';
import 'package:lifelight/data/conversation/models/requests/report_message_request.dart';
import 'package:lifelight/data/conversation/models/responses/conversation_detail_response.dart';
import 'package:lifelight/data/conversation/models/responses/conversation_summary_response.dart';
import 'package:lifelight/data/conversation/models/responses/conversation_unread_status_response.dart';
import 'package:lifelight/data/conversation/models/responses/send_message_result_response.dart';
import 'package:lifelight/data/conversation/repositories/conversation_repository_impl.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_input.dart';

void main() {
  for (final hasUnreadReply in [true, false]) {
    test(
      'returns aggregate unread status $hasUnreadReply without listing',
      () async {
        final api = _ConversationApi()
          ..unreadStatusResponse = ApiResponse(
            success: true,
            message: 'OK',
            data: ConversationUnreadStatusResponse(
              hasUnreadReply: hasUnreadReply,
            ),
          );
        final repository = ConversationRepositoryImpl(
          api,
          ConversationStreamDataSource(Dio()),
        );

        expect(await repository.hasUnreadReplies(), hasUnreadReply);
        expect(api.unreadStatusRequests, 1);
        expect(api.requestedLimit, isNull);
      },
    );
  }

  test(
    'translates an unread error envelope into the existing typed failure',
    () async {
      final api = _ConversationApi()
        ..unreadStatusResponse = const ApiResponse(
          success: false,
          message: 'Session invalid',
          error: ApiError(code: 'AUTH-001'),
        );
      final repository = ConversationRepositoryImpl(
        api,
        ConversationStreamDataSource(Dio()),
      );

      await expectLater(
        repository.hasUnreadReplies(),
        throwsA(
          isA<AppFailure>().having(
            (failure) => failure.reason,
            'reason',
            AppFailureReason.invalidSession,
          ),
        ),
      );
    },
  );

  test('rejects a successful unread envelope without data', () async {
    final api = _ConversationApi()
      ..unreadStatusResponse = const ApiResponse(success: true, message: 'OK');
    final repository = ConversationRepositoryImpl(
      api,
      ConversationStreamDataSource(Dio()),
    );

    await expectLater(
      repository.hasUnreadReplies(),
      throwsA(isA<AppFailure>()),
    );
  });

  test(
    'translates unread transport failures instead of returning false',
    () async {
      final api = _ConversationApi()
        ..unreadStatusError = DioException(
          requestOptions: RequestOptions(path: '/conversations/unread-status'),
          type: DioExceptionType.connectionError,
        );
      final repository = ConversationRepositoryImpl(
        api,
        ConversationStreamDataSource(Dio()),
      );

      await expectLater(
        repository.hasUnreadReplies(),
        throwsA(
          isA<AppFailure>().having(
            (failure) => failure.reason,
            'reason',
            AppFailureReason.network,
          ),
        ),
      );
    },
  );

  test(
    'maps a cursor-paginated conversation envelope to domain values',
    () async {
      final api = _ConversationApi();
      final repository = ConversationRepositoryImpl(
        api,
        ConversationStreamDataSource(Dio()),
      );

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
    final repository = ConversationRepositoryImpl(
      api,
      ConversationStreamDataSource(Dio()),
    );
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
      // `mode` is REQUIRED by `CreateConversationDto` (the conversation's
      // astrology system is immutable after creation); `readingVoice` and
      // `readingLength` are the optional client snapshot the server falls back
      // to stored User values for. The repository defaults all three, so they
      // belong on the wire even when the input omits them.
      'mode': 'western',
      'readingVoice': 'beginner_friendly',
      'readingLength': 'brief',
      'currentLatitude': 10.8231,
      'currentLongitude': 106.6297,
    });
    expect(result.conversationId, 'conversation-1');
    expect(result.userMessageId, 'message-user-1');
    expect(result.assistantMessageId, 'message-assistant-1');
    expect(result.generationStatus, ConversationGenerationStatus.queued);
    expect(result.latestEventSequence, 1);
  });

  test('reads a detail page and maps its domain snapshot', () async {
    final api = _ConversationApi()
      ..detailResponse = ApiResponse(
        success: true,
        message: 'Conversation loaded',
        data: ConversationDetailResponse.fromJson(_detailJson()),
      );
    final repository = ConversationRepositoryImpl(
      api,
      ConversationStreamDataSource(Dio()),
    );

    final detail = await repository.getConversation(
      'conversation-1',
      after: 'older-cursor',
    );

    expect(api.detailConversationId, 'conversation-1');
    expect(api.detailAfter, 'older-cursor');
    expect(api.detailLimit, 20);
    expect(detail.messages.messages.single.id, 'assistant-message-1');
    expect(detail.messages.messages.single.isComplete, isFalse);
  });

  test(
    'sends a follow-up using the domain input and maps the result',
    () async {
      final api = _ConversationApi()
        ..sendMessageResponse = const ApiResponse(
          success: true,
          message: 'Accepted',
          data: SendMessageResultResponse(
            conversationId: 'conversation-1',
            userMessageId: 'message-user-2',
            assistantMessageId: 'message-assistant-2',
            generationStatus: ConversationGenerationStatus.queued,
            latestEventSequence: 1,
          ),
        );
      final repository = ConversationRepositoryImpl(
        api,
        ConversationStreamDataSource(Dio()),
      );

      final result = await repository.sendMessage(
        'conversation-1',
        SendMessageInput(
          clientMessageId: '550e8400-e29b-41d4-a716-446655440001',
          message: 'Can you explain that further?',
        ),
      );

      expect(api.sentConversationId, 'conversation-1');
      expect(api.sentRequest?.toJson(), {
        'clientMessageId': '550e8400-e29b-41d4-a716-446655440001',
        'message': 'Can you explain that further?',
      });
      expect(result.assistantMessageId, 'message-assistant-2');
    },
  );

  test(
    'delegates read and report commands with their canonical arguments',
    () async {
      final api = _ConversationApi();
      final repository = ConversationRepositoryImpl(
        api,
        ConversationStreamDataSource(Dio()),
      );

      await repository.markConversationRead('conversation-1', 'assistant-1');
      await repository.reportMessage(
        'message-assistant-1',
        'The response did not address my message.',
      );

      expect(api.readConversationId, 'conversation-1');
      expect(api.readRequest?.toJson(), {'assistantMessageId': 'assistant-1'});
      expect(api.reportMessageId, 'message-assistant-1');
      expect(api.reportRequest?.toJson(), {
        'reason': 'The response did not address my message.',
      });
    },
  );

  test(
    'translates an unsuccessful conversation envelope to a typed failure',
    () {
      final repository = ConversationRepositoryImpl(
        _ConversationApi()
          ..listResponse = const ApiResponse(
            success: false,
            message: 'Conversation quota exhausted',
            error: ApiError(code: 'QUOTA-001'),
          ),
        ConversationStreamDataSource(Dio()),
      );

      expect(
        repository.getConversations,
        throwsA(
          // The quota condition survives as a typed reason; the backend's own
          // sentence does not cross the boundary.
          isA<AppFailure>()
              .having(
                (failure) => failure.reason,
                'reason',
                AppFailureReason.quotaExceeded,
              )
              .having((failure) => failure.isQuotaExceeded, 'isQuota', isTrue),
        ),
      );
    },
  );
}

final class _ConversationApi implements ConversationApi {
  int unreadStatusRequests = 0;
  ApiResponse<ConversationUnreadStatusResponse>? unreadStatusResponse;
  Object? unreadStatusError;

  @override
  Future<ApiResponse<ConversationUnreadStatusResponse>>
  getUnreadStatus() async {
    unreadStatusRequests++;
    if (unreadStatusError case final error?) throw error;
    return unreadStatusResponse ?? (throw UnimplementedError());
  }

  String? requestedAfter;
  int? requestedLimit;
  CreateConversationRequest? createdRequest;
  ApiResponse<List<ConversationSummaryResponse>>? listResponse;
  String? detailConversationId;
  String? detailAfter;
  int? detailLimit;
  ApiResponse<ConversationDetailResponse>? detailResponse;
  String? sentConversationId;
  CreateMessageRequest? sentRequest;
  ApiResponse<SendMessageResultResponse>? sendMessageResponse;
  String? readConversationId;
  MarkConversationReadRequest? readRequest;
  String? reportMessageId;
  ReportMessageRequest? reportRequest;
  String? retryConversationId;
  String? retryUserMessageId;
  ApiResponse<SendMessageResultResponse>? retryResponse;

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

  @override
  Future<ApiResponse<ConversationDetailResponse>> getConversation(
    String conversationId, {
    required int limit,
    String? after,
  }) async {
    detailConversationId = conversationId;
    detailAfter = after;
    detailLimit = limit;
    return detailResponse ?? (throw UnimplementedError());
  }

  @override
  Future<ApiResponse<SendMessageResultResponse>> sendMessage(
    String conversationId,
    CreateMessageRequest request,
  ) async {
    sentConversationId = conversationId;
    sentRequest = request;
    return sendMessageResponse ?? (throw UnimplementedError());
  }

  @override
  Future<void> markConversationRead(
    String conversationId,
    MarkConversationReadRequest request,
  ) async {
    readConversationId = conversationId;
    readRequest = request;
  }

  @override
  Future<void> reportMessage(
    String assistantMessageId,
    ReportMessageRequest request,
  ) async {
    reportMessageId = assistantMessageId;
    reportRequest = request;
  }

  @override
  Future<ApiResponse<SendMessageResultResponse>> retryGeneration(
    String conversationId,
    String userMessageId,
  ) async {
    retryConversationId = conversationId;
    retryUserMessageId = userMessageId;
    return retryResponse!;
  }
}

Map<String, dynamic> _detailJson() => {
  'id': 'conversation-1',
  'title': 'How should I begin?',
  'settings': {
    'mode': 'western',
    'personaId': 'digital-soulmate',
    'language': 'en',
    'currentLatitude': null,
    'currentLongitude': null,
  },
  'messages': {
    'data': [
      {
        'id': 'assistant-message-1',
        'role': 'assistant',
        'content': 'A partial **answer**',
        'status': 'failed',
        'isComplete': false,
        'failureCode': 'AI-001',
        'replyToMessageId': 'user-message-1',
        'clientMessageId': null,
        'createdAt': '2026-09-16T01:00:00.000Z',
        'latestEventSequence': 4,
      },
    ],
    'meta': {
      'limit': 20,
      'startCursor': 'cursor-2',
      'endCursor': 'cursor-1',
      'hasNextPage': true,
      'hasPrevPage': false,
    },
  },
  'lastMessageAt': '2026-09-16T01:00:00.000Z',
  'lastReadAt': null,
  'createdAt': '2026-09-16T00:00:00.000Z',
};
