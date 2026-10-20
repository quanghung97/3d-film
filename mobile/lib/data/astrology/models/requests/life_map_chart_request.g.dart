// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'life_map_chart_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LifeMapChartRequest _$LifeMapChartRequestFromJson(Map<String, dynamic> json) =>
    _LifeMapChartRequest(
      language: json['language'] as String,
      mode: $enumDecode(_$AstrologyModeEnumMap, json['mode']),
    );

Map<String, dynamic> _$LifeMapChartRequestToJson(
  _LifeMapChartRequest instance,
) => <String, dynamic>{
  'language': instance.language,
  'mode': _$AstrologyModeEnumMap[instance.mode]!,
};

const _$AstrologyModeEnumMap = {
  AstrologyMode.western: 'western',
  AstrologyMode.vedic: 'vedic',
};
