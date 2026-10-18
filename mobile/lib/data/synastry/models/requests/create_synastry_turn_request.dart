import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';

part 'create_synastry_turn_request.freezed.dart';
part 'create_synastry_turn_request.g.dart';

/// One asynchronous compatibility reading against a saved partner profile.
@freezed
abstract class CreateSynastryTurnRequest with _$CreateSynastryTurnRequest {
  const factory CreateSynastryTurnRequest({
    /// Identifier of a partner profile owned by the current user.
    required String profileId,

    /// Love, friendship or partnership; never conflated with astrology mode.
    required SynastryRelationshipIntent relationshipIntent,

    /// Saved user voice sent under `readingVoice` for narrative generation.
    required ReadingVoiceEnum readingVoice,

    /// Explicit engine system; the server defaults to western if omitted.
    required AstrologyMode astrologyMode,

    /// Turn-level `1y`, `3y` or `7y`; the engine interprets actual dates.
    required SynastryWindowPreset dashaWindowPreset,

    /// Current app content locale (`en` or `vi`), overriding a stale JWT locale.
    /// Omitted only by legacy callers that use the backend's saved preference.
    @JsonKey(includeIfNull: false) String? language,
  }) = _CreateSynastryTurnRequest;

  factory CreateSynastryTurnRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateSynastryTurnRequestFromJson(json);
}
