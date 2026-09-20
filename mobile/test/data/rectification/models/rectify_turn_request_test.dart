import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/rectification/models/requests/rectify_turn_request.dart';

void main() {
  group('RectifyTurnRequest.toJson', () {
    test('a first turn with a known time omits sessionId, message, '
        'estimatedWindow and coordinates when absent', () {
      const request = RectifyTurnRequest(knownTime: '14:00');

      expect(request.toJson(), {'knownTime': '14:00'});
    });

    test('a first turn with an estimated window and cached coordinates uses '
        'snake_case birth_latitude/birth_longitude keys', () {
      const request = RectifyTurnRequest(
        estimatedWindow: {'start': '18:00', 'end': '22:00'},
        birthLatitude: 10.5,
        birthLongitude: 106.6,
      );

      expect(request.toJson(), {
        'estimatedWindow': {'start': '18:00', 'end': '22:00'},
        'birth_latitude': 10.5,
        'birth_longitude': 106.6,
      });
    });

    test('a follow-up turn sends only sessionId and message', () {
      const request = RectifyTurnRequest(
        sessionId: 'rect-session-1',
        message: 'Mùa hè',
      );

      expect(request.toJson(), {
        'sessionId': 'rect-session-1',
        'message': 'Mùa hè',
      });
    });

    test('never includes a mode or language key, even when constructing all '
        'other fields (A3 defaults mode server-side; language rides the '
        'Accept-Language interceptor)', () {
      const request = RectifyTurnRequest(
        sessionId: 'rect-session-1',
        message: 'Mùa hè',
        knownTime: '14:00',
        estimatedWindow: {'start': '18:00', 'end': '22:00'},
        birthLatitude: 10.5,
        birthLongitude: 106.6,
      );

      final json = request.toJson();
      expect(json.containsKey('mode'), isFalse);
      expect(json.containsKey('language'), isFalse);
    });
  });
}
