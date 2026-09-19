import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_entity.freezed.dart';

/// Notification category values published by the backend.
///
/// [unknown] is a client-side fallback for any wire value not listed here,
/// so an unrecognised server type never crashes the client.
enum NotificationType {
  @JsonValue('inspirational')
  inspirational,
  @JsonValue('practice_reminder')
  practiceReminder,
  @JsonValue('ask-answered')
  askAnswered,
  @JsonValue('ask-failed')
  askFailed,
  @JsonValue('aha-moment-ready')
  ahaMomentReady,
  @JsonValue('synastry-answered')
  synastryAnswered,
  @JsonValue('synastry-failed')
  synastryFailed,
  unknown,
}

@freezed
abstract class NotificationEntity with _$NotificationEntity {
  const factory NotificationEntity({
    required String id,
    required NotificationType type,
    required String title,
    required String body,
    required DateTime createdAt,
    Map<String, dynamic>? data,
    DateTime? readAt,
    DateTime? sentAt,
  }) = _NotificationEntity;
}
