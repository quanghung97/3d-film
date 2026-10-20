import 'package:flutter/foundation.dart';

/// Stable test keys for application-level language composition.
abstract final class AppLanguageKey {
  /// The router app after its language preference has been restored.
  static const materialApp = ValueKey<String>('appLanguage.materialApp');
  static const evidenceBoundary = ValueKey<String>(
    'appLanguage.evidenceBoundary',
  );
}
