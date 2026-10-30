part of 'conversation_list_bloc.dart';

@freezed
sealed class ConversationListEvent with _$ConversationListEvent {
  const factory ConversationListEvent.started() = ConversationListStarted;

  const factory ConversationListEvent.refreshed({Completer<void>? completion}) =
      ConversationListRefreshed;

  const factory ConversationListEvent.loadMoreRequested() =
      ConversationListLoadMoreRequested;

  const factory ConversationListEvent.summaryUpdated(
    ConversationSummary summary,
  ) = ConversationListSummaryUpdated;
}
