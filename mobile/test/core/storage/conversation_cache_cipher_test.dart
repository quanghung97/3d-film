import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/storage/conversation_cache_cipher.dart';
import 'package:lifelight/core/storage/secure_store.dart';

void main() {
  group('ConversationCacheCipher', () {
    late _MemorySecureStore store;
    late ConversationCacheCipher cipher;

    setUp(() {
      store = _MemorySecureStore();
      cipher = ConversationCacheCipher(store);
    });

    test('round-trips empty, Unicode, and large content', () async {
      for (final plaintext in [
        '',
        'Tử vi 🌙 — こんにちは',
        'conversation-content-' * 32768,
      ]) {
        final encrypted = await cipher.encrypt(
          ownerUserId: 'owner-a',
          plaintext: plaintext,
        );

        expect(encrypted, startsWith('v1:'));
        if (plaintext.isNotEmpty) {
          expect(encrypted, isNot(contains(plaintext)));
        }
        expect(
          await cipher.decrypt(ownerUserId: 'owner-a', envelope: encrypted),
          plaintext,
        );
      }
    });

    test('uses a fresh nonce for the same plaintext', () async {
      final first = await cipher.encrypt(
        ownerUserId: 'owner-a',
        plaintext: 'same content',
      );
      final second = await cipher.encrypt(
        ownerUserId: 'owner-a',
        plaintext: 'same content',
      );

      expect(first, isNot(second));
    });

    test(
      'rejects tampering, another owner key, and an unknown version',
      () async {
        final encrypted = await cipher.encrypt(
          ownerUserId: 'owner-a',
          plaintext: 'private content',
        );
        final tampered = '${encrypted.substring(0, encrypted.length - 2)}AA';

        await expectLater(
          cipher.decrypt(ownerUserId: 'owner-a', envelope: tampered),
          throwsA(isA<ConversationCacheCipherException>()),
        );
        await expectLater(
          cipher.decrypt(ownerUserId: 'owner-b', envelope: encrypted),
          throwsA(isA<ConversationCacheCipherException>()),
        );
        await expectLater(
          cipher.decrypt(
            ownerUserId: 'owner-a',
            envelope: encrypted.replaceFirst('v1:', 'v2:'),
          ),
          throwsA(isA<ConversationCacheCipherException>()),
        );
      },
    );

    test('rejects a missing key after prior encryption', () async {
      final encrypted = await cipher.encrypt(
        ownerUserId: 'owner-a',
        plaintext: 'private content',
      );
      await cipher.deleteKey(ownerUserId: 'owner-a');

      await expectLater(
        cipher.decrypt(ownerUserId: 'owner-a', envelope: encrypted),
        throwsA(isA<ConversationCacheCipherException>()),
      );
    });

    test('concurrent first writes reuse one generated owner key', () async {
      final envelopes = await Future.wait([
        cipher.encrypt(ownerUserId: 'owner-a', plaintext: 'first'),
        cipher.encrypt(ownerUserId: 'owner-a', plaintext: 'second'),
      ]);

      expect(
        await cipher.decrypt(ownerUserId: 'owner-a', envelope: envelopes[0]),
        'first',
      );
      expect(
        await cipher.decrypt(ownerUserId: 'owner-a', envelope: envelopes[1]),
        'second',
      );
    });

    test('keeps a key under its own prefix, apart from the default', () async {
      final other = ConversationCacheCipher(store, keyPrefix: 'app.other.v1.');
      final envelope = await other.encrypt(
        ownerUserId: 'owner-a',
        plaintext: 'other cache',
      );

      expect(store.values.keys, ['app.other.v1.owner-a']);

      await cipher.deleteKey(ownerUserId: 'owner-a');
      expect(
        await other.decrypt(ownerUserId: 'owner-a', envelope: envelope),
        'other cache',
        reason: 'deleting the default key leaves the other cache readable',
      );
    });
  });
}

final class _MemorySecureStore implements SecureStore {
  final values = <String, String>{};

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}
