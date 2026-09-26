import 'package:flutter/foundation.dart';

/// Test keys for [AppStreamingMarkdown]
/// (`lib/common/widgets/markdown/app_streaming_markdown.dart`).
abstract final class AppStreamingMarkdownKey {
  /// The rendered markdown body, carrying the currently revealed text.
  static const body = ValueKey<String>('common.appStreamingMarkdown.body');

  /// The blinking caret shown while text is still being revealed.
  static const caret = ValueKey<String>('common.appStreamingMarkdown.caret');

  /// The status label shown beside the dots before any text has streamed in.
  static const waitingLabel = ValueKey<String>(
    'common.appStreamingMarkdown.waitingLabel',
  );

  /// Failure surface shown instead of the markdown body.
  static const error = ValueKey<String>('common.appStreamingMarkdown.error');

  /// Retry action inside the failure surface.
  static const errorRetry = ValueKey<String>(
    'common.appStreamingMarkdown.errorRetry',
  );
}
