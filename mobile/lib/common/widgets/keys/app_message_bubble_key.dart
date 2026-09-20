import 'package:flutter/foundation.dart';

/// Test keys for [AppMessageBubble]
/// (`lib/common/widgets/message_bubble/app_message_bubble.dart`).
abstract final class AppMessageBubbleKey {
  /// The bubble surface (fill, border, radius) wrapping the message content.
  static const bubble = ValueKey<String>('common.appMessageBubble.bubble');

  /// The optional timestamp caption rendered outside the bubble.
  static const timestamp = ValueKey<String>(
    'common.appMessageBubble.timestamp',
  );
}
