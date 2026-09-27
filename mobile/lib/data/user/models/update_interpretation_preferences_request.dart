import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_interpretation_preferences_request.g.dart';

@JsonSerializable(includeIfNull: false)
class UpdateInterpretationPreferencesRequest {
  /// Optional reading tone sent under `reading_voice`; omitted when unchanged.
  @JsonKey(name: 'reading_voice')
  final ReadingVoiceEnum? readingVoice;

  /// Optional response detail level under `reading_depth`; omitted when unchanged.
  @JsonKey(name: 'reading_depth')
  final ReadingDepthEnum? readingDepth;

  /// Optional astrology system sent under `mode` (`western` or `vedic`).
  @JsonKey(name: 'mode')
  final AstrologyMode? mode;

  UpdateInterpretationPreferencesRequest({
    this.readingVoice,
    this.readingDepth,
    this.mode,
  });

  factory UpdateInterpretationPreferencesRequest.fromJson(
    Map<String, dynamic> json,
  ) => _$UpdateInterpretationPreferencesRequestFromJson(json);

  Map<String, dynamic> toJson() =>
      _$UpdateInterpretationPreferencesRequestToJson(this);
}
