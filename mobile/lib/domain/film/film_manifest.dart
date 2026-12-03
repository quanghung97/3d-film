import 'package:astara/domain/astrology/entities/astrology_mode.dart';

/// An immutable, versioned Film delivered by the chart service.
final class FilmManifest {
  FilmManifest({
    required this.filmId,
    required this.locale,
    required this.chartRevision,
    required this.dashaAsOf,
    required this.registryVersion,
    required this.policyVersion,
    required this.knowledgeVersion,
    required List<FilmManifestReading> readings,
    this.mode = AstrologyMode.vedic,
  }) : readings = List.unmodifiable(readings);

  final String filmId;
  final String locale;

  /// Saved chart mode carried by [mode] on the wire. Legacy manifests are Vedic.
  final AstrologyMode mode;

  final String chartRevision;
  final String dashaAsOf;
  final String registryVersion;
  final String policyVersion;
  final String knowledgeVersion;
  final List<FilmManifestReading> readings;

  /// Binding consumed by the existing bundled WebView.
  Map<String, Object?> toJson() => {
    'filmId': filmId,
    'locale': locale,
    'mode': mode.wireValue,
    'chartRevision': chartRevision,
    'dashaAsOf': dashaAsOf,
    'registryVersion': registryVersion,
    'policyVersion': policyVersion,
    'knowledgeVersion': knowledgeVersion,
    'status': 'committed',
    'openingScene': 'OPENING',
    'endingScene': 'ENDING',
    'readings': [for (final reading in readings) reading.toJson()],
  };
}

/// Scene settings are resolved by the publisher and checked by the WebView.
final class FilmManifestReading {
  FilmManifestReading({
    required this.readingId,
    required this.section,
    required this.slot,
    required this.configurationId,
    required this.sceneType,
    required Map<String, Object?> sceneParams,
    required this.markdown,
    required List<String> evidenceIds,
  }) : _sceneParams = Map.unmodifiable(sceneParams),
       _evidenceIds = List.unmodifiable(evidenceIds);

  final String readingId;
  final String section;
  final String slot;
  final String configurationId;
  final String sceneType;
  final String markdown;
  final Map<String, Object?> _sceneParams;
  final List<String> _evidenceIds;

  Map<String, Object?> toJson() => {
    'readingId': readingId,
    'section': section,
    'slot': slot,
    'configurationId': configurationId,
    'sceneType': sceneType,
    'sceneParams': _sceneParams,
    'markdown': markdown,
    'evidenceIds': _evidenceIds,
  };
}
