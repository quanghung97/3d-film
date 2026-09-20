// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_conversation_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateConversationRequest _$CreateConversationRequestFromJson(
  Map<String, dynamic> json,
) => _CreateConversationRequest(
  clientMessageId: json['clientMessageId'] as String,
  message: json['message'] as String,
  language: json['language'] as String,
  currentLatitude: (json['currentLatitude'] as num?)?.toDouble(),
  currentLongitude: (json['currentLongitude'] as num?)?.toDouble(),
);

Map<String, dynamic> _$CreateConversationRequestToJson(
  _CreateConversationRequest instance,
) => <String, dynamic>{
  'clientMessageId': instance.clientMessageId,
  'message': instance.message,
  'language': instance.language,
  'currentLatitude': ?instance.currentLatitude,
  'currentLongitude': ?instance.currentLongitude,
};
