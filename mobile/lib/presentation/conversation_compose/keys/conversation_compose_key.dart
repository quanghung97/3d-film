import 'package:flutter/foundation.dart';

/// Stable widget keys for the Conversation compose presentation components.
abstract final class ConversationComposeKey {
  /// The route-level conversation composer screen.
  static const screen = ValueKey<String>('conversationCompose.screen');

  /// The Figma-sized bottom input bar.
  static const inputBar = ValueKey<String>('conversationCompose.inputBar');

  /// The screen-independent empty-state content region.
  static const content = ValueKey<String>('conversationCompose.content');

  /// The editable question field in the compose bar.
  static const questionField = ValueKey<String>(
    'conversationCompose.questionField',
  );

  /// The action that submits the current question.
  /// The spinner shown in place of the send icon while the composer is busy.
  static const sendLoading = ValueKey<String>('conversationCompose.sendLoading');

  static const sendAction = ValueKey<String>('conversationCompose.sendAction');

  /// The localized empty-state description.
  static const description = ValueKey<String>(
    'conversationCompose.description',
  );
}
