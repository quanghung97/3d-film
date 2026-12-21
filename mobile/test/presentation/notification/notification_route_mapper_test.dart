import 'package:flutter_test/flutter_test.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/domain/notification/entities/notification_entity.dart';
import 'package:astara/domain/notification/entities/notification_action.dart';
import 'package:astara/presentation/notification/notification_route_mapper.dart';
import 'package:astara/data/notification/models/responses/notification_response.dart';

void main() {
  test('retired screens only open the app', () {
    final notification = NotificationResponse.fromJson({
      'id': 'calendar-1',
      'type': 'daily-calendar',
      'title': 'Your day at a glance',
      'body': 'Check your calendar.',
      'created_at': '2026-10-30T02:00:00Z',
      'data': {
        'action': {'version': 1, 'type': 'calendar', 'mode': 'western'},
      },
    }).toEntity();
    expect(NotificationRouteMapper.locationFor(notification), isNull);
    for (final type in [
      'daily-calendar',
      'aha-moment-ready',
      'synastry-answered',
      'synastry-failed',
    ]) {
      expect(
        NotificationRouteMapper.locationForPushData({
          'type': type,
          NotificationRouteMapper.turnIdKey: 'turn-7',
        }),
        isNull,
        reason: type,
      );
    }
  });

  test(
    'routes an answered ask to Letters without opening its conversation',
    () {
      final location = NotificationRouteMapper.locationFor(
        _notification(
          NotificationType.askAnswered,
          data: const {NotificationRouteMapper.turnIdKey: 'turn-7'},
        ),
      );

      expect(location, Routes.conversationList);
    },
  );

  test('routes a failed ask to the ask list', () {
    expect(
      NotificationRouteMapper.locationFor(
        _notification(NotificationType.askFailed),
      ),
      Routes.conversationList,
    );
  });

  test('routes a legacy answered ask to Letters without a turn id', () {
    // The backend strips `args` before serialising, so the id is absent today.
    expect(
      NotificationRouteMapper.locationFor(
        _notification(NotificationType.askAnswered),
      ),
      Routes.conversationList,
    );
  });

  test('has no destination for types whose screen does not exist yet', () {
    for (final type in [NotificationType.unknown]) {
      expect(
        NotificationRouteMapper.locationFor(_notification(type)),
        isNull,
        reason: '$type should not navigate',
      );
    }
  });

  group('locationForPushData', () {
    test('routes a tapped ask push to Letters', () {
      expect(
        NotificationRouteMapper.locationForPushData(const {
          NotificationRouteMapper.typeKey: 'ask-answered',
          NotificationRouteMapper.turnIdKey: 'turn-7',
        }),
        Routes.conversationList,
      );
    });

    test('routes a tapped Pro upsell push to the paywall', () {
      expect(
        NotificationRouteMapper.locationForPushData(const {
          NotificationRouteMapper.typeKey: 'pro-upsell',
        }),
        Routes.paywall,
      );
    });

    test('navigates nowhere for a type this build does not know', () {
      // An older client must not crash on a newer server's notification.
      expect(
        NotificationRouteMapper.locationForPushData(const {
          NotificationRouteMapper.typeKey: 'some-future-type',
        }),
        isNull,
      );
    });

    test('navigates nowhere when the payload carries no type at all', () {
      expect(NotificationRouteMapper.locationForPushData(const {}), isNull);
    });
  });

  test('Home actions and legacy weekly tips have no navigation', () {
    expect(
      NotificationRouteMapper.locationFor(
        _notification(NotificationType.askAnswered).copyWith(
          action: const NotificationAction(
            version: 1,
            type: NotificationActionType.home,
          ),
        ),
      ),
      isNull,
    );
    expect(
      NotificationRouteMapper.locationFor(
        _notification(NotificationType.vedicTip),
      ),
      isNull,
    );
    expect(
      NotificationRouteMapper.locationForPushData(const {'type': 'vedic-tip'}),
      isNull,
    );
  });

  group('engagement destinations', () {
    test('a weekly tip and a career digest do not navigate', () {
      for (final type in [NotificationType.careerUpdate]) {
        expect(
          NotificationRouteMapper.locationFor(_notification(type)),
          isNull,
          reason: '$type has no destination screen',
        );
      }
    });

    test('a Pro upsell in the feed opens the paywall', () {
      expect(
        NotificationRouteMapper.locationFor(
          _notification(NotificationType.proUpsell),
        ),
        Routes.paywall,
      );
    });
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
