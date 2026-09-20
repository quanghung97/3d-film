import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/conversation/apis/conversation_api.dart';
import 'package:lifelight/data/conversation/datasources/conversation_stream_data_source.dart';
import 'package:lifelight/data/conversation/models/requests/create_conversation_request.dart';
import 'package:lifelight/data/conversation/models/requests/create_message_request.dart';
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
  }) async {
    try {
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
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<SendMessageResult> createConversation(
    CreateConversationInput input,
  ) async {
    try {
      final response = await _api.createConversation(
        CreateConversationRequest.fromInput(input),
      );
      return response.requireData().toEntity();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<ConversationDetail> getConversation(
    String conversationId, {
    String? after,
    int limit = IConversationRepository.defaultPageSize,
  }) async {
    try {
      return (await _api.getConversation(
        conversationId,
        after: after,
        limit: limit,
      )).requireData().toEntity();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<SendMessageResult> sendMessage(
    String conversationId,
    SendMessageInput input,
  ) async {
    try {
      return (await _api.sendMessage(
        conversationId,
        CreateMessageRequest.fromInput(input),
      )).requireData().toEntity();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<SendMessageResult> retryGeneration(
    String conversationId,
    String userMessageId,
  ) async {
    try {
      return (await _api.retryGeneration(
        conversationId,
        userMessageId,
      )).requireData().toEntity();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Stream<ConversationStreamEvent> streamMessage(
    String assistantMessageId, {
    required int after,
  }) => _streamDataSource.streamMessage(assistantMessageId, after: after);

  @override
  Future<void> markConversationRead(String conversationId) async {
    try {
      await _api.markConversationRead(conversationId);
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<void> reportMessage(String assistantMessageId, String reason) async {
    try {
      await _api.reportMessage(
        assistantMessageId,
        ReportMessageRequest(reason: reason),
      );
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }
}
