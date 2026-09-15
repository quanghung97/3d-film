import 'package:flutter/foundation.dart';

/// Stable selectors for the conversation-list presentation widgets.
abstract final class ConversationListKey {
  /// The empty-state visual root.
  static const emptyState = ValueKey<String>('conversationList.emptyState');

  /// The illustration shown when the conversation list has no entries.
  static const emptyIllustration = ValueKey<String>(
    'conversationList.emptyIllustration',
  );

  /// The empty-state title copy.
  static const emptyTitle = ValueKey<String>('conversationList.emptyTitle');

  /// The empty-state description copy.
  static const emptyDescription = ValueKey<String>(
    'conversationList.emptyDescription',
  );

  /// The actionable Start Asking button surface.
  static const startAskingButton = ValueKey<String>(
    'conversationList.startAskingButton',
  );
}
