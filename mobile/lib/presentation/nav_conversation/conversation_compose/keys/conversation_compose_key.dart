import 'package:flutter/foundation.dart';

/// Stable widget keys for the Conversation compose presentation components.
abstract final class ConversationComposeKey {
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
  static const sendLoading = ValueKey<String>(
    'conversationCompose.sendLoading',
  );

  static const sendAction = ValueKey<String>('conversationCompose.sendAction');

  /// The visible circular surface inside the send action's tap target.
  static const sendSurface = ValueKey<String>(
    'conversationCompose.sendSurface',
  );

  /// The localized empty-state description.
  static const description = ValueKey<String>(
    'conversationCompose.description',
  );

  /// The "Asking the Priest" header holding a quoted passage above the
  /// field, its label and quote, and the action that drops the quote.
  static const quoteHeader = ValueKey<String>(
    'conversationCompose.quoteHeader',
  );
  static const quoteLabel = ValueKey<String>('conversationCompose.quoteLabel');
  static const quoteText = ValueKey<String>('conversationCompose.quoteText');
  static const quoteDismiss = ValueKey<String>(
    'conversationCompose.quoteDismiss',
  );
}
