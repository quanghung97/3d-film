import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/conversation/models/responses/conversation_unread_status_response.dart';

void main() {
  for (final hasUnreadReply in [true, false]) {
    test('preserves hasUnreadReply=$hasUnreadReply on the wire', () {
      final response = ConversationUnreadStatusResponse.fromJson({
        'hasUnreadReply': hasUnreadReply,
      });

      expect(response.hasUnreadReply, hasUnreadReply);
      expect(response.toJson(), {'hasUnreadReply': hasUnreadReply});
    });
  }

  final invalidPayloads = <String, Map<String, dynamic>>{
    'missing': {},
    'null': {'hasUnreadReply': null},
    'string': {'hasUnreadReply': 'false'},
    'number': {'hasUnreadReply': 0},
  };
  for (final entry in invalidPayloads.entries) {
    test('rejects a ${entry.key} boolean instead of defaulting to false', () {
      expect(
        () => ConversationUnreadStatusResponse.fromJson(entry.value),
        throwsA(isA<TypeError>()),
      );
    });
  }
}
