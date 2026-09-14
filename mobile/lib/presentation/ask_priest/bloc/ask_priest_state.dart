part of 'ask_priest_bloc.dart';

@freezed
abstract class AskPriestState with _$AskPriestState {
  const factory AskPriestState({
    @Default(AppBlocStatus.initial) AppBlocStatus status,
    AskTurnEntity? submittedTurn,
    ApiException? error,
  }) = _AskPriestState;
}
