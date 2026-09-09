import 'package:flutter/foundation.dart';

/// Test keys for [AppLoading] (`lib/common/widgets/loading/app_loading.dart`).
abstract final class AppLoadingKey {
  /// The debug-only action that dismisses the loading dialog.
  static const hideButton = ValueKey<String>('common.appLoading.hideButton');
}
