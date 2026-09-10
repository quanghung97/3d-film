import 'package:flutter/foundation.dart';

/// Test keys for [AppLifemapCta]
/// (`lib/common/widgets/lifemap_cta/app_lifemap_cta.dart`).
abstract final class AppLifemapCtaKey {
  /// The tappable card surface.
  static const card = ValueKey<String>('common.appLifemapCta.card');

  /// The card's title.
  static const title = ValueKey<String>('common.appLifemapCta.title');

  /// The optional supporting line under the title.
  static const subtitle = ValueKey<String>('common.appLifemapCta.subtitle');

  /// The mode-specific illustration.
  static const illustration = ValueKey<String>(
    'common.appLifemapCta.illustration',
  );
}
