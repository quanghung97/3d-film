// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'muhurta_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MuhurtaResponse _$MuhurtaResponseFromJson(Map<String, dynamic> json) =>
    _MuhurtaResponse(
      available: json['available'] as bool,
      windows:
          (json['windows'] as List<dynamic>?)
              ?.map(
                (e) =>
                    MuhurtaWindowResponse.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <MuhurtaWindowResponse>[],
    );

Map<String, dynamic> _$MuhurtaResponseToJson(_MuhurtaResponse instance) =>
    <String, dynamic>{
      'available': instance.available,
      'windows': instance.windows,
    };

_MuhurtaWindowResponse _$MuhurtaWindowResponseFromJson(
  Map<String, dynamic> json,
) => _MuhurtaWindowResponse(
  startTime: json['startTime'] as String,
  endTime: json['endTime'] as String,
  quality: $enumDecode(
    _$MuhurtaQualityEnumMap,
    json['quality'],
    unknownValue: MuhurtaQuality.unknown,
  ),
  supportiveReasons:
      (json['supportiveReasons'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  cautionReasons:
      (json['cautionReasons'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  infoTags:
      (json['infoTags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
);

Map<String, dynamic> _$MuhurtaWindowResponseToJson(
  _MuhurtaWindowResponse instance,
) => <String, dynamic>{
  'startTime': instance.startTime,
  'endTime': instance.endTime,
  'quality': _$MuhurtaQualityEnumMap[instance.quality]!,
  'supportiveReasons': instance.supportiveReasons,
  'cautionReasons': instance.cautionReasons,
  'infoTags': instance.infoTags,
};

const _$MuhurtaQualityEnumMap = {
  MuhurtaQuality.highlySuitable: 'HighlySuitable',
  MuhurtaQuality.suitable: 'Suitable',
  MuhurtaQuality.mixed: 'Mixed',
  MuhurtaQuality.caution: 'Caution',
  MuhurtaQuality.notRecommended: 'NotRecommended',
  MuhurtaQuality.unknown: 'unknown',
};
