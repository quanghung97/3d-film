import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/conversation/entities/conversation_page.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';
import 'package:lifelight/presentation/conversation_list/bloc/conversation_list_bloc.dart';

void main() {
  test('loads the first cursor page on start', () async {
    final repository = _ConversationRepository();
    final bloc = ConversationListBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const ConversationListEvent.started());
    await Future<void>.delayed(Duration.zero);

    expect(repository.requestedCursors, [null]);
    expect(bloc.state.status, AppBlocStatus.success);
    expect(bloc.state.conversations, [_conversation]);
    expect(bloc.state.endCursor, 'cursor-next');
    expect(bloc.state.hasNextPage, isTrue);
  });

  test('retains loaded rows when refresh fails', () async {
    final repository = _ConversationRepository();
    final bloc = ConversationListBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const ConversationListEvent.started());
    await Future<void>.delayed(Duration.zero);

    repository.error = ApiException.customError(errorMessage: 'offline');
    bloc.add(const ConversationListEvent.refreshed());
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.status, AppBlocStatus.failure);
    expect(bloc.state.conversations, [_conversation]);
    expect(bloc.state.error?.message, 'offline');
  });

  test('appends a de-duplicated cursor page once', () async {
    final repository = _PagedConversationRepository();
    final bloc = ConversationListBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const ConversationListEvent.started());
    await Future<void>.delayed(Duration.zero);
    bloc.add(const ConversationListEvent.loadMoreRequested());
    await Future<void>.delayed(Duration.zero);

    expect(repository.requestedCursors, [null, 'cursor-next']);
    expect(bloc.state.conversations.map((conversation) => conversation.id), [
      'conversation-1',
      'conversation-2',
    ]);
    expect(bloc.state.hasNextPage, isFalse);

    bloc.add(const ConversationListEvent.loadMoreRequested());
    await Future<void>.delayed(Duration.zero);
    expect(repository.requestedCursors, [null, 'cursor-next']);
  });
}

final _conversation = ConversationSummary(
  id: 'conversation-1',
  title: 'Morning guidance',
  latestMessagePreview: 'Focus on one clear next step.',
  latestGenerationStatus: ConversationGenerationStatus.completed,
  hasUnreadReply: false,
  lastMessageAt: DateTime.utc(2026, 9, 14, 9, 30),
  createdAt: DateTime.utc(2026, 9, 14, 9),
);

final _secondConversation = ConversationSummary(
  id: 'conversation-2',
  title: 'Evening reflection',
  latestMessagePreview: 'Take one thing at a time.',
  latestGenerationStatus: ConversationGenerationStatus.generating,
  hasUnreadReply: false,
  lastMessageAt: DateTime.utc(2026, 9, 13, 9, 30),
  createdAt: DateTime.utc(2026, 9, 13, 9),
);

final class _ConversationRepository implements IConversationRepository {
  final requestedCursors = <String?>[];
  ApiException? error;

  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = 20,
  }) async {
    requestedCursors.add(after);
    if (error case final failure?) throw failure;
    return ConversationPage(
      conversations: [_conversation],
      endCursor: 'cursor-next',
      hasNextPage: true,
    );
  }

  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) =>
      throw UnimplementedError();
}

final class _PagedConversationRepository implements IConversationRepository {
  final requestedCursors = <String?>[];

  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = 20,
  }) async {
    requestedCursors.add(after);
    return after == null
        ? ConversationPage(
            conversations: [_conversation],
            endCursor: 'cursor-next',
            hasNextPage: true,
          )
        : ConversationPage(
            conversations: [_conversation, _secondConversation],
            endCursor: null,
            hasNextPage: false,
          );
  }

  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) =>
      throw UnimplementedError();
}
