// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'muhurta_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MuhurtaRequest _$MuhurtaRequestFromJson(Map<String, dynamic> json) =>
    _MuhurtaRequest(
      date: json['date'] as String,
      purpose: $enumDecode(_$MuhurtaPurposeEnumMap, json['purpose']),
      mode: $enumDecode(_$AstrologyModeEnumMap, json['mode']),
      language: json['language'] as String,
      currentLatitude: (json['currentLatitude'] as num).toDouble(),
      currentLongitude: (json['currentLongitude'] as num).toDouble(),
      currentTimezone: json['currentTimezone'] as String?,
    );

Map<String, dynamic> _$MuhurtaRequestToJson(_MuhurtaRequest instance) =>
    <String, dynamic>{
      'date': instance.date,
      'purpose': _$MuhurtaPurposeEnumMap[instance.purpose]!,
      'mode': _$AstrologyModeEnumMap[instance.mode]!,
      'language': instance.language,
      'currentLatitude': instance.currentLatitude,
      'currentLongitude': instance.currentLongitude,
      'currentTimezone': ?instance.currentTimezone,
    };

const _$MuhurtaPurposeEnumMap = {
  MuhurtaPurpose.contract: 'Contract',
  MuhurtaPurpose.construction: 'Construction',
  MuhurtaPurpose.business: 'Business',
  MuhurtaPurpose.property: 'Property',
  MuhurtaPurpose.weddings: 'Weddings',
  MuhurtaPurpose.grandOpening: 'Grand opening',
  MuhurtaPurpose.longTravel: 'Long travel',
  MuhurtaPurpose.litigation: 'Litigation',
  MuhurtaPurpose.medicalTreatment: 'Medical treatment',
  MuhurtaPurpose.study: 'Study',
  MuhurtaPurpose.finance: 'Finance',
  MuhurtaPurpose.other: 'Other',
};

const _$AstrologyModeEnumMap = {
  AstrologyMode.western: 'western',
  AstrologyMode.vedic: 'vedic',
};
