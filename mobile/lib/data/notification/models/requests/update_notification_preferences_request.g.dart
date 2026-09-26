// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_notification_preferences_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateNotificationPreferencesRequest
_$UpdateNotificationPreferencesRequestFromJson(Map<String, dynamic> json) =>
    _UpdateNotificationPreferencesRequest(
      pushNotificationsEnabled: json['push_notifications_enabled'] as bool,
    );

Map<String, dynamic> _$UpdateNotificationPreferencesRequestToJson(
  _UpdateNotificationPreferencesRequest instance,
) => <String, dynamic>{
  'push_notifications_enabled': instance.pushNotificationsEnabled,
};
