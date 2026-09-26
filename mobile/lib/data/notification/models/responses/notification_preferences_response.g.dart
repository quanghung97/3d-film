// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_preferences_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NotificationPreferencesResponse _$NotificationPreferencesResponseFromJson(
  Map<String, dynamic> json,
) => _NotificationPreferencesResponse(
  pushNotificationsEnabled: json['push_notifications_enabled'] as bool,
);

Map<String, dynamic> _$NotificationPreferencesResponseToJson(
  _NotificationPreferencesResponse instance,
) => <String, dynamic>{
  'push_notifications_enabled': instance.pushNotificationsEnabled,
};
