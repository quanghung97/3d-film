import 'package:flutter/foundation.dart';

/// Test keys for [AppSegmentedProgress]
/// (`lib/common/widgets/progress/app_segmented_progress.dart`).
abstract final class AppSegmentedProgressKey {
  /// The full-width progress track.
  static const progress = ValueKey<String>('common.appSegmentedProgress');

  /// One segment bar, addressed by its stable 0-based position.
  static ValueKey<String> segment(int index) =>
      ValueKey<String>('common.appSegmentedProgress.segment.$index');

  /// The colored bar inside a segment.
  static ValueKey<String> segmentVisual(int index) =>
      ValueKey<String>('common.appSegmentedProgress.segmentVisual.$index');
}
