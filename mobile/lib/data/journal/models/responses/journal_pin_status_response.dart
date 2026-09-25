import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/journal/entities/journal_pin_status.dart';

part 'journal_pin_status_response.freezed.dart';
part 'journal_pin_status_response.g.dart';

/// Wire shape of `GET /journal/pin/status`.
@freezed
abstract class JournalPinStatusResponse with _$JournalPinStatusResponse {
  const factory JournalPinStatusResponse({
    /// Whether the authenticated account has a journal PIN configured.
    required bool set,

    /// Whether the authenticated account's journal unlock window is active.
    required bool unlocked,

    /// Opaque active journal lease ID, or null while locked. Optional for older servers.
    String? leaseId,

    /// Lease expiry in ISO-8601 form, or null while locked. Optional for older servers.
    DateTime? unlockedUntil,

    /// Lockout deadline under `lockedUntil`, or `null` when not locked out.
    DateTime? lockedUntil,
  }) = _JournalPinStatusResponse;

  factory JournalPinStatusResponse.fromJson(Map<String, dynamic> json) =>
      _$JournalPinStatusResponseFromJson(json);
}

extension JournalPinStatusResponseMapping on JournalPinStatusResponse {
  /// Converts the transport status into the domain gate state.
  JournalPinStatus toEntity() => JournalPinStatus(
    set: set,
    unlocked: unlocked,
    lockedUntil: lockedUntil,
    unlockedUntil: unlockedUntil,
  );
}
