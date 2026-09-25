import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:lifelight/presentation/notification/notification_route_mapper.dart';

/// Recognizes a foreground push that resolves a pending synastry turn.
///
/// The push never carries reading content (PRIN-006) — only enough to name
/// the turn — so this exists purely to let [SynastryWorkflowBloc] re-check
/// `GET /synastry/:id` the moment the push arrives, instead of waiting for
/// the next poll tick. The poll stays the source of truth and the fallback
/// for a backgrounded app, disabled notifications, or a delayed push.
abstract final class SynastryTurnPush {
  /// Whether [data] — an FCM push's raw `data` payload — is a
  /// `synastry-answered`/`synastry-failed` push naming [turnId].
  static bool resolves(Map<String, dynamic> data, {required String turnId}) {
    final type = NotificationType.fromWireValue(
      data[NotificationRouteMapper.typeKey] as String?,
    );
    final isTurnResolution =
        type == NotificationType.synastryAnswered ||
        type == NotificationType.synastryFailed;
    if (!isTurnResolution) return false;
    return data[NotificationRouteMapper.turnIdKey] == turnId;
  }
}
