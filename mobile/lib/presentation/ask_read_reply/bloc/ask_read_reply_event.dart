part of 'ask_read_reply_bloc.dart';

@freezed
sealed class AskReadReplyEvent with _$AskReadReplyEvent {
  const factory AskReadReplyEvent.started(String turnId) = AskReadReplyStarted;
}
