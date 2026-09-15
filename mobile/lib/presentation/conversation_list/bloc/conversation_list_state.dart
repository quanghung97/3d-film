part of 'conversation_list_bloc.dart';

@freezed
abstract class ConversationListState with _$ConversationListState {
  const factory ConversationListState({
    @Default(AppBlocStatus.initial) AppBlocStatus status,
    @Default(<ConversationSummary>[]) List<ConversationSummary> conversations,
    String? endCursor,
    @Default(false) bool hasNextPage,
    @Default(false) bool isLoadingMore,
    ApiException? error,
  }) = _ConversationListState;
}
