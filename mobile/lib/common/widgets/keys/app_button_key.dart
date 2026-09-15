import 'package:flutter/foundation.dart';

/// Test keys for [AppButton] (`lib/common/widgets/button/app_button.dart`).
abstract final class AppButtonKey {
  /// The tappable button surface.
  static const button = ValueKey<String>('common.appButton.button');

  /// The label text, for copy assertions.
  static const label = ValueKey<String>('common.appButton.label');

  /// The content inset applied around the label and optional icons.
  static const contentPadding = ValueKey<String>(
    'common.appButton.contentPadding',
  );
}
