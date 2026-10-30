import 'package:json_annotation/json_annotation.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';

/// Destinations understood by this client. Unknown actions safely do nothing.
enum NotificationActionType {
  @JsonValue('letters')
  letters,
  @JsonValue('synastry_letters')
  synastryLetters,
  @JsonValue('paywall')
  paywall,
  @JsonValue('home')
  home,
  @JsonValue('ask_prefill')
  askPrefill,
  @JsonValue('transit_detail')
  transitDetail,
  @JsonValue('calendar')
  calendar,
  unknown,
}

/// Prepared destination data stored with a notification, independent of Home.
final class NotificationAction {
  const NotificationAction({
    required this.version,
    required this.type,
    this.conversationId,
    this.turnId,
    this.question,
    this.transitSnapshot,
    this.mode,
  });

  final int version;
  final NotificationActionType type;
  final String? conversationId;
  final String? turnId;
  final String? question;
  final TransitEvent? transitSnapshot;
  final AstrologyMode? mode;
}
