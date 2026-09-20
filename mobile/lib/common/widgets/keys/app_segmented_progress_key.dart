import 'package:flutter/foundation.dart';

/// Test keys for [AppSegmentedProgress]
/// (`lib/common/widgets/progress/app_segmented_progress.dart`).
abstract final class AppSegmentedProgressKey {
  /// One segment bar, addressed by its stable 0-based position.
  static ValueKey<String> segment(int index) =>
      ValueKey<String>('common.appSegmentedProgress.segment.$index');
}
