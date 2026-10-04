import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:lifelight/core/storage/secure_store.dart';

/// Authenticated field encryption for owner-scoped Conversation cache text.
final class ConversationCacheCipher {
  /// [keyPrefix] names where each owner's key is kept, so another owner-
  /// scoped cache can use this cipher under keys of its own.
  ConversationCacheCipher(
    this._store, {
    Random? random,
    String keyPrefix = conversationKeyPrefix,
  }) : _random = random ?? Random.secure(),
       // ignore: prefer_initializing_formals
       _keyPrefix = keyPrefix;

  /// Where the Conversation cache keeps each owner's key.
  static const conversationKeyPrefix = 'app.conversation_cache_key.v1.';
  static const _version = 'v1';
  static const _keyLength = 32;
  static const _nonceLength = 12;
  static const _macLength = 16;

  final SecureStore _store;
  final Random _random;
  final String _keyPrefix;
  final Cipher _algorithm = AesGcm.with256bits();
  final _keys = <String, Future<List<int>>>{};

  /// Encrypts [plaintext] using the key scoped to [ownerUserId].
  Future<String> encrypt({
    required String ownerUserId,
    required String plaintext,
  }) async {
    try {
      final secretBox = await _algorithm.encrypt(
        utf8.encode(plaintext),
        secretKey: SecretKey(await _loadOrCreateKey(ownerUserId)),
        nonce: _randomBytes(_nonceLength),
        aad: utf8.encode(ownerUserId),
      );
      return '$_version:${base64UrlEncode(secretBox.concatenation())}';
    } on Object catch (_) {
      throw const ConversationCacheCipherException();
    }
  }

  /// Decrypts one versioned envelope or throws a non-sensitive cache error.
  Future<String> decrypt({
    required String ownerUserId,
    required String envelope,
  }) async {
    try {
      final separator = envelope.indexOf(':');
      if (separator < 0 || envelope.substring(0, separator) != _version) {
        throw const FormatException('Unsupported cache envelope');
      }
      final rawKey = await _store.read(_keyName(ownerUserId));
      if (rawKey == null) throw const FormatException('Missing cache key');
      final keyBytes = base64Url.decode(rawKey);
      if (keyBytes.length != _keyLength) {
        throw const FormatException('Invalid cache key');
      }
      final box = SecretBox.fromConcatenation(
        base64Url.decode(envelope.substring(separator + 1)),
        nonceLength: _nonceLength,
        macLength: _macLength,
      );
      final plaintext = await _algorithm.decrypt(
        box,
        secretKey: SecretKey(keyBytes),
        aad: utf8.encode(ownerUserId),
      );
      return utf8.decode(plaintext);
    } on Object catch (_) {
      throw const ConversationCacheCipherException();
    }
  }

  /// Deletes the owner key so remaining ciphertext is no longer decryptable.
  Future<void> deleteKey({required String ownerUserId}) =>
      _deleteKey(ownerUserId);

  Future<List<int>> _loadOrCreateKey(String ownerUserId) async {
    final future = _keys.putIfAbsent(
      ownerUserId,
      () => _readOrCreateKey(ownerUserId),
    );
    try {
      return await future;
    } on Object {
      if (identical(_keys[ownerUserId], future)) {
        _keys.remove(ownerUserId);
      }
      rethrow;
    }
  }

  Future<List<int>> _readOrCreateKey(String ownerUserId) async {
    final keyName = _keyName(ownerUserId);
    final stored = await _store.read(keyName);
    if (stored != null) {
      final bytes = base64Url.decode(stored);
      if (bytes.length != _keyLength) {
        throw const ConversationCacheCipherException();
      }
      return bytes;
    }
    final bytes = _randomBytes(_keyLength);
    await _store.write(keyName, base64UrlEncode(bytes));
    return bytes;
  }

  Future<void> _deleteKey(String ownerUserId) async {
    _keys.remove(ownerUserId);
    await _store.delete(_keyName(ownerUserId));
  }

  List<int> _randomBytes(int length) =>
      List<int>.generate(length, (_) => _random.nextInt(256), growable: false);

  String _keyName(String ownerUserId) => '$_keyPrefix$ownerUserId';
}

/// Deliberately content-free error surfaced only inside the cache boundary.
final class ConversationCacheCipherException implements Exception {
  const ConversationCacheCipherException();
}
