// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_settings_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ConversationSettingsResponse _$ConversationSettingsResponseFromJson(
  Map<String, dynamic> json,
) => _ConversationSettingsResponse(
  mode: json['mode'] as String,
  personaId: json['personaId'] as String,
  language: json['language'] as String,
  currentLatitude: (json['currentLatitude'] as num?)?.toDouble(),
  currentLongitude: (json['currentLongitude'] as num?)?.toDouble(),
);

Map<String, dynamic> _$ConversationSettingsResponseToJson(
  _ConversationSettingsResponse instance,
) => <String, dynamic>{
  'mode': instance.mode,
  'personaId': instance.personaId,
  'language': instance.language,
  'currentLatitude': instance.currentLatitude,
  'currentLongitude': instance.currentLongitude,
};
