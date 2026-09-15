part of 'ask_letter_list_bloc.dart';

@freezed
abstract class AskLetterListState with _$AskLetterListState {
  const factory AskLetterListState({
    @Default(AppBlocStatus.initial) AppBlocStatus status,
    @Default(<AskTurnEntity>[]) List<AskTurnEntity> turns,
    @Default(0) int page,
    @Default(true) bool hasNextPage,
    @Default(false) bool isLoadingMore,
    ApiException? error,
  }) = _AskLetterListState;
}
