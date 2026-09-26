import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_preferences_response.freezed.dart';
part 'notification_preferences_response.g.dart';

/// Response from `GET/PATCH /notifications/preferences`.
@freezed
abstract class NotificationPreferencesResponse
    with _$NotificationPreferencesResponse {
  const factory NotificationPreferencesResponse({
    /// Whether backend FCM delivery is enabled for the account.
    @JsonKey(name: 'push_notifications_enabled')
    required bool pushNotificationsEnabled,
  }) = _NotificationPreferencesResponse;

  factory NotificationPreferencesResponse.fromJson(Map<String, dynamic> json) =>
      _$NotificationPreferencesResponseFromJson(json);
}
