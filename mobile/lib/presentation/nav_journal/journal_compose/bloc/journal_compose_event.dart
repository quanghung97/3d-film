part of 'journal_compose_bloc.dart';

sealed class JournalComposeEvent {
  const JournalComposeEvent();

  /// Initializes the draft. Omit [entry] for the create flow (G-14/G-15);
  /// pass the existing [JournalEntry] to hydrate the edit flow (G-16).
  const factory JournalComposeEvent.started({JournalEntry? entry}) =
      JournalComposeStarted;

  const factory JournalComposeEvent.titleChanged(String title) =
      JournalComposeTitleChanged;

  const factory JournalComposeEvent.bodyChanged(String body) =
      JournalComposeBodyChanged;

  const factory JournalComposeEvent.saveRequested() =
      JournalComposeSaveRequested;

  const factory JournalComposeEvent.deleteRequested() =
      JournalComposeDeleteRequested;

  /// Dispatched once the PIN screen pushed for a mid-compose re-lock has
  /// unlocked again, clearing [JournalComposeState.unlockRequired] so the
  /// screen can pop it a second time without re-navigating.
  const factory JournalComposeEvent.unlockAcknowledged() =
      JournalComposeUnlockAcknowledged;
}

final class JournalComposeStarted extends JournalComposeEvent {
  const JournalComposeStarted({this.entry});

  final JournalEntry? entry;
}

final class JournalComposeTitleChanged extends JournalComposeEvent {
  const JournalComposeTitleChanged(this.title);

  final String title;
}

final class JournalComposeBodyChanged extends JournalComposeEvent {
  const JournalComposeBodyChanged(this.body);

  final String body;
}

final class JournalComposeSaveRequested extends JournalComposeEvent {
  const JournalComposeSaveRequested();
}

final class JournalComposeDeleteRequested extends JournalComposeEvent {
  const JournalComposeDeleteRequested();
}

final class JournalComposeUnlockAcknowledged extends JournalComposeEvent {
  const JournalComposeUnlockAcknowledged();
}
