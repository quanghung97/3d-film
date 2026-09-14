part of 'ask_letter_list_bloc.dart';

@freezed
abstract class AskLetterListState with _$AskLetterListState {
  const factory AskLetterListState({
    @Default(AppBlocStatus.initial) AppBlocStatus status,
    @Default(<AskTurnEntity>[]) List<AskTurnEntity> turns,
    ApiException? error,
  }) = _AskLetterListState;
}
