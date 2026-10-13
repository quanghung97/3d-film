// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transit_narrative_window_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TransitNarrativeWindowResponse _$TransitNarrativeWindowResponseFromJson(
  Map<String, dynamic> json,
) => _TransitNarrativeWindowResponse(
  startAtUtc: json['startAtUtc'] as String?,
  startAtLocal: json['startAtLocal'] as String?,
  endAtUtc: json['endAtUtc'] as String?,
  endAtLocal: json['endAtLocal'] as String?,
  precision: json['precision'] as String?,
  role: json['role'] as String?,
);

Map<String, dynamic> _$TransitNarrativeWindowResponseToJson(
  _TransitNarrativeWindowResponse instance,
) => <String, dynamic>{
  'startAtUtc': instance.startAtUtc,
  'startAtLocal': instance.startAtLocal,
  'endAtUtc': instance.endAtUtc,
  'endAtLocal': instance.endAtLocal,
  'precision': instance.precision,
  'role': instance.role,
};
