import 'package:freezed_annotation/freezed_annotation.dart';

import 'rectification_confidence_tier.dart';
import 'time_window.dart';

part 'proposed_time.freezed.dart';

/// Deepest ascendant-resolution tier reached for a [ProposedTime], mirroring
/// the backend's `ascendantResolutionPhase`
/// (`backend/src/modules/rectification/interfaces/proposed-time.interface.ts`).
enum RectificationAscendantResolutionPhase {
  /// Sign-only fallback.
  sign,

  /// Pada defaulted (station-level).
  station,

  /// Full pada resolution.
  pada,
}

/// Bidirectional wire mapping for [RectificationAscendantResolutionPhase].
extension RectificationAscendantResolutionPhaseWire
    on RectificationAscendantResolutionPhase {
  String get wireValue => switch (this) {
    RectificationAscendantResolutionPhase.sign => 'sign',
    RectificationAscendantResolutionPhase.station => 'station',
    RectificationAscendantResolutionPhase.pada => 'pada',
  };
}

/// Parses a backend `ascendantResolutionPhase` wire value.
extension RectificationAscendantResolutionPhaseParsing on String {
  RectificationAscendantResolutionPhase
  toRectificationAscendantResolutionPhase() => switch (this) {
    'sign' => RectificationAscendantResolutionPhase.sign,
    'station' => RectificationAscendantResolutionPhase.station,
    'pada' => RectificationAscendantResolutionPhase.pada,
    _ => throw ArgumentError(
      'Unknown RectificationAscendantResolutionPhase wire value: $this',
    ),
  };
}

/// One candidate birth-time proposal, mirroring the backend's `ProposedTime`
/// (`backend/src/modules/rectification/interfaces/proposed-time.interface.ts`).
///
/// `remainingCandidateCount`, `truncated`, and `proposedAt` from the backend
/// interface are omitted here: nothing in the Figma screens or the SRS
/// consumes them yet, so mirroring them now would be speculative — see the
/// API contract note for the full list of omitted fields.
@freezed
abstract class ProposedTime with _$ProposedTime {
  const factory ProposedTime({
    /// App-generated id (not from the engine) so a session's
    /// `selectedTimeId` can point at one entry of `proposedTimes`.
    required String id,

    /// "HH:MM:00" local — the pada-resolved final pick.
    required String finalTime,

    /// Winning ascendant sign name.
    required String ascSign,

    /// Coarse confidence bucket.
    required RectificationConfidenceTier confidenceTier,

    /// Numeric confidence, 0-100. Agreed backend contract addition (D-3):
    /// the backend interface does not have this field yet — see the API
    /// contract note.
    required int confidenceScore,

    /// Short narrative explanation shown on the result card / swap list.
    required String rationale,

    /// Narrowed search window the engine converged on, when reported.
    TimeWindow? narrowedWindow,

    /// Vedic-mode only: winning ASC nakshatra pada, 1-4.
    int? ascendantPada,

    /// Western-mode only: winning ASC lunar-mansion quarter, 1-4.
    int? ascendantQuarter,

    /// Vedic-mode only: resolved nakshatra name for the winning pada.
    String? ascendantNakshatra,

    /// Western-mode only: resolved lunar-mansion English name for the
    /// winning quarter.
    String? ascendantLunarMansion,

    /// Deepest ascendant-resolution tier reached.
    RectificationAscendantResolutionPhase? ascendantResolutionPhase,
  }) = _ProposedTime;
}

/// Display-ready time for a [ProposedTime], shared by the result card
/// (`319:1709`) and the apply confirm sheet (`323:2177`): the narrowed
/// window when the engine reported one, otherwise the single final pick
/// truncated to "HH:MM".
extension ProposedTimeDisplayX on ProposedTime {
  String get formattedTime {
    final window = narrowedWindow;
    if (window != null) return '${window.start} — ${window.end}';
    return finalTime.substring(0, 5);
  }
}
