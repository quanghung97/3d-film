import 'package:flutter/foundation.dart';

/// Test keys for [AppDialogBg] (`lib/common/widgets/app_dialog_bg.dart`).
abstract final class AppDialogBgKey {
  /// The complete resizable frame surface.
  static const surface = ValueKey<String>('common.appDialogBg.surface');

  /// The rendered SVG frame.
  static const frame = ValueKey<String>('common.appDialogBg.frame');

  /// The fixed-height top slice of the resizable frame.
  static const topSlice = ValueKey<String>('common.appDialogBg.topSlice');

  /// The stretchable middle slice of the resizable frame.
  static const middleSlice = ValueKey<String>('common.appDialogBg.middleSlice');

  /// The fixed-height bottom slice of the resizable frame.
  static const bottomSlice = ValueKey<String>('common.appDialogBg.bottomSlice');
}
