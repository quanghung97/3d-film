// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transit_news_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TransitNewsResponse _$TransitNewsResponseFromJson(Map<String, dynamic> json) =>
    _TransitNewsResponse(
      asOf: json['asOf'] as String,
      empty: json['empty'] as bool,
      events:
          (json['events'] as List<dynamic>?)
              ?.map(
                (e) => TransitEventResponse.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <TransitEventResponse>[],
    );

Map<String, dynamic> _$TransitNewsResponseToJson(
  _TransitNewsResponse instance,
) => <String, dynamic>{
  'asOf': instance.asOf,
  'empty': instance.empty,
  'events': instance.events,
};

_TransitEventResponse _$TransitEventResponseFromJson(
  Map<String, dynamic> json,
) => _TransitEventResponse(
  id: json['id'] as String,
  planet: json['planet'] as String,
  eventType: json['eventType'] as String,
  sign: json['sign'] as String,
  nakshatra: json['nakshatra'] as String,
  from: json['from'] as String,
  to: json['to'] as String,
);

Map<String, dynamic> _$TransitEventResponseToJson(
  _TransitEventResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'planet': instance.planet,
  'eventType': instance.eventType,
  'sign': instance.sign,
  'nakshatra': instance.nakshatra,
  'from': instance.from,
  'to': instance.to,
};
