import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_journal_entry_request.freezed.dart';
part 'update_journal_entry_request.g.dart';

/// JSON body for `PATCH /journal/entries/:id` — updates an entry's body and
/// title. `entryTimestamp` and the attached calendar day are immutable.
///
/// The backend DTO distinguishes an omitted `title` key (keep the stored
/// title) from an explicit `null` (clear it). This client always sends
/// [title] explicitly — the caller supplies the exact title state it wants
/// stored, including `null` to clear — so the "omit to keep" branch is
/// intentionally not reachable from this request.
@freezed
abstract class UpdateJournalEntryRequest with _$UpdateJournalEntryRequest {
  const factory UpdateJournalEntryRequest({
    /// Updated journal body text under `body`.
    required String body,

    /// Updated entry title under `title`; `null` clears the stored title.
    required String? title,
  }) = _UpdateJournalEntryRequest;

  factory UpdateJournalEntryRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateJournalEntryRequestFromJson(json);
}
