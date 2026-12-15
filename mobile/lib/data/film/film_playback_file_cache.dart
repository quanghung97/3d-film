import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:astara/core/logging/app_talker.dart';
import 'package:astara/core/storage/conversation_cache_cipher.dart';
import 'package:astara/core/storage/owner_write_fence.dart';
import 'package:astara/data/film/film_manifest_codec.dart';
import 'package:astara/domain/film/film_manifest.dart';
import 'package:astara/domain/film/i_film_playback_cache.dart';
import 'package:crypto/crypto.dart';

/// Keeps replay data in the app cache, encrypted under a separate account key.
final class FilmPlaybackFileCache implements IFilmPlaybackCache {
  FilmPlaybackFileCache(this._directory, this._cipher);

  static const keyPrefix = 'app.film_playback_key.v1.';

  final Future<Directory> Function() _directory;
  final ConversationCacheCipher _cipher;
  final _fence = OwnerWriteFence();

  Future<Directory> _ownerDirectory(String owner) async => Directory(
    '${(await _directory()).path}/film_playback_v1/${sha256.convert(utf8.encode(owner))}',
  );

  Future<File> _file(String owner, String slot) async => File(
    '${(await _ownerDirectory(owner)).path}/${sha256.convert(utf8.encode(slot))}',
  );

  @override
  Future<FilmManifest?> readManifest(
    String owner,
    String slot,
    String chart,
  ) async {
    final bytes = await _read(owner, 'manifest.$slot');
    if (bytes == null) return null;
    try {
      final json = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      return json['chart'] == chart ? decodeFilmManifest(json['film']) : null;
    } on Object {
      return null;
    }
  }

  @override
  Future<void> writeManifest(
    String owner,
    String slot,
    String chart,
    FilmManifest manifest,
  ) => _write(
    owner,
    'manifest.$slot',
    utf8.encode(jsonEncode({'chart': chart, 'film': manifest.toJson()})),
  );

  @override
  Future<Uint8List?> readNarration(String owner, String slot) =>
      _read(owner, 'narration.$slot');

  Future<Uint8List?> _read(String owner, String slot) async {
    try {
      final file = await _file(owner, slot);
      if (!file.existsSync()) return null;
      final bytes = await _cipher.decryptBytes(owner, await file.readAsBytes());
      return bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
    } on Object {
      return null;
    }
  }

  @override
  Future<void> writeNarration(String owner, String slot, Uint8List bytes) =>
      _write(owner, 'narration.$slot', bytes);

  Future<void> _write(String owner, String slot, Uint8List bytes) =>
      _fence.write(owner, () async {
        try {
          final file = await _file(owner, slot);
          await file.parent.create(recursive: true);
          final pending = File('${file.path}.pending');
          await pending.writeAsBytes(
            await _cipher.encryptBytes(owner, bytes),
            flush: true,
          );
          await pending.rename(file.path);
        } on Object catch (error) {
          appTalker.warning('Film cache write failed: ${error.runtimeType}');
        }
      });

  @override
  Future<void> clearOwner({required String ownerUserId}) =>
      _fence.clear(ownerUserId, () async {
        try {
          await _cipher.deleteKey(ownerUserId: ownerUserId);
        } finally {
          final folder = await _ownerDirectory(ownerUserId);
          if (folder.existsSync()) await folder.delete(recursive: true);
        }
      });
}
