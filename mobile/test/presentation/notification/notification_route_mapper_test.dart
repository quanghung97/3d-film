import 'package:flutter_test/flutter_test.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/domain/notification/entities/notification_entity.dart';
import 'package:astara/domain/notification/entities/notification_action.dart';
import 'package:astara/presentation/notification/notification_route_mapper.dart';
import 'package:astara/data/notification/models/responses/notification_response.dart';

void main() {
  test('daily calendar feed and push open personalized calendar', () {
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
    expect(NotificationRouteMapper.locationFor(notification), '/calendar');
    expect(
      NotificationRouteMapper.locationForPushData({'type': 'daily-calendar'}),
      '/calendar',
    );
    expect(
      NotificationRouteMapper.locationFor(
        notification.copyWith(
          action: NotificationAction(
            version: 2,
            type: notification.action!.type,
          ),
        ),
      ),
      isNull,
    );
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

  test('routes an aha moment to its screen', () {
    expect(
      NotificationRouteMapper.locationFor(
        _notification(NotificationType.ahaMomentReady),
      ),
      Routes.ahaMoment,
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

  test('routes Synastry letters using a validated turn id from the feed', () {
    expect(
      NotificationRouteMapper.locationFor(
        _notification(
          NotificationType.synastryAnswered,
          data: const {NotificationRouteMapper.turnIdKey: 'turn-7'},
        ),
      ),
      Routes.synastryResultPath('turn-7'),
    );
    expect(
      NotificationRouteMapper.locationFor(
        _notification(
          NotificationType.synastryFailed,
          data: const {NotificationRouteMapper.turnIdKey: 'turn-8'},
        ),
      ),
      '/synastry/letters?turnId=turn-8',
    );
  });

  group('answered Synastry lifecycle', () {
    for (final status in <String?>[
      null,
      'pending',
      'answered_sealed',
      'failed',
      'future_status',
      'answered_opened',
      'answered_locked',
    ]) {
      final isOpened =
          status == 'answered_opened' || status == 'answered_locked';
      final expected = isOpened
          ? Routes.synastryReadingLaunchPath('turn-7')
          : Routes.synastryResultPath('turn-7');

      test(
        '$status preserves unread flow and only opens readings already read',
        () {
          final data = <String, dynamic>{
            NotificationRouteMapper.turnIdKey: 'turn-7',
            NotificationRouteMapper.statusKey: ?status,
          };
          final notification = _notification(
            NotificationType.synastryAnswered,
            data: data,
          );
          expect(NotificationRouteMapper.locationFor(notification), expected);
          expect(
            NotificationRouteMapper.locationForPushData({
              NotificationRouteMapper.typeKey: 'synastry-answered',
              ...data,
            }),
            expected,
          );
          expect(
            NotificationRouteMapper.locationFor(
              notification.copyWith(
                action: const NotificationAction(
                  version: 1,
                  type: NotificationActionType.synastryLetters,
                  turnId: 'turn-7',
                ),
              ),
            ),
            expected,
          );
        },
      );
    }

    test('notification readAt alone does not mean its letter was opened', () {
      final notification = _notification(
        NotificationType.synastryAnswered,
        data: const {NotificationRouteMapper.turnIdKey: 'turn-7'},
      ).copyWith(readAt: DateTime.utc(2026, 10, 13));
      expect(
        NotificationRouteMapper.locationFor(notification),
        Routes.synastryResultPath('turn-7'),
      );
    });
  });

  test('encodes an opaque turn id without letting it alter route query', () {
    expect(
      Routes.synastryLettersPath('turn-a&admin=true'),
      '/synastry/letters?turnId=turn-a%26admin%3Dtrue',
    );
  });

  test('does not navigate to Synastry letters without a valid turn id', () {
    for (final type in [
      NotificationType.synastryAnswered,
      NotificationType.synastryFailed,
    ]) {
      for (final value in [null, '', ' ', '../secret', 123]) {
        expect(
          NotificationRouteMapper.locationFor(
            _notification(
              type,
              data: value == null
                  ? null
                  : {NotificationRouteMapper.turnIdKey: value},
            ),
          ),
          isNull,
        );
      }
    }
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
    test('routes a Synastry push to its letter without its narrative', () {
      expect(
        NotificationRouteMapper.locationForPushData(const {
          NotificationRouteMapper.typeKey: 'synastry-answered',
          NotificationRouteMapper.turnIdKey: 'turn-7',
        }),
        Routes.synastryResultPath('turn-7'),
      );
    });
    test('routes a tapped aha push to the aha screen', () {
      expect(
        NotificationRouteMapper.locationForPushData(const {
          NotificationRouteMapper.typeKey: 'aha-moment-ready',
          'notificationId': 'n-1',
        }),
        Routes.ahaMoment,
      );
    });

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
