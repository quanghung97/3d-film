import 'package:freezed_annotation/freezed_annotation.dart';

part 'journal_delete_entry_response.freezed.dart';
part 'journal_delete_entry_response.g.dart';

/// Response body for `DELETE /journal/entries/:id` on success.
@freezed
abstract class JournalDeleteEntryResponse with _$JournalDeleteEntryResponse {
  const factory JournalDeleteEntryResponse({
    /// Always `true` on a 200 response under `deleted`; a missing entry
    /// never reaches this shape (`RES-001` 404 instead).
    required bool deleted,
  }) = _JournalDeleteEntryResponse;

  factory JournalDeleteEntryResponse.fromJson(Map<String, dynamic> json) =>
      _$JournalDeleteEntryResponseFromJson(json);
}
