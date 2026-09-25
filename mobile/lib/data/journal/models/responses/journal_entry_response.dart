import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';

part 'journal_entry_response.freezed.dart';
part 'journal_entry_response.g.dart';

/// Wire shape of the backend's `JournalEntryDto`
/// (`backend/src/modules/journal/dto/journal-entry.dto.ts`), returned by the
/// entry list/create/update endpoints.
@freezed
abstract class JournalEntryResponse with _$JournalEntryResponse {
  const factory JournalEntryResponse({
    /// Stable entry identifier under `id`.
    required String id,

    /// Id of the owning CalendarDay row under `calendarDayId`.
    required String calendarDayId,

    /// Journal body text under `body` (decrypted server-side).
    required String body,

    /// Optional entry title under `title`; `null` for entries saved without
    /// one or created before titles existed. Preserved as `null`, never
    /// coerced to an empty string — the UI decides the display fallback.
    required String? title,

    /// Server-owned creation moment under `entryTimestamp`, ISO-8601.
    required DateTime entryTimestamp,

    /// Row creation timestamp under `createdAt`, ISO-8601.
    required DateTime createdAt,

    /// Row last-update timestamp under `updatedAt`, ISO-8601.
    required DateTime updatedAt,
  }) = _JournalEntryResponse;

  factory JournalEntryResponse.fromJson(Map<String, dynamic> json) =>
      _$JournalEntryResponseFromJson(json);
}

extension JournalEntryResponseMapping on JournalEntryResponse {
  /// Converts the transport entry into the domain journal entry.
  JournalEntry toEntity() => JournalEntry(
    id: id,
    calendarDayId: calendarDayId,
    body: body,
    title: title,
    entryTimestamp: entryTimestamp,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}
