import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:lifelight/presentation/notification/notification_route_mapper.dart';

void main() {
  test('routes an answered ask to its conversation when an id is sent', () {
    final location = NotificationRouteMapper.locationFor(
      _notification(
        NotificationType.askAnswered,
        data: const {NotificationRouteMapper.turnIdKey: 'turn-7'},
      ),
    );

    expect(location, '/conversations/turn-7');
  });

  test('routes a failed ask to the ask list', () {
    expect(
      NotificationRouteMapper.locationFor(
        _notification(NotificationType.askFailed),
      ),
      Routes.conversationList,
    );
  });

  test('routes an aha moment to its screen', () {
    expect(
      NotificationRouteMapper.locationFor(
        _notification(NotificationType.ahaMomentReady),
      ),
      Routes.ahaMoment,
    );
  });

  test('has no destination for an answered ask missing its turn id', () {
    // The backend strips `args` before serialising, so the id is absent today.
    expect(
      NotificationRouteMapper.locationFor(
        _notification(NotificationType.askAnswered),
      ),
      isNull,
    );
  });

  test('has no destination for types whose screen does not exist yet', () {
    for (final type in [
      NotificationType.practiceReminder,
      NotificationType.synastryAnswered,
      NotificationType.synastryFailed,
      NotificationType.inspirational,
      NotificationType.unknown,
    ]) {
      expect(
        NotificationRouteMapper.locationFor(_notification(type)),
        isNull,
        reason: '$type should not navigate',
      );
    }
  });
}

NotificationEntity _notification(
  NotificationType type, {
  Map<String, dynamic>? data,
}) => NotificationEntity(
  id: 'notification-1',
  type: type,
  title: 'Title',
  body: 'Body',
  data: data,
  createdAt: DateTime.utc(2026, 9, 19),
);
