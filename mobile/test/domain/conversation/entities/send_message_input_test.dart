import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/conversation/entities/send_message_input.dart';

void main() {
  const clientMessageId = '550e8400-e29b-41d4-a716-446655440000';

  test('preserves a valid follow-up input', () {
    final input = SendMessageInput(
      clientMessageId: clientMessageId,
      message: 'Can you explain that further?',
    );

    expect(input.clientMessageId, clientMessageId);
    expect(input.message, 'Can you explain that further?');
  });

  test('rejects blank, invalid-id, and over-limit follow-up inputs', () {
    expect(
      () => SendMessageInput(clientMessageId: clientMessageId, message: ' '),
      throwsA(isA<ArgumentError>()),
    );
    expect(
      () => SendMessageInput(clientMessageId: 'not-a-uuid', message: 'Hello'),
      throwsA(isA<ArgumentError>()),
    );
    expect(
      () => SendMessageInput(
        clientMessageId: clientMessageId,
        message: 'x' * (SendMessageInput.maxMessageLength + 1),
      ),
      throwsA(isA<ArgumentError>()),
    );
  });
}
