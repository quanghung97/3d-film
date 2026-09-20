// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'proposed_time_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProposedTimeResponse _$ProposedTimeResponseFromJson(
  Map<String, dynamic> json,
) => _ProposedTimeResponse(
  id: json['id'] as String,
  finalTime: json['finalTime'] as String,
  ascSign: json['ascSign'] as String,
  confidenceTier: $enumDecode(
    _$RectificationConfidenceTierEnumMap,
    json['confidenceTier'],
  ),
  rationale: json['rationale'] as String,
  confidenceScore: (json['confidenceScore'] as num?)?.toInt(),
  narrowedWindow: json['narrowedWindow'] == null
      ? null
      : TimeWindowResponse.fromJson(
          json['narrowedWindow'] as Map<String, dynamic>,
        ),
  ascendantPada: (json['ascendantPada'] as num?)?.toInt(),
  ascendantQuarter: (json['ascendantQuarter'] as num?)?.toInt(),
  ascendantNakshatra: json['ascendantNakshatra'] as String?,
  ascendantLunarMansion: json['ascendantLunarMansion'] as String?,
  ascendantResolutionPhase: $enumDecodeNullable(
    _$RectificationAscendantResolutionPhaseEnumMap,
    json['ascendantResolutionPhase'],
  ),
);

Map<String, dynamic> _$ProposedTimeResponseToJson(
  _ProposedTimeResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'finalTime': instance.finalTime,
  'ascSign': instance.ascSign,
  'confidenceTier':
      _$RectificationConfidenceTierEnumMap[instance.confidenceTier]!,
  'rationale': instance.rationale,
  'confidenceScore': instance.confidenceScore,
  'narrowedWindow': instance.narrowedWindow,
  'ascendantPada': instance.ascendantPada,
  'ascendantQuarter': instance.ascendantQuarter,
  'ascendantNakshatra': instance.ascendantNakshatra,
  'ascendantLunarMansion': instance.ascendantLunarMansion,
  'ascendantResolutionPhase':
      _$RectificationAscendantResolutionPhaseEnumMap[instance
          .ascendantResolutionPhase],
};

const _$RectificationConfidenceTierEnumMap = {
  RectificationConfidenceTier.veryHigh: 'Very High',
  RectificationConfidenceTier.high: 'High',
  RectificationConfidenceTier.moderate: 'Moderate',
  RectificationConfidenceTier.low: 'Low',
};

const _$RectificationAscendantResolutionPhaseEnumMap = {
  RectificationAscendantResolutionPhase.sign: 'sign',
  RectificationAscendantResolutionPhase.station: 'station',
  RectificationAscendantResolutionPhase.pada: 'pada',
};
