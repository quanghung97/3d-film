import 'package:flutter_test/flutter_test.dart';
import 'package:astara/data/notification/models/responses/notification_response.dart';
import 'package:astara/domain/notification/entities/notification_entity.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';

void main() {
  test('decodes the daily calendar type and persisted calendar action', () {
    final entity = NotificationResponse.fromJson({
      'id': 'calendar-1',
      'type': 'daily-calendar',
      'title': 'Your day at a glance',
      'body': 'Check today’s supportive and caution periods.',
      'created_at': '2026-10-30T02:00:00Z',
      'data': {
        'date': '2026-10-30',
        'action': {'version': 1, 'type': 'calendar', 'mode': 'vedic'},
      },
    }).toEntity();

    expect(entity.type.wireValue, 'daily-calendar');
    expect(entity.action?.type.name, 'calendar');
    expect(entity.action?.mode, AstrologyMode.vedic);
    expect(entity.data?['date'], '2026-10-30');
    expect(
      NotificationType.fromWireValue('daily-calendar').wireValue,
      'daily-calendar',
    );
  });

  test('maps the notification wire contract to its domain entity', () {
    final response = NotificationResponse.fromJson({
      'id': 'notif-1',
      'type': 'ask-answered',
      'title': 'Your Ask reply is ready',
      'body': 'Open the letter to reveal your answer.',
      'data': {'turnId': 'turn-1'},
      'read_at': '2026-09-14T09:00:00.000Z',
      'sent_at': '2026-09-14T08:30:00.000Z',
      'created_at': '2026-09-14T08:00:00.000Z',
    });

    final entity = response.toEntity();

    expect(entity.id, 'notif-1');
    expect(entity.type, NotificationType.askAnswered);
    expect(entity.title, 'Your Ask reply is ready');
    expect(entity.body, 'Open the letter to reveal your answer.');
    expect(entity.data, {'turnId': 'turn-1'});
    expect(entity.readAt, DateTime.utc(2026, 9, 14, 9));
    expect(entity.sentAt, DateTime.utc(2026, 9, 14, 8, 30));
    expect(entity.createdAt, DateTime.utc(2026, 9, 14, 8));
  });

  test('treats an unread notification with absent optional fields as unread', () {
    final response = NotificationResponse.fromJson({
      'id': 'notif-2',
      'type': 'vedic-tip',
      'title': 'Weekly learning tip',
      'body': 'A short reflection for today.',
      'read_at': null,
      'sent_at': null,
      'created_at': '2026-09-14T08:00:00.000Z',
    });

    final entity = response.toEntity();

    expect(entity.data, isNull);
    expect(entity.readAt, isNull);
    expect(entity.sentAt, isNull);
  });

  test('falls back to unknown for an unrecognised server type', () {
    final response = NotificationResponse.fromJson({
      'id': 'notif-3',
      'type': 'some-new-type-not-yet-known',
      'title': 'New feature',
      'body': 'Body text',
      'read_at': null,
      'sent_at': null,
      'created_at': '2026-09-14T08:00:00.000Z',
    });

    expect(response.toEntity().type, NotificationType.unknown);
  });
}
