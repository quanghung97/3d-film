import 'dart:typed_data';

import 'package:astara/domain/film/film_manifest.dart';

/// Device storage for completed Film playback data, scoped to its account.
abstract interface class IFilmPlaybackCache {
  Future<FilmManifest?> readManifest(String owner, String slot, String chart);
  Future<void> writeManifest(
    String owner,
    String slot,
    String chart,
    FilmManifest manifest,
  );
  Future<Uint8List?> readNarration(String owner, String slot);
  Future<void> writeNarration(String owner, String slot, Uint8List bytes);
  Future<void> clearOwner({required String ownerUserId});
}
