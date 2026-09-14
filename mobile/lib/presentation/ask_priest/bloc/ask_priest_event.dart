part of 'ask_priest_bloc.dart';

@freezed
sealed class AskPriestEvent with _$AskPriestEvent {
  const factory AskPriestEvent.submitted(String question) = AskPriestSubmitted;
}
