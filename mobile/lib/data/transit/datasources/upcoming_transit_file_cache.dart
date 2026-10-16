import 'dart:convert';
import 'dart:io';

import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/core/storage/conversation_cache_cipher.dart';
import 'package:lifelight/core/storage/owner_write_fence.dart';
import 'package:lifelight/data/transit/models/local/upcoming_transit_cache_record.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/entities/upcoming_transit_snapshot.dart';
import 'package:lifelight/domain/transit/i_upcoming_transit_cache.dart';

/// Keeps the last upcoming transits as one small file per user, mode and language
/// under [_directory], each holding a JSON record sealed in the owner-scoped
/// [ConversationCacheCipher] envelope (AES-GCM, key in the secure store).
///
/// The transits are personal — read from the user's chart — so they are
/// encrypted at rest like cached conversations, under a key of their own.
final class UpcomingTransitFileCache implements IUpcomingTransitCache {
  UpcomingTransitFileCache(this._directory, this._cipher);

  /// Where each owner's cache key lives, apart from the Conversation cache's.
  static const keyPrefix = 'app.upcoming_transit_cache_key.v1.';

  static const _folder = 'upcoming_transits';

  final Future<Directory> Function() _directory;
  final ConversationCacheCipher _cipher;
  final _fence = OwnerWriteFence();

  @override
  Future<UpcomingTransitSnapshot?> read({
    required String ownerUserId,
    required AstrologyMode mode,
    required String languageCode,
  }) async {
    File? file;
    try {
      file = await _file(ownerUserId, mode, languageCode);
      if (!file.existsSync()) return null;
      final json = await _cipher.decrypt(
        ownerUserId: ownerUserId,
        envelope: await file.readAsString(),
      );
      final record = UpcomingTransitCacheRecord.fromJson(
        jsonDecode(json) as Map<String, dynamic>,
      );
      if (record.version != UpcomingTransitCacheRecord.currentVersion) {
        throw const FormatException('Unsupported cache record');
      }
      return UpcomingTransitSnapshot(
        transits: record.transits
            .map((transit) => transit.toEntity())
            .toList(growable: false),
        fetchedAt: record.fetchedAt,
        contextKey: record.contextKey,
      );
    } on Object {
      // Corrupt, sealed with a deleted key, or another layout: a miss, and
      // dropped so it is not tried again. Nothing about it is logged.
      if (file != null) await _delete(file);
      return null;
    }
  }

  @override
  Future<void> write({
    required String ownerUserId,
    required AstrologyMode mode,
    required String languageCode,
    required List<TransitEvent> transits,
    required DateTime fetchedAt,
    required String contextKey,
  }) => _fence.write(
    ownerUserId,
    () => _write(
      ownerUserId,
      mode,
      languageCode,
      transits,
      fetchedAt,
      contextKey,
    ),
  );

  Future<void> _write(
    String ownerUserId,
    AstrologyMode mode,
    String languageCode,
    List<TransitEvent> transits,
    DateTime fetchedAt,
    String contextKey,
  ) async {
    try {
      final file = await _file(ownerUserId, mode, languageCode);
      await file.parent.create(recursive: true);
      final record = UpcomingTransitCacheRecord(
        version: UpcomingTransitCacheRecord.currentVersion,
        transits: transits.map((transit) => transit.toCacheRecord()).toList(),
        fetchedAt: fetchedAt.toUtc(),
        contextKey: contextKey,
      );
      final envelope = await _cipher.encrypt(
        ownerUserId: ownerUserId,
        plaintext: jsonEncode(record.toJson()),
      );
      // Written aside, then moved over the old file, so a write cut short
      // never leaves a half file to read.
      final pending = File('${file.path}.pending');
      await pending.writeAsString(envelope, flush: true);
      await pending.rename(file.path);
    } on Object catch (error) {
      // Best effort: the orbit already shows these transits; only the next
      // cold start misses them.
      appTalker.warning(
        'Upcoming transit cache write failed: ${error.runtimeType}',
      );
    }
  }

  @override
  Future<void> clearOwner({required String ownerUserId}) =>
      _fence.clear(ownerUserId, () => _clearOwner(ownerUserId));

  Future<void> _clearOwner(String ownerUserId) async {
    try {
      await _cipher.deleteKey(ownerUserId: ownerUserId);
    } on Object {
      // The files below go anyway, and without the key they are unreadable.
    }
    for (final mode in AstrologyMode.values) {
      for (final languageCode in [..._supportedLanguages, null]) {
        try {
          final file = await _file(ownerUserId, mode, languageCode);
          await _delete(file);
          await _delete(File('${file.path}.pending'));
        } on Object {
          // Best effort: an undeletable file is sealed under a deleted key.
        }
      }
    }
  }

  static const _supportedLanguages = ['en', 'vi'];

  /// The id is encoded and language validated before constructing a path.
  /// A null language is used only to remove legacy unlabeled files.
  Future<File> _file(
    String ownerUserId,
    AstrologyMode mode,
    String? languageCode,
  ) async {
    final root = await _directory();
    final owner = base64Url
        .encode(utf8.encode(ownerUserId))
        .replaceAll('=', '');
    final language = _supportedLanguages.contains(languageCode)
        ? languageCode
        : 'en';
    final suffix = languageCode == null ? '' : '_$language';
    return File('${root.path}/$_folder/${owner}_${mode.wireValue}$suffix.json');
  }

  Future<void> _delete(File file) async {
    try {
      if (file.existsSync()) await file.delete();
    } on FileSystemException {
      // Already gone, or the next write replaces it.
    }
  }
}
