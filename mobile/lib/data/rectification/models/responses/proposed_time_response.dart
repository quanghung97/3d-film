import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/data/rectification/models/responses/time_window_response.dart';
import 'package:lifelight/domain/rectification/entities/proposed_time.dart';
import 'package:lifelight/domain/rectification/entities/rectification_confidence_tier.dart';

part 'proposed_time_response.freezed.dart';
part 'proposed_time_response.g.dart';

/// Wire shape of the backend's `ProposedTime`
/// (`backend/src/modules/rectification/interfaces/proposed-time.interface.ts`),
/// serving both the enveloped `GET /rectification/sessions` list and the SSE
/// `result` frame. For the SSE path, the caller must first merge the
/// frame's sibling `proposedTimeId` into the frame's `event` map as `id`
/// before calling [ProposedTimeResponse.fromJson] — `proposedTimeId` is not
/// itself a key on this shape.
///
/// `remainingCandidateCount`, `truncated`, and `proposedAt` are intentionally
/// not modelled — the domain entity omits them (see [ProposedTime]'s doc),
/// and unknown wire keys are ignored on responses.
@freezed
abstract class ProposedTimeResponse with _$ProposedTimeResponse {
  const factory ProposedTimeResponse({
    /// App-generated id under `id` (the SSE frame's sibling
    /// `proposedTimeId`, merged in by the caller before decoding).
    required String id,

    /// "HH:MM:00" local final pick under `finalTime`.
    required String finalTime,

    /// Winning ascendant sign name under `ascSign`.
    required String ascSign,

    /// Coarse confidence bucket under `confidenceTier`, e.g. `"Very High"`;
    /// unknown values fail fast because they drive the displayed score fallback.
    required RectificationConfidenceTier confidenceTier,

    /// Short narrative explanation under `rationale`.
    required String rationale,

    /// Numeric confidence, 0-100, under `confidenceScore`. Nullable so
    /// mobile works identically before and after the backend's A1 change
    /// ships a real value — see [ProposedTimeResponseMapping.toEntity]'s
    /// tier-derived fallback.
    int? confidenceScore,

    /// Narrowed search window under `narrowedWindow`, when reported.
    TimeWindowResponse? narrowedWindow,

    /// Vedic-mode only winning ASC nakshatra pada under `ascendantPada`.
    int? ascendantPada,

    /// Western-mode only winning ASC lunar-mansion quarter under
    /// `ascendantQuarter`.
    int? ascendantQuarter,

    /// Vedic-mode only resolved nakshatra name under `ascendantNakshatra`.
    String? ascendantNakshatra,

    /// Western-mode only resolved lunar-mansion name under
    /// `ascendantLunarMansion`.
    String? ascendantLunarMansion,

    /// Deepest ascendant-resolution tier reached under
    /// `ascendantResolutionPhase`; null/absence is safe for older responses,
    /// while an unknown non-null phase fails fast.
    RectificationAscendantResolutionPhase? ascendantResolutionPhase,
  }) = _ProposedTimeResponse;

  factory ProposedTimeResponse.fromJson(Map<String, dynamic> json) =>
      _$ProposedTimeResponseFromJson(json);
}

extension ProposedTimeResponseMapping on ProposedTimeResponse {
  ProposedTime toEntity() => ProposedTime(
    id: id,
    finalTime: finalTime,
    ascSign: ascSign,
    confidenceTier: confidenceTier,
    confidenceScore: confidenceScore ?? confidenceTier.defaultScore,
    rationale: rationale,
    narrowedWindow: narrowedWindow?.toEntity(),
    ascendantPada: ascendantPada,
    ascendantQuarter: ascendantQuarter,
    ascendantNakshatra: ascendantNakshatra,
    ascendantLunarMansion: ascendantLunarMansion,
    ascendantResolutionPhase: ascendantResolutionPhase,
  );
}
