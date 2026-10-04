import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/conversation/entities/conversation_transit.dart';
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

  test('allows a conversation without a location pair', () {
    final input = CreateConversationInput(
      clientMessageId: validClientMessageId,
      message: validMessage,
      language: validLanguage,
    );

    expect(input.currentLatitude, isNull);
    expect(input.currentLongitude, isNull);
  });

  test('requires latitude and longitude as an all-or-none pair', () {
    expect(
      () => CreateConversationInput(
        clientMessageId: validClientMessageId,
        message: validMessage,
        language: validLanguage,
        currentLatitude: validLatitude,
      ),
      throwsA(isA<ArgumentError>()),
    );
    expect(
      () => CreateConversationInput(
        clientMessageId: validClientMessageId,
        message: validMessage,
        language: validLanguage,
        currentLongitude: validLongitude,
      ),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('rejects a message longer than the backend maximum', () {
    expect(
      () => CreateConversationInput(
        clientMessageId: validClientMessageId,
        message: 'x' * (CreateConversationInput.maxMessageLength + 1),
        language: validLanguage,
      ),
      throwsA(isA<ArgumentError>()),
    );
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

  group('asked from a transit', () {
    final transit = ConversationTransit(
      eventId: 'evt-mars-leo',
      title: 'A changing rhythm around marriage',
      planet: AstrologyPlanet.mars,
      occursAt: DateTime.utc(2026, 3, 12, 2, 41),
      description: 'Mars enters Leo.',
    );

    test('carries the transit and the quoted passage', () {
      final input = CreateConversationInput(
        clientMessageId: validClientMessageId,
        message: validMessage,
        language: validLanguage,
        transit: transit,
        quote: 'Năng lượng của Sao Hỏa',
      );

      expect(input.transit, transit);
      expect(input.quote, 'Năng lượng của Sao Hỏa');
    });

    test('has neither unless asked from a transit', () {
      final input = CreateConversationInput(
        clientMessageId: validClientMessageId,
        message: validMessage,
        language: validLanguage,
      );

      expect(input.transit, isNull);
      expect(input.quote, isNull);
    });

    test('rejects a blank quote', () {
      expect(
        () => CreateConversationInput(
          clientMessageId: validClientMessageId,
          message: validMessage,
          language: validLanguage,
          transit: transit,
          quote: '   ',
        ),
        throwsArgumentError,
      );
    });

    test('rejects a quote longer than the backend maximum', () {
      expect(
        () => CreateConversationInput(
          clientMessageId: validClientMessageId,
          message: validMessage,
          language: validLanguage,
          transit: transit,
          quote: 'a' * (CreateConversationInput.maxQuoteLength + 1),
        ),
        throwsArgumentError,
      );
    });

    test('trims a long selection to the quote maximum with an ellipsis', () {
      final quote = CreateConversationInput.quoteFromSelection(
        '  ${'a' * 600}  ',
      );

      expect(quote.length, CreateConversationInput.maxQuoteLength);
      expect(quote, endsWith('…'));
      expect(CreateConversationInput.quoteFromSelection('  Short  '), 'Short');
    });

    test('offers a suggested question as a message the API accepts', () {
      expect(
        CreateConversationInput.messageFromSuggestion(
          '  What should I finish first?  ',
        ),
        'What should I finish first?',
      );

      final long = CreateConversationInput.messageFromSuggestion('a' * 600);
      expect(long.length, CreateConversationInput.maxMessageLength);
      expect(long, isNot(endsWith('…')), reason: 'the user edits it freely');
    });

    test('never splits a surrogate pair when cutting a suggestion', () {
      // An emoji straddling the limit would otherwise leave half a pair.
      final suggestion =
          '${'a' * (CreateConversationInput.maxMessageLength - 1)}🌙 tail';

      final message = CreateConversationInput.messageFromSuggestion(suggestion);

      expect(message, 'a' * (CreateConversationInput.maxMessageLength - 1));
      expect(
        () => CreateConversationInput(
          clientMessageId: validClientMessageId,
          message: message,
          language: validLanguage,
        ),
        returnsNormally,
      );
    });
  });
}
