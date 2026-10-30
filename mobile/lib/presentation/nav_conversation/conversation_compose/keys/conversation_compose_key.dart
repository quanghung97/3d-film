import 'package:flutter/foundation.dart';

/// Stable widget keys for the Conversation compose presentation components.
abstract final class ConversationComposeKey {
  static const askScreen = ValueKey<String>('conversationCompose.askScreen');
  static const askPaymentLoading = ValueKey<String>(
    'conversationCompose.askPaymentLoading',
  );
  static const askPaymentError = ValueKey<String>(
    'conversationCompose.askPaymentError',
  );
  static const askPaymentRetry = ValueKey<String>(
    'conversationCompose.askPaymentRetry',
  );
  static const askTitle = ValueKey<String>('conversationCompose.askTitle');
  static const askDescription = ValueKey<String>(
    'conversationCompose.askDescription',
  );
  static const askHistory = ValueKey<String>('conversationCompose.askHistory');
  static const askHistoryBadge = ValueKey<String>(
    'conversationCompose.askHistoryBadge',
  );
  static const askQuestionField = ValueKey<String>(
    'conversationCompose.askQuestionField',
  );
  static const askQuotaToast = ValueKey<String>(
    'conversationCompose.askQuotaToast',
  );
  static const askQuota = ValueKey<String>('conversationCompose.askQuota');
  static const askQuotaAction = ValueKey<String>(
    'conversationCompose.askQuotaAction',
  );
  static const askSend = ValueKey<String>('conversationCompose.askSend');
  static const askSuggestions = ValueKey<String>(
    'conversationCompose.askSuggestions',
  );
  static const askContent = ValueKey<String>('conversationCompose.askContent');
  static const askEvidence = ValueKey<String>(
    'conversationCompose.askEvidence',
  );
  static const questionsScreen = ValueKey<String>(
    'conversationCompose.questionsScreen',
  );
  static const questionsBack = ValueKey<String>(
    'conversationCompose.questionsBack',
  );
  static const questionsEvidence = ValueKey<String>(
    'conversationCompose.questionsEvidence',
  );

  static const questionsBackground = ValueKey<String>(
    'conversationCompose.questionsBackground',
  );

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

  /// The scrollable suggested-question region in a new conversation.
  static const suggestionsScrollable = ValueKey<String>(
    'conversationCompose.suggestionsScrollable',
  );

  /// Stable identity of a suggested question's action and localized text.
  static ValueKey<String> suggestion(String id) =>
      ValueKey<String>('conversationCompose.suggestion.$id');
  static ValueKey<String> suggestionText(String id) =>
      ValueKey<String>('conversationCompose.suggestionText.$id');

  /// The topic actions and localized labels above the suggested questions.
  static ValueKey<String> topic(String id) =>
      ValueKey<String>('conversationCompose.topic.$id');
  static ValueKey<String> topicText(String id) =>
      ValueKey<String>('conversationCompose.topicText.$id');
  static const topics = ValueKey<String>('conversationCompose.topics');
  static ValueKey<String> topicSeparator(String precedingTopic) =>
      ValueKey<String>('conversationCompose.topicSeparator.$precedingTopic');

  /// Controlled visual capture of the new-conversation screen.
  static const evidence = ValueKey<String>('conversationCompose.evidence');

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
