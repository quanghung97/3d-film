import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_journal_entry_request.freezed.dart';
part 'create_journal_entry_request.g.dart';

/// JSON body for `POST /journal/entries` — creates a journal entry. The
/// server always stamps `entryTimestamp` with the current time; a client
/// value is never sent.
@freezed
abstract class CreateJournalEntryRequest with _$CreateJournalEntryRequest {
  const factory CreateJournalEntryRequest({
    /// Journal body text under `body` (encrypted at rest server-side).
    required String body,

    /// Optional entry title under `title`; the key is omitted entirely when
    /// null so the backend keeps its own "no title" default rather than
    /// receiving an explicit empty/null value.
    @JsonKey(includeIfNull: false) String? title,
  }) = _CreateJournalEntryRequest;

  factory CreateJournalEntryRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateJournalEntryRequestFromJson(json);
}
