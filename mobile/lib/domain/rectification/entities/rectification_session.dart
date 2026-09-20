import 'package:freezed_annotation/freezed_annotation.dart';

import 'proposed_time.dart';
import 'rectification_message.dart';
import 'rectification_status.dart';
import 'time_window.dart';

part 'rectification_session.freezed.dart';

/// A rectification session, mirroring the backend's
/// `RectificationSessionDto`
/// (`backend/src/modules/rectification/dto/rectification-session.dto.ts`).
///
/// `reRectQuotaUsed` from the backend DTO is omitted: no Figma screen or SRS
/// requirement in this phase reads it — see the API contract note.
@freezed
abstract class RectificationSession with _$RectificationSession {
  const factory RectificationSession({
    /// Stable backend session identifier.
    required String id,

    /// Current state-machine status.
    required RectificationStatus status,

    /// Whether this is the user's first-ever rectification session.
    required bool isFirst,

    /// The outer range the search may not exceed, resolved from the
    /// screening answer (padded known time, or the chosen [BirthPeriod]
    /// window).
    required TimeWindow timeRangeLimit,

    /// Number of follow-up turns forwarded to the engine so far, bounded by
    /// `MAX_QUESTIONS`.
    required int questionCount,

    /// Candidates proposed once the engine reaches a terminal result.
    required List<ProposedTime> proposedTimes,

    /// Full Q&A history for this session.
    required List<RectificationMessage> messages,

    /// The engine's current narrowed search window, once Q&A has started.
    TimeWindow? searchWindow,

    /// Id of the [ProposedTime] currently applied, once [status] is
    /// `applied`.
    String? selectedTimeId,

    /// When the first proposal was applied, starting the free-swap window.
    DateTime? firstAppliedAt,

    /// End of the free-swap window.
    ///
    /// Modelled as a full [DateTime] (not a date), so the UI can render an
    /// hour-granular countdown ("1 ngày 14 giờ") per the Figma design. The
    /// backend DTO currently returns a `YYYY-MM-DD` string — see the `G-05`
    /// note in the API contract doc for the gap this flags for the backend
    /// phase.
    DateTime? freeSwapUntil,
  }) = _RectificationSession;
}

/// `G-05`: hour-granular free-swap countdown, so the swap list (Figma
/// `321:1837`, "1 ngày 14 giờ") can render from [RectificationSession
/// .freeSwapUntil] even though the backend DTO is currently date-granular
/// (see the API contract note).
extension RectificationFreeSwapCountdownX on RectificationSession {
  /// Days/hours remaining in the free-swap window relative to [now] (an
  /// explicit parameter, not `DateTime.now()`, so this stays deterministic
  /// and unit-testable). `null` when no window has started yet
  /// ([freeSwapUntil] unset); clamped to zero once the window has passed,
  /// never negative.
  ({int days, int hours})? freeSwapRemaining(DateTime now) {
    final until = freeSwapUntil;
    if (until == null) return null;
    final remaining = until.difference(now);
    if (remaining.isNegative) return (days: 0, hours: 0);
    return (days: remaining.inHours ~/ 24, hours: remaining.inHours % 24);
  }

  /// Day-only free-swap countdown ("còn N ngày"), matching SRS `S-02-01`'s
  /// own prose — the shipped display form (Option B), superseding the
  /// hour-granular [freeSwapRemaining] for the swap-list widget. Rounds
  /// **up**: on the final day, `remaining` is under 24h, and truncating
  /// would misleadingly show "0 ngày" while the swap is still free. `null`
  /// when no window has started yet; clamped to zero once the window has
  /// passed, never negative.
  int? freeSwapDaysRemaining(DateTime now) {
    final until = freeSwapUntil;
    if (until == null) return null;
    final remaining = until.difference(now);
    if (remaining.isNegative) return 0;
    return (remaining.inHours / 24).ceil();
  }
}
