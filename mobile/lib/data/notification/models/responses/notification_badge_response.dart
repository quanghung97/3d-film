import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_badge_response.freezed.dart';
part 'notification_badge_response.g.dart';

@freezed
abstract class NotificationBadgeResponse with _$NotificationBadgeResponse {
  const factory NotificationBadgeResponse({
    /// Number of unread in-app notifications from the `unread_count` wire key.
    @JsonKey(name: 'unread_count') required int unreadCount,
  }) = _NotificationBadgeResponse;

  factory NotificationBadgeResponse.fromJson(Map<String, dynamic> json) =>
      _$NotificationBadgeResponseFromJson(json);
}
