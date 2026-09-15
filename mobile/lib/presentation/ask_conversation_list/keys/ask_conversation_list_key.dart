import 'package:flutter/foundation.dart';

abstract final class AskConversationListKey {
  static const screen = ValueKey<String>('askConversationList.screen');
  static const shimmer = ValueKey<String>('askConversationList.shimmer');
  static const emptyMessage = ValueKey<String>(
    'askConversationList.emptyMessage',
  );
  static const errorMessage = ValueKey<String>(
    'askConversationList.errorMessage',
  );
  static const composeButton = ValueKey<String>(
    'askConversationList.composeButton',
  );
  static const scrollable = ValueKey<String>('askConversationList.scrollable');
  static const loadMoreIndicator = ValueKey<String>(
    'askConversationList.loadMoreIndicator',
  );

  static ValueKey<String> turnItem(String turnId) =>
      ValueKey<String>('askConversationList.turnItem.$turnId');

  static ValueKey<String> sealedTurnItem(String turnId) =>
      ValueKey<String>('askConversationList.sealedTurnItem.$turnId');

  static ValueKey<String> openedTurnItem(String turnId) =>
      ValueKey<String>('askConversationList.openedTurnItem.$turnId');

  static ValueKey<String> answerPreview(String turnId) =>
      ValueKey<String>('askConversationList.answerPreview.$turnId');

  static ValueKey<String> dateGroup(DateTime date) => ValueKey<String>(
    'askConversationList.dateGroup.${date.year}-${date.month}-${date.day}',
  );
}
