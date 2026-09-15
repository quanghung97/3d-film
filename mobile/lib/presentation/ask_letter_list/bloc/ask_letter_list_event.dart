part of 'ask_letter_list_bloc.dart';

@freezed
sealed class AskLetterListEvent with _$AskLetterListEvent {
  const factory AskLetterListEvent.started() = AskLetterListStarted;

  const factory AskLetterListEvent.refreshed() = AskLetterListRefreshed;

  const factory AskLetterListEvent.loadMoreRequested() =
      AskLetterListLoadMoreRequested;
}
