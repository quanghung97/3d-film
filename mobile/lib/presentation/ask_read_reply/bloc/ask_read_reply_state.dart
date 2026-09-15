part of 'ask_read_reply_bloc.dart';

@freezed
abstract class AskReadReplyState with _$AskReadReplyState {
  const factory AskReadReplyState({
    @Default(AppBlocStatus.initial) AppBlocStatus status,
    AskTurnEntity? turn,
    ApiException? error,
  }) = _AskReadReplyState;
}
