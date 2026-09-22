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

  test('routes a practice reminder to the journal tab', () {
    // The comment saying no journal route exists went stale at PR4/PR7.
    // Journal is a TAB inside HomePageView, not a standalone screen, so the
    // destination is a home route that opens on that tab — the same shape
    // `Routes.conversationList` already uses for Ask. `Routes.journalPin` is
    // the gate, not where the user wants to land.
    expect(
      NotificationRouteMapper.locationFor(
        _notification(NotificationType.practiceReminder),
      ),
      Routes.journalTab,
    );
  });

  test('has no destination for types whose screen does not exist yet', () {
    for (final type in [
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

  group('locationForPushData', () {
    test('routes a tapped aha push to the aha screen', () {
      expect(
        NotificationRouteMapper.locationForPushData(const {
          NotificationRouteMapper.typeKey: 'aha-moment-ready',
          'notificationId': 'n-1',
        }),
        Routes.ahaMoment,
      );
    });

    test('routes a tapped ask push to its conversation via turnId', () {
      expect(
        NotificationRouteMapper.locationForPushData(const {
          NotificationRouteMapper.typeKey: 'ask-answered',
          NotificationRouteMapper.turnIdKey: 'turn-7',
        }),
        '/conversations/turn-7',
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
      expect(
        NotificationRouteMapper.locationForPushData(const {}),
        isNull,
      );
    });
  });

  group('engagement types have no destination screen yet', () {
    test('a weekly tip and a career digest do not navigate', () {
      for (final type in [
        NotificationType.vedicTip,
        NotificationType.careerUpdate,
      ]) {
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
