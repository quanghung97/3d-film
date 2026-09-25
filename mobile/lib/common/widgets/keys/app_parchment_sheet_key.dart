import 'package:flutter/foundation.dart';

/// Test keys for [AppParchmentSheet]
/// (`lib/common/widgets/dialog_bottom_sheet/app_parchment_sheet.dart`).
abstract final class AppParchmentSheetKey {
  /// The full-bleed torn-parchment background image.
  static const parchment = ValueKey<String>(
    'common.appParchmentSheet.parchment',
  );

  /// The scrollable region hosting [AppParchmentSheet.child].
  static const scrollable = ValueKey<String>(
    'common.appParchmentSheet.scrollable',
  );

  /// The tappable close button, top-right, above the torn edge.
  static const closeButton = ValueKey<String>(
    'common.appParchmentSheet.closeButton',
  );
}
