import 'package:flutter/foundation.dart';

/// Test keys for [AppChip] (`lib/common/widgets/app_chip.dart`).
abstract final class AppChipKey {
  /// The tappable chip surface.
  static const chip = ValueKey<String>('common.appChip.chip');

  /// The label text, for copy assertions.
  static const label = ValueKey<String>('common.appChip.label');
}
