import 'package:flutter/foundation.dart';

/// Stable selectors for the Conversation detail presentation components.
abstract final class ConversationDetailKey {
  /// Route-level detail screen.
  static const screen = ValueKey<String>('conversationDetail.screen');

  static const filmGuide = ValueKey<String>('conversationDetail.filmGuide');
  static const filmGuideMore = ValueKey<String>(
    'conversationDetail.filmGuideMore',
  );

  /// Chronological message viewport.
  static const scrollable = ValueKey<String>('conversationDetail.scrollable');

  /// Full-page detail load error surface.
  static const loadError = ValueKey<String>('conversationDetail.loadError');

  /// Retry action for a full-page load error.
  static const loadErrorRetry = ValueKey<String>(
    'conversationDetail.loadErrorRetry',
  );

  /// Non-blocking connection/cache banner.
  static const connectionBanner = ValueKey<String>(
    'conversationDetail.connectionBanner',
  );
  static const connectionBannerText = ValueKey<String>(
    'conversationDetail.connectionBannerText',
  );

  /// Older-page progress or retry surface.
  static const olderPageIndicator = ValueKey<String>(
    'conversationDetail.olderPageIndicator',
  );

  /// Retry action inside the older-page indicator.
  static const olderPageRetry = ValueKey<String>(
    'conversationDetail.olderPageRetry',
  );

  /// Action that restores the newest transcript position.
  static const jumpToLatest = ValueKey<String>(
    'conversationDetail.jumpToLatest',
  );

  /// Temporary accepted user-message preview identity.
  static const acceptedSeed = ValueKey<String>(
    'conversationDetail.acceptedSeed',
  );

  /// Toast message shown when a follow-up send fails.
  static const sendFailureToast = ValueKey<String>(
    'conversationDetail.sendFailureToast',
  );

  /// Stable sender-label identity (e.g. "The Priest").
  static ValueKey<String> senderLabel(String messageId) =>
      ValueKey<String>('conversationDetail.senderLabel.$messageId');

  /// Stable message row identity.
  static ValueKey<String> messageRow(String messageId) =>
      ValueKey<String>('conversationDetail.messageRow.$messageId');

  /// Stable bubble identity.
  static ValueKey<String> messageBubble(String messageId) =>
      ValueKey<String>('conversationDetail.messageBubble.$messageId');

  /// Stable message content identity.
  /// The card of the Home transit a conversation was asked from, and its
  /// month, day, headline and one-line reading.
  static const transitCard = ValueKey<String>('conversationDetail.transitCard');
  static const transitCardMonth = ValueKey<String>(
    'conversationDetail.transitCardMonth',
  );
  static const transitCardDay = ValueKey<String>(
    'conversationDetail.transitCardDay',
  );
  static const transitCardTitle = ValueKey<String>(
    'conversationDetail.transitCardTitle',
  );
  static const transitCardDescription = ValueKey<String>(
    'conversationDetail.transitCardDescription',
  );

  /// The passage a user message quotes, and the control that folds it.
  static ValueKey<String> messageQuote(String messageId) =>
      ValueKey<String>('conversationDetail.messageQuote.$messageId');
  static ValueKey<String> messageQuoteToggle(String messageId) =>
      ValueKey<String>('conversationDetail.messageQuoteToggle.$messageId');

  static ValueKey<String> messageContent(String messageId) =>
      ValueKey<String>('conversationDetail.messageContent.$messageId');

  /// Stable message timestamp identity.
  static ValueKey<String> messageTimestamp(String messageId) =>
      ValueKey<String>('conversationDetail.messageTimestamp.$messageId');

  /// Delivery label for an optimistic user message.
  static ValueKey<String> pendingDeliveryStatus(String clientMessageId) =>
      ValueKey<String>(
        'conversationDetail.pendingDeliveryStatus.$clientMessageId',
      );

  /// Retry action for an optimistic user message that failed to send.
  static ValueKey<String> pendingRetry(String clientMessageId) =>
      ValueKey<String>('conversationDetail.pendingRetry.$clientMessageId');

  /// Dark failure surface for an assistant answer with no partial content.
  static ValueKey<String> assistantFailure(String messageId) =>
      ValueKey<String>('conversationDetail.assistantFailure.$messageId');

  /// Stable retry-action identity for an unanswered user message.
  static ValueKey<String> generationRetry(String userMessageId) =>
      ValueKey<String>('conversationDetail.generationRetry.$userMessageId');

  /// Stable failed/incomplete footer identity.
  static ValueKey<String> incompleteFooter(String messageId) =>
      ValueKey<String>('conversationDetail.incompleteFooter.$messageId');

  /// Centered foreground-location authorization gate.
  static const locationPermissionGate = ValueKey<String>(
    'conversationDetail.locationPermissionGate',
  );

  /// Explanation shown while sending is blocked by location permission.
  static const locationPermissionDescription = ValueKey<String>(
    'conversationDetail.locationPermissionDescription',
  );

  /// Action requesting access again or opening app settings.
  static const locationPermissionAction = ValueKey<String>(
    'conversationDetail.locationPermissionAction',
  );
}
