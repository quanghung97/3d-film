import 'package:flutter/foundation.dart';

/// Stable selectors for the conversation-list presentation widgets.
abstract final class ConversationListKey {
  static const backButton = ValueKey<String>('conversationList.backButton');
  static const header = ValueKey<String>('conversationList.header');

  /// The route-level conversation list screen.
  static const screen = ValueKey<String>('conversationList.screen');

  /// The header action that opens the conversation composer.
  static const composeButton = ValueKey<String>(
    'conversationList.composeButton',
  );

  /// The paper-plane artwork inside the compose action.
  static const composeIcon = ValueKey<String>('conversationList.composeIcon');

  /// The scrollable list used for refresh and cursor pagination.
  static const scrollable = ValueKey<String>('conversationList.scrollable');

  /// The indicator displayed while loading an additional cursor page.
  static const loadMoreIndicator = ValueKey<String>(
    'conversationList.loadMoreIndicator',
  );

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

  /// Legacy action key retained to assert History does not render this button.
  static const startAskingButton = ValueKey<String>(
    'conversationList.startAskingButton',
  );

  /// The error-state visual root.
  static const errorState = ValueKey<String>('conversationList.errorState');

  /// The error-state title copy.
  static const errorTitle = ValueKey<String>('conversationList.errorTitle');

  /// The error-state description copy.
  static const errorDescription = ValueKey<String>(
    'conversationList.errorDescription',
  );

  /// The actionable retry button surface.
  static const retryButton = ValueKey<String>('conversationList.retryButton');

  /// A stable summary row keyed by the backend conversation id.
  static ValueKey<String> conversationItem(String conversationId) =>
      ValueKey<String>('conversationList.conversationItem.$conversationId');

  /// The opened conversation item inside the list.
  static ValueKey<String> openedItem(String conversationId) =>
      ValueKey<String>('conversationList.opened.$conversationId');

  /// The sealed-letter action for a Conversation with an unread reply.
  static ValueKey<String> unreadConversation(String conversationId) =>
      ValueKey<String>('conversationList.unread.$conversationId');

  static ValueKey<String> envelope(String id) =>
      ValueKey<String>('conversationList.envelope.$id');

  /// The latest-message preview inside a summary row.
  static ValueKey<String> conversationPreview(String conversationId) =>
      ValueKey<String>('conversationList.conversationPreview.$conversationId');

  /// The local time shown beside a conversation preview.
  static ValueKey<String> conversationTime(String conversationId) =>
      ValueKey<String>('conversationList.conversationTime.$conversationId');

  /// Date group heading keyed by the local date.
  static ValueKey<String> dateGroup(DateTime date) =>
      ValueKey<String>('conversationList.dateGroup.${date.toIso8601String()}');
}
