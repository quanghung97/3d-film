// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'life_map_basic_info_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LifeMapSignInfoResponse _$LifeMapSignInfoResponseFromJson(
  Map<String, dynamic> json,
) => _LifeMapSignInfoResponse(
  mode: $enumDecode(_$AstrologyModeEnumMap, json['mode']),
  language: json['language'] as String,
  items: (json['items'] as List<dynamic>)
      .map((e) => LifeMapSignInfoItem.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$LifeMapSignInfoResponseToJson(
  _LifeMapSignInfoResponse instance,
) => <String, dynamic>{
  'mode': _$AstrologyModeEnumMap[instance.mode]!,
  'language': instance.language,
  'items': instance.items,
};

const _$AstrologyModeEnumMap = {
  AstrologyMode.western: 'western',
  AstrologyMode.vedic: 'vedic',
};

_LifeMapSignInfoItem _$LifeMapSignInfoItemFromJson(Map<String, dynamic> json) =>
    _LifeMapSignInfoItem(
      id: const BasicInfoSignIdConverter().fromJson(json['id']),
      name: json['name'] as String,
      meaning: json['meaning'] as String,
    );

Map<String, dynamic> _$LifeMapSignInfoItemToJson(
  _LifeMapSignInfoItem instance,
) => <String, dynamic>{
  'id': const BasicInfoSignIdConverter().toJson(instance.id),
  'name': instance.name,
  'meaning': instance.meaning,
};

_LifeMapHouseInfoResponse _$LifeMapHouseInfoResponseFromJson(
  Map<String, dynamic> json,
) => _LifeMapHouseInfoResponse(
  mode: $enumDecode(_$AstrologyModeEnumMap, json['mode']),
  language: json['language'] as String,
  items: (json['items'] as List<dynamic>)
      .map((e) => LifeMapHouseInfoItem.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$LifeMapHouseInfoResponseToJson(
  _LifeMapHouseInfoResponse instance,
) => <String, dynamic>{
  'mode': _$AstrologyModeEnumMap[instance.mode]!,
  'language': instance.language,
  'items': instance.items,
};

_LifeMapHouseInfoItem _$LifeMapHouseInfoItemFromJson(
  Map<String, dynamic> json,
) => _LifeMapHouseInfoItem(
  id: $enumDecode(
    _$AstrologyHouseEnumMap,
    json['id'],
    unknownValue: AstrologyHouse.unknown,
  ),
  name: json['name'] as String,
  meaning: json['meaning'] as String,
);

Map<String, dynamic> _$LifeMapHouseInfoItemToJson(
  _LifeMapHouseInfoItem instance,
) => <String, dynamic>{
  'id': _$AstrologyHouseEnumMap[instance.id],
  'name': instance.name,
  'meaning': instance.meaning,
};

const _$AstrologyHouseEnumMap = {
  AstrologyHouse.first: 1,
  AstrologyHouse.second: 2,
  AstrologyHouse.third: 3,
  AstrologyHouse.fourth: 4,
  AstrologyHouse.fifth: 5,
  AstrologyHouse.sixth: 6,
  AstrologyHouse.seventh: 7,
  AstrologyHouse.eighth: 8,
  AstrologyHouse.ninth: 9,
  AstrologyHouse.tenth: 10,
  AstrologyHouse.eleventh: 11,
  AstrologyHouse.twelfth: 12,
  AstrologyHouse.unknown: null,
};

_LifeMapPlanetInfoResponse _$LifeMapPlanetInfoResponseFromJson(
  Map<String, dynamic> json,
) => _LifeMapPlanetInfoResponse(
  mode: $enumDecode(_$AstrologyModeEnumMap, json['mode']),
  language: json['language'] as String,
  items: (json['items'] as List<dynamic>)
      .map((e) => LifeMapPlanetInfoItem.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$LifeMapPlanetInfoResponseToJson(
  _LifeMapPlanetInfoResponse instance,
) => <String, dynamic>{
  'mode': _$AstrologyModeEnumMap[instance.mode]!,
  'language': instance.language,
  'items': instance.items,
};

_LifeMapPlanetInfoItem _$LifeMapPlanetInfoItemFromJson(
  Map<String, dynamic> json,
) => _LifeMapPlanetInfoItem(
  id: const BasicInfoPlanetIdConverter().fromJson(json['id']),
  name: json['name'] as String,
  meaning: json['meaning'] as String,
);

Map<String, dynamic> _$LifeMapPlanetInfoItemToJson(
  _LifeMapPlanetInfoItem instance,
) => <String, dynamic>{
  'id': const BasicInfoPlanetIdConverter().toJson(instance.id),
  'name': instance.name,
  'meaning': instance.meaning,
};
