// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rectify_turn_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RectifyTurnRequest _$RectifyTurnRequestFromJson(Map<String, dynamic> json) =>
    RectifyTurnRequest(
      sessionId: json['sessionId'] as String?,
      message: json['message'] as String?,
      knownTime: json['knownTime'] as String?,
      estimatedWindow: (json['estimatedWindow'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ),
      birthLatitude: (json['birth_latitude'] as num?)?.toDouble(),
      birthLongitude: (json['birth_longitude'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$RectifyTurnRequestToJson(RectifyTurnRequest instance) =>
    <String, dynamic>{
      'sessionId': ?instance.sessionId,
      'message': ?instance.message,
      'knownTime': ?instance.knownTime,
      'estimatedWindow': ?instance.estimatedWindow,
      'birth_latitude': ?instance.birthLatitude,
      'birth_longitude': ?instance.birthLongitude,
    };
