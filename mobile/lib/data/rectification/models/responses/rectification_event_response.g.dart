// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rectification_event_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RectificationEventResponse _$RectificationEventResponseFromJson(
  Map<String, dynamic> json,
) => _RectificationEventResponse(
  id: json['id'] as String,
  content: json['eventText'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  author:
      $enumDecodeNullable(
        _$RectificationMessageAuthorEnumMap,
        json['author'],
      ) ??
      RectificationMessageAuthor.user,
);

Map<String, dynamic> _$RectificationEventResponseToJson(
  _RectificationEventResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'eventText': instance.content,
  'createdAt': instance.createdAt.toIso8601String(),
  'author': _$RectificationMessageAuthorEnumMap[instance.author]!,
};

const _$RectificationMessageAuthorEnumMap = {
  RectificationMessageAuthor.assistant: 'assistant',
  RectificationMessageAuthor.user: 'user',
};
