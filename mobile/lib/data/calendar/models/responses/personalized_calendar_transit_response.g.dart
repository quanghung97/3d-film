// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'personalized_calendar_transit_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PersonalizedCalendarTransitResponse
_$PersonalizedCalendarTransitResponseFromJson(Map<String, dynamic> json) =>
    _PersonalizedCalendarTransitResponse(
      planet: json['planet'] as String?,
      sign: json['sign'] as String?,
      degree: json['degree'] as String?,
      nakshatra: json['nakshatra'] as String?,
      nakshatraLord: json['nakshatraLord'] as String?,
      lunarMansion: json['lunarMansion'] as String?,
      mansionLord: json['mansionLord'] as String?,
      houseFromLagna: (json['houseFromLagna'] as num?)?.toInt(),
      houseType: json['houseType'] as String?,
      retrograde: json['retrograde'] as bool?,
    );

Map<String, dynamic> _$PersonalizedCalendarTransitResponseToJson(
  _PersonalizedCalendarTransitResponse instance,
) => <String, dynamic>{
  'planet': instance.planet,
  'sign': instance.sign,
  'degree': instance.degree,
  'nakshatra': instance.nakshatra,
  'nakshatraLord': instance.nakshatraLord,
  'lunarMansion': instance.lunarMansion,
  'mansionLord': instance.mansionLord,
  'houseFromLagna': instance.houseFromLagna,
  'houseType': instance.houseType,
  'retrograde': instance.retrograde,
};
