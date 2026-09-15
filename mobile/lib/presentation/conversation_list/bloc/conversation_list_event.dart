part of 'conversation_list_bloc.dart';

@freezed
sealed class ConversationListEvent with _$ConversationListEvent {
  const factory ConversationListEvent.started() = ConversationListStarted;

  const factory ConversationListEvent.refreshed() = ConversationListRefreshed;

  const factory ConversationListEvent.loadMoreRequested() =
      ConversationListLoadMoreRequested;
}
