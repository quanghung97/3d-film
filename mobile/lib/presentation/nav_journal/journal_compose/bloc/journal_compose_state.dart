part of 'journal_compose_bloc.dart';

/// Single-class state for the write/edit screens (G-14..G-16).
///
/// [title]/[body] are the live draft; they only ever change via
/// `titleChanged`/`bodyChanged`, so a save/delete failure — including the
/// mid-compose re-lock this bloc treats specially (see the class doc) —
/// never touches them.
class JournalComposeState {
  const JournalComposeState({
    this.entryId,
    this.title = '',
    this.body = '',
    this.saveStatus = AppBlocStatus.initial,
    this.deleteStatus = AppBlocStatus.initial,
    this.unlockRequired = false,
    this.error,
    this.savedEntry,
  });

  /// `null` while composing a brand-new entry (G-14/G-15); the existing
  /// entry's id once hydrated for edit (G-16).
  final String? entryId;

  final String title;
  final String body;

  final AppBlocStatus saveStatus;
  final AppBlocStatus deleteStatus;

  /// True while a re-lock (`VAL-001 journal_pin_required` / `AUTH-013`) is
  /// pending acknowledgement; the screen reacts to this by pushing
  /// `Routes.journalPin` and clears it via `unlockAcknowledged` on return.
  final bool unlockRequired;

  /// The last non-unlock failure, for surfacing a toast/inline error.
  final ApiException? error;

  /// The entry returned by the most recent successful save.
  final JournalEntry? savedEntry;

  bool get isEditing => entryId != null;

  JournalComposeState copyWith({
    String? entryId,
    String? title,
    String? body,
    AppBlocStatus? saveStatus,
    AppBlocStatus? deleteStatus,
    bool? unlockRequired,
    ApiException? error,
    bool clearError = false,
    JournalEntry? savedEntry,
  }) {
    return JournalComposeState(
      entryId: entryId ?? this.entryId,
      title: title ?? this.title,
      body: body ?? this.body,
      saveStatus: saveStatus ?? this.saveStatus,
      deleteStatus: deleteStatus ?? this.deleteStatus,
      unlockRequired: unlockRequired ?? this.unlockRequired,
      error: clearError ? null : (error ?? this.error),
      savedEntry: savedEntry ?? this.savedEntry,
    );
  }
}
