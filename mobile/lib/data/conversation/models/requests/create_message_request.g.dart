// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_message_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateMessageRequest _$CreateMessageRequestFromJson(
  Map<String, dynamic> json,
) => _CreateMessageRequest(
  clientMessageId: json['clientMessageId'] as String,
  message: json['message'] as String,
);

Map<String, dynamic> _$CreateMessageRequestToJson(
  _CreateMessageRequest instance,
) => <String, dynamic>{
  'clientMessageId': instance.clientMessageId,
  'message': instance.message,
};
