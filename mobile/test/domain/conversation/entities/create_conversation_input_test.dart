import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';

void main() {
  const validClientMessageId = '550e8400-e29b-41d4-a716-446655440000';
  const validMessage = 'What should I focus on next?';
  const validLanguage = 'en';
  const validLatitude = 10.8231;
  const validLongitude = 106.6297;

  test('preserves a valid create-conversation input', () {
    final input = CreateConversationInput(
      clientMessageId: validClientMessageId,
      message: validMessage,
      language: validLanguage,
      currentLatitude: validLatitude,
      currentLongitude: validLongitude,
    );

    expect(input.message, validMessage);
    expect(input.language, validLanguage);
    expect(input.currentLatitude, validLatitude);
    expect(input.currentLongitude, validLongitude);
  });

  test('rejects a blank message', () {
    expect(
      () => CreateConversationInput(
        clientMessageId: validClientMessageId,
        message: ' \n\t',
        language: validLanguage,
        currentLatitude: validLatitude,
        currentLongitude: validLongitude,
      ),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('rejects a non-UUID client message id', () {
    expect(
      () => CreateConversationInput(
        clientMessageId: 'client-message-1',
        message: validMessage,
        language: validLanguage,
        currentLatitude: validLatitude,
        currentLongitude: validLongitude,
      ),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('rejects non-finite current coordinates', () {
    for (final coordinate in <double>[
      double.nan,
      double.infinity,
      -double.infinity,
    ]) {
      expect(
        () => CreateConversationInput(
          clientMessageId: validClientMessageId,
          message: validMessage,
          language: validLanguage,
          currentLatitude: coordinate,
          currentLongitude: validLongitude,
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => CreateConversationInput(
          clientMessageId: validClientMessageId,
          message: validMessage,
          language: validLanguage,
          currentLatitude: validLatitude,
          currentLongitude: coordinate,
        ),
        throwsA(isA<ArgumentError>()),
      );
    }
  });
}
