import 'package:flutter/foundation.dart';

/// Test keys for [AppDebugLogButton]
/// (`lib/common/widgets/app_debug_log_button.dart`).
abstract final class AppDebugLogButtonKey {
  /// The draggable button that opens the Chucker network inspector.
  static const button = ValueKey<String>('common.appDebugLogButton.button');
}
