import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/conversation/apis/conversation_api.dart';
import 'package:lifelight/data/conversation/models/requests/create_conversation_request.dart';
import 'package:lifelight/data/conversation/models/responses/conversation_summary_response.dart';
import 'package:lifelight/data/conversation/models/responses/send_message_result_response.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/domain/conversation/entities/conversation_page.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';

/// Backend-backed implementation of the Conversation list/create contract.
@LazySingleton(as: IConversationRepository)
class ConversationRepositoryImpl implements IConversationRepository {
  ConversationRepositoryImpl(this._api);

  final ConversationApi _api;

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
}
