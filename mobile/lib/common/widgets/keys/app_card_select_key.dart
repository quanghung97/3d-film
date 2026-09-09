import 'package:flutter/foundation.dart';

/// Test keys for [AppCardSelect]
/// (`lib/common/widgets/card_select/app_card_select.dart`).
abstract final class AppCardSelectKey {
  /// The tappable card surface.
  static const card = ValueKey<String>('common.appCardSelect.card');

  /// The card's title.
  static const title = ValueKey<String>('common.appCardSelect.title');

  /// The supporting line under the title.
  static const description = ValueKey<String>(
    'common.appCardSelect.description',
  );

  /// The "PRO" badge, present only on gated options.
  static const proBadge = ValueKey<String>('common.appCardSelect.proBadge');

  /// The localized label inside the "PRO" badge.
  static const proLabel = ValueKey<String>('common.appCardSelect.proLabel');
}
