import 'package:lifelight/l10n/app_localizations.dart';

enum ConversationWaitingPhase {
  general(6),
  chart(8),
  answer(6);

  const ConversationWaitingPhase(this.messageCount);

  final int messageCount;

  static ConversationWaitingPhase at(Duration elapsed) {
    if (elapsed < const Duration(seconds: 8)) return general;
    if (elapsed < const Duration(seconds: 20)) return chart;
    return answer;
  }

  List<String> messages(AppLocalizations l10n) => switch (this) {
    general => [
      l10n.conversationWaitingReviewingShared,
      l10n.conversationWaitingUnderstandingInterest,
      l10n.conversationWaitingConnectingInformation,
      l10n.conversationWaitingConsideringPerspectives,
      l10n.conversationWaitingGatheringHighlights,
      l10n.conversationWaitingPreparingAnswer,
    ],
    chart => [
      l10n.conversationWaitingReadingChart,
      l10n.conversationWaitingQuestionInChart,
      l10n.conversationWaitingConnectingChartElements,
      l10n.conversationWaitingFindingChartConnections,
      l10n.conversationWaitingExploringChartThemes,
      l10n.conversationWaitingChartAndInterest,
      l10n.conversationWaitingChartPerspectives,
      l10n.conversationWaitingChartConsiderations,
    ],
    answer => [
      l10n.conversationWaitingDistillingUseful,
      l10n.conversationWaitingConnectingContext,
      l10n.conversationWaitingClearExplanation,
      l10n.conversationWaitingSummarizingGuidance,
      l10n.conversationWaitingConsideringSuggestions,
      l10n.conversationWaitingOrganizingAnswer,
    ],
  };
}
