import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/data/synastry/models/responses/synastry_dasha_timeline_response.dart';
import 'package:lifelight/data/synastry/models/responses/synastry_result_response.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';

part 'synastry_turn_response.freezed.dart';
part 'synastry_turn_response.g.dart';

@freezed
abstract class SynastryTurnResponse with _$SynastryTurnResponse {
  const factory SynastryTurnResponse({
    /// Stable identifier of this generated reading.
    required String id,

    /// Id of the partner profile paired with the caller's chart.
    required String profileId,

    /// Love, friendship or partnership, independent of [astrologyMode].
    required SynastryRelationshipIntent relationshipIntent,

    /// Western/Vedic calculation chosen for this turn.
    required AstrologyMode astrologyMode,

    /// Chosen 1y/3y/7y timeline window.
    required SynastryWindowPreset dashaWindowPreset,

    /// Pending, sealed, opened, locked or failed persisted lifecycle.
    required SynastryTurnStatus status,

    /// Server creation timestamp in ISO-8601.
    required DateTime createdAt,

    /// Current access projection: absent until an answer is available.
    SynastryContentAccess? contentAccess,

    /// Narrative: absent until opened, truncated to teaser for Free.
    String? resultText,

    /// Full score and chart facts: omitted unless Pro has opened the letter.
    SynastryResultResponse? result,

    /// Timeline: omitted unless Pro has opened the letter.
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
    final full = opened && contentAccess == SynastryContentAccess.full;
    final teaser = opened && contentAccess == SynastryContentAccess.teaser;
    return SynastryTurn(
      id: id,
      profileId: profileId,
      relationshipIntent: relationshipIntent,
      astrologyMode: astrologyMode,
      dashaWindowPreset: dashaWindowPreset,
      status: status,
      contentAccess: contentAccess,
      resultText: full || teaser ? resultText : null,
      result: full ? result?.toEntity() : null,
      dashaTimeline: full ? dashaTimeline?.toEntity() : null,
      answeredAt: answeredAt,
      envelopeOpenedAt: envelopeOpenedAt,
      createdAt: createdAt,
    );
  }
}
