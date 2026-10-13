import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/data/notification/models/responses/notification_action_response.dart';
import 'package:lifelight/domain/notification/entities/notification_action.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';

part 'notification_response.freezed.dart';
part 'notification_response.g.dart';

@freezed
abstract class NotificationResponse with _$NotificationResponse {
  const factory NotificationResponse({
    /// Stable notification identifier returned under the `id` wire key.
    required String id,

    /// Notification category returned under the `type` wire key; an
    /// unrecognised value decodes to [NotificationType.unknown] instead of
    /// throwing.
    @JsonKey(unknownEnumValue: NotificationType.unknown)
    required NotificationType type,

    /// Notification headline returned under the `title` wire key.
    required String title,

    /// Notification body text returned under the `body` wire key.
    required String body,

    /// Creation timestamp returned under the `created_at` wire key.
    @JsonKey(name: 'created_at') required DateTime createdAt,

    /// Arbitrary payload returned under the `data` wire key; absent for most
    /// notifications.
    Map<String, dynamic>? data,

    /// Read timestamp returned under the `read_at` wire key; null until the
    /// user marks the notification read.
    @JsonKey(name: 'read_at') DateTime? readAt,

    /// Delivery timestamp returned under the `sent_at` wire key; null if not
    /// yet sent.
    @JsonKey(name: 'sent_at') DateTime? sentAt,
  }) = _NotificationResponse;

  factory NotificationResponse.fromJson(Map<String, dynamic> json) =>
      _$NotificationResponseFromJson(json);
}

extension NotificationResponseMapping on NotificationResponse {
  NotificationEntity toEntity() => NotificationEntity(
    id: id,
    type: type,
    title: title,
    body: body,
    data: data,
    action: _actionFromData(data),
    readAt: readAt,
    sentAt: sentAt,
    createdAt: createdAt,
  );
}

NotificationAction? _actionFromData(Map<String, dynamic>? data) {
  if (data == null || !data.containsKey('action')) return null;
  try {
    final action = data['action'];
    if (action is Map<String, dynamic>) {
      return NotificationActionResponse.fromJson(action).toEntity();
    }
  } on Object {
    // Preserve a known destination whose snapshot failed to decode, so its
    // resolver can show the retry surface without falling back to Home.
    final action = data['action'];
    if (action is Map<String, dynamic>) {
      try {
        return NotificationActionResponse.fromJson({
          ...action,
          'transitSnapshot': null,
        }).toEntity();
      } on Object {
        // Malformed/new actions must not break the feed or open legacy targets.
      }
    }
  }
  return const NotificationAction(
    version: 1,
    type: NotificationActionType.unknown,
  );
}
