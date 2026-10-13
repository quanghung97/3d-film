import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/notification/entities/notification_action.dart';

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
  @JsonValue('pro-upsell')
  proUpsell,
  @JsonValue('vedic-tip')
  vedicTip,
  @JsonValue('career-update')
  careerUpdate,
  @JsonValue('dasha-upcoming')
  dashaUpcoming,
  @JsonValue('upcoming-event')
  upcomingEvent,
  unknown;

  /// Decodes a wire `type` value, falling back to [unknown] for anything the
  /// client does not recognise.
  ///
  /// The generated `fromJson` covers the feed; this is its counterpart for an
  /// FCM `data` payload, which arrives as a loose string map rather than a
  /// typed response.
  static NotificationType fromWireValue(String? value) => values.firstWhere(
    (type) => type.wireValue == value,
    orElse: () => NotificationType.unknown,
  );

  /// The value the backend sends for this type, or `null` for [unknown],
  /// which exists only client-side.
  String? get wireValue => switch (this) {
    NotificationType.inspirational => 'inspirational',
    NotificationType.practiceReminder => 'practice_reminder',
    NotificationType.askAnswered => 'ask-answered',
    NotificationType.askFailed => 'ask-failed',
    NotificationType.ahaMomentReady => 'aha-moment-ready',
    NotificationType.synastryAnswered => 'synastry-answered',
    NotificationType.synastryFailed => 'synastry-failed',
    NotificationType.proUpsell => 'pro-upsell',
    NotificationType.vedicTip => 'vedic-tip',
    NotificationType.careerUpdate => 'career-update',
    NotificationType.dashaUpcoming => 'dasha-upcoming',
    NotificationType.upcomingEvent => 'upcoming-event',
    NotificationType.unknown => null,
  };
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
    NotificationAction? action,
    DateTime? readAt,
    DateTime? sentAt,
  }) = _NotificationEntity;
}
