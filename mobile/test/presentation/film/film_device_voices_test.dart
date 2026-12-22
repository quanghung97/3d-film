import 'package:astara/presentation/film/film_device_voices.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'combines the pack with distinct offline voices of the same language',
    () async {
      const channel = MethodChannel('flutter_tts');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'getVoices');
        return [
          {'name': 'English', 'locale': 'en-US'},
          {'name': 'Cloud', 'locale': 'fr-FR', 'network_required': '1'},
          {
            'name': 'Unavailable',
            'locale': 'fr-FR',
            'features': 'notInstalled',
          },
          {'name': 'Amélie', 'locale': 'fr-CA', 'identifier': 'amelie'},
          {'name': 'Thomas', 'locale': 'fr-FR', 'identifier': 'thomas'},
          {'name': 'Thomas', 'locale': 'fr-FR', 'identifier': 'thomas-plus'},
          {'name': 'Audrey', 'locale': 'fr-FR', 'identifier': 'audrey'},
        ];
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      final french = await filmVoiceOptions(
        'fr',
        preferredVoice: 'device:amelie',
      );
      expect(french.map((voice) => voice.displayName), [
        'Siwis',
        'Amélie',
        'Audrey',
      ]);
      expect(french.every((voice) => voice.locale == 'fr'), isTrue);
      expect(french.skip(1).every((voice) => voice.usesDevice), isTrue);
      expect((await filmVoiceOptions('vi')).map((voice) => voice.displayName), [
        'Quỳnh Anh',
        'Mai Anh',
        'Trúc Ly',
      ]);
      expect((await filmVoiceOptions('ja')).map((voice) => voice.displayName), [
        'F2',
        'M2',
      ]);
      final english = await filmVoiceOptions('en');
      expect(english.map((voice) => voice.displayName), [
        'Eleanor',
        'Iris',
        'Vincent',
      ]);
      expect(english.map((voice) => voice.name), [
        'en',
        'en-isabella',
        'en-puck',
      ]);
      expect(english.map((voice) => voice.speaker), [null, 1, 2]);
    },
  );
}
