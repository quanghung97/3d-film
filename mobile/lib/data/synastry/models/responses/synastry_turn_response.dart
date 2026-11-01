import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:astara/data/synastry/models/responses/synastry_dasha_timeline_response.dart';
import 'package:astara/data/synastry/models/responses/synastry_result_response.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';

part 'synastry_turn_response.freezed.dart';
part 'synastry_turn_response.g.dart';

@freezed
abstract class SynastryTurnResponse with _$SynastryTurnResponse {
  const factory SynastryTurnResponse({
    /// Stable identifier of this generated reading.
    required String id,

    /// Id of the partner profile paired with the caller's chart.
    required String profileId,

    /// Love, friendship or partnership; unknown values fail fast.
    required SynastryRelationshipIntent relationshipIntent,

    /// Western/Vedic calculation chosen for this turn; unknown values fail.
    required AstrologyMode astrologyMode,

    /// Chosen 1y/3y/7y timeline window; unknown values fail fast.
    required SynastryWindowPreset dashaWindowPreset,

    /// Pending, sealed, opened, locked or failed persisted lifecycle; unknown
    /// state-machine values fail fast.
    required SynastryTurnStatus status,

    /// Server creation timestamp in ISO-8601.
    required DateTime createdAt,

    /// Current access projection: absent until answered. Unknown non-null
    /// access values fail closed rather than revealing protected content.
    SynastryContentAccess? contentAccess,

    /// Completed generation milestone (0, 45, 90 or 100); absent on older servers.
    @Default(0) int progressPercent,

    /// Narrative: absent until opened.
    String? resultText,

    /// Full score and chart facts: omitted until the letter is opened.
    SynastryResultResponse? result,

    /// Timeline: omitted until the letter is opened.
    SynastryDashaTimelineResponse? dashaTimeline,

    /// Time the narrative completed, if available.
    DateTime? answeredAt,

    /// First envelope-open timestamp, if opened.
    DateTime? envelopeOpenedAt,
  }) = _SynastryTurnResponse;

  factory SynastryTurnResponse.fromJson(Map<String, dynamic> json) =>
      _$SynastryTurnResponseFromJson(json);
}

extension SynastryTurnResponseMapping on SynastryTurnResponse {
  SynastryTurn toEntity() {
    final opened = status == SynastryTurnStatus.answeredOpened;
    final readable = opened && contentAccess == SynastryContentAccess.full;
    return SynastryTurn(
      id: id,
      profileId: profileId,
      relationshipIntent: relationshipIntent,
      astrologyMode: astrologyMode,
      dashaWindowPreset: dashaWindowPreset,
      status: status,
      contentAccess: contentAccess,
      progressPercent: progressPercent,
      resultText: readable ? resultText : null,
      result:
          opened && (readable || contentAccess == SynastryContentAccess.preview)
          ? result?.toEntity()
          : null,
      dashaTimeline: readable ? dashaTimeline?.toEntity() : null,
      answeredAt: answeredAt,
      envelopeOpenedAt: envelopeOpenedAt,
      createdAt: createdAt,
    );
  }
}
