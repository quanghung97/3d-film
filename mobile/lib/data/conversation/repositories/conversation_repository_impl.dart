import 'package:injectable/injectable.dart';
import 'package:lifelight/data/core/failures/repository_failure_guard.dart';
import 'package:lifelight/data/conversation/apis/conversation_api.dart';
import 'package:lifelight/data/conversation/datasources/conversation_stream_data_source.dart';
import 'package:lifelight/data/conversation/models/requests/create_conversation_request.dart';
import 'package:lifelight/data/conversation/models/requests/create_message_request.dart';
import 'package:lifelight/data/conversation/models/requests/mark_conversation_read_request.dart';
import 'package:lifelight/data/conversation/models/requests/report_message_request.dart';
import 'package:lifelight/data/conversation/models/responses/conversation_detail_response.dart';
import 'package:lifelight/data/conversation/models/responses/conversation_summary_response.dart';
import 'package:lifelight/data/conversation/models/responses/send_message_result_response.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/domain/conversation/entities/conversation_page.dart';
import 'package:lifelight/domain/conversation/entities/conversation_detail.dart';
import 'package:lifelight/domain/conversation/entities/conversation_stream_event.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';

/// Backend-backed implementation of the Conversation repository contract.
@LazySingleton(as: IConversationRepository)
class ConversationRepositoryImpl implements IConversationRepository {
  ConversationRepositoryImpl(this._api, this._streamDataSource);

  final ConversationApi _api;
  final ConversationStreamDataSource _streamDataSource;

  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = IConversationRepository.defaultPageSize,
  }) async => guardFailure(() async {
    final response = await _api.getConversations(after: after, limit: limit);
    final conversations = response
        .requireData()
        .map((conversation) => conversation.toEntity())
        .toList(growable: false);
    return ConversationPage(
      conversations: conversations,
      endCursor: response.meta?.endCursor,
      hasNextPage: response.meta?.hasNextPage ?? false,
    );
  });

  @override
  Future<bool> hasUnreadReplies() => guardFailure(() async {
    return (await _api.getUnreadStatus()).requireData().hasUnreadReply;
  });

  @override
  Future<SendMessageResult> createConversation(
    CreateConversationInput input,
  ) async => guardFailure(() async {
    final response = await _api.createConversation(
      CreateConversationRequest.fromInput(input),
    );
    return response.requireData().toEntity();
  });

  @override
  Future<ConversationDetail> getConversation(
    String conversationId, {
    String? after,
    int limit = IConversationRepository.defaultPageSize,
  }) async => guardFailure(() async {
    return (await _api.getConversation(
      conversationId,
      after: after,
      limit: limit,
    )).requireData().toEntity();
  });

  @override
  Future<SendMessageResult> sendMessage(
    String conversationId,
    SendMessageInput input,
  ) async => guardFailure(() async {
    return (await _api.sendMessage(
      conversationId,
      CreateMessageRequest.fromInput(input),
    )).requireData().toEntity();
  });

  @override
  Future<SendMessageResult> retryGeneration(
    String conversationId,
    String userMessageId,
  ) async => guardFailure(() async {
    return (await _api.retryGeneration(
      conversationId,
      userMessageId,
    )).requireData().toEntity();
  });

  @override
  Stream<ConversationStreamEvent> streamMessage(
    String assistantMessageId, {
    required int after,
  }) => _streamDataSource.streamMessage(assistantMessageId, after: after);

  @override
  Future<void> markConversationRead(
    String conversationId,
    String assistantMessageId,
  ) async => guardFailure(() async {
    await _api.markConversationRead(
      conversationId,
      MarkConversationReadRequest(assistantMessageId: assistantMessageId),
    );
  });

  @override
  Future<void> reportMessage(String assistantMessageId, String reason) async =>
      guardFailure(() async {
        await _api.reportMessage(
          assistantMessageId,
          ReportMessageRequest(reason: reason),
        );
      });
}
