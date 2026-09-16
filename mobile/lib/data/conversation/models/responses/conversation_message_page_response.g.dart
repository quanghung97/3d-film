// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_message_page_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ConversationMessagePageResponse _$ConversationMessagePageResponseFromJson(
  Map<String, dynamic> json,
) => _ConversationMessagePageResponse(
  data: (json['data'] as List<dynamic>)
      .map(
        (e) => ConversationMessageResponse.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
  meta: ApiPaginationMeta.fromJson(json['meta'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ConversationMessagePageResponseToJson(
  _ConversationMessagePageResponse instance,
) => <String, dynamic>{'data': instance.data, 'meta': instance.meta};
