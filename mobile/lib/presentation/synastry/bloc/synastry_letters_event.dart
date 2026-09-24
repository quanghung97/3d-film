part of 'synastry_letters_bloc.dart';

@freezed
sealed class SynastryLettersEvent with _$SynastryLettersEvent {
  /// Loads page 1. [turnId] is the notified turn to focus, when the screen
  /// was opened from a Synastry push/banner; null for ordinary entry.
  const factory SynastryLettersEvent.started({String? turnId}) =
      SynastryLettersStarted;

  const factory SynastryLettersEvent.refreshed() = SynastryLettersRefreshed;

  const factory SynastryLettersEvent.loadMoreRequested() =
      SynastryLettersLoadMoreRequested;
}
