import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_notification_preferences_request.freezed.dart';
part 'update_notification_preferences_request.g.dart';

/// Request body for `PATCH /notifications/preferences`.
@freezed
abstract class UpdateNotificationPreferencesRequest
    with _$UpdateNotificationPreferencesRequest {
  const factory UpdateNotificationPreferencesRequest({
    /// App-level push opt-in sent under `push_notifications_enabled`.
    @JsonKey(name: 'push_notifications_enabled')
    required bool pushNotificationsEnabled,
  }) = _UpdateNotificationPreferencesRequest;

  factory UpdateNotificationPreferencesRequest.fromJson(
    Map<String, dynamic> json,
  ) => _$UpdateNotificationPreferencesRequestFromJson(json);
}
