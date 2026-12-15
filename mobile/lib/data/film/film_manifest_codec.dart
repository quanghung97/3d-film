import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/film/film_manifest.dart';

/// Decodes a committed Film from the service or the device cache.
FilmManifest decodeFilmManifest(Object? json) {
  if (json is! Map<String, dynamic> ||
      json['status'] != 'committed' ||
      json['openingScene'] != 'OPENING' ||
      json['endingScene'] != 'ENDING') {
    throw const FormatException('Film is not committed');
  }
  final mode = switch (json['mode']) {
    'western' => AstrologyMode.western,
    'vedic' || null => AstrologyMode.vedic,
    _ => throw const FormatException('Invalid Film mode'),
  };
  return FilmManifest(
    filmId: json['filmId'] as String,
    locale: json['locale'] as String,
    mode: mode,
    chartRevision: json['chartRevision'] as String,
    dashaAsOf: json['dashaAsOf'] as String,
    registryVersion: json['registryVersion'] as String,
    policyVersion: json['policyVersion'] as String,
    knowledgeVersion: json['knowledgeVersion'] as String,
    readings: [
      for (final reading
          in (json['readings'] as List).cast<Map<String, dynamic>>())
        FilmManifestReading(
          readingId: reading['readingId'] as String,
          section: reading['section'] as String,
          slot: reading['slot'] as String,
          configurationId: reading['configurationId'] as String,
          sceneType: reading['sceneType'] as String,
          sceneParams: reading['sceneParams'] as Map<String, dynamic>,
          markdown: reading['markdown'] as String,
          evidenceIds: (reading['evidenceIds'] as List).cast<String>(),
        ),
    ],
  );
}
