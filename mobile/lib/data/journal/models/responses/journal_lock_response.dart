import 'package:freezed_annotation/freezed_annotation.dart';

part 'journal_lock_response.freezed.dart';
part 'journal_lock_response.g.dart';

/// Response body for POST /journal/lock.
@freezed
abstract class JournalLockResponse with _$JournalLockResponse {
  const factory JournalLockResponse({
    /// True when this lease was successfully re-locked.
    required bool locked,
  }) = _JournalLockResponse;

  factory JournalLockResponse.fromJson(Map<String, dynamic> json) =>
      _$JournalLockResponseFromJson(json);
}
