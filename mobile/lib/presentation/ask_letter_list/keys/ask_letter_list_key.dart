import 'package:flutter/foundation.dart';

abstract final class AskLetterListKey {
  static const screen = ValueKey<String>('askLetterList.screen');
  static const shimmer = ValueKey<String>('askLetterList.shimmer');
  static const emptyMessage = ValueKey<String>('askLetterList.emptyMessage');
  static const errorMessage = ValueKey<String>('askLetterList.errorMessage');
  static const composeButton = ValueKey<String>('askLetterList.composeButton');
  static const scrollable = ValueKey<String>('askLetterList.scrollable');
  static const loadMoreIndicator = ValueKey<String>(
    'askLetterList.loadMoreIndicator',
  );

  static ValueKey<String> turnItem(String turnId) =>
      ValueKey<String>('askLetterList.turnItem.$turnId');

  static ValueKey<String> sealedTurnItem(String turnId) =>
      ValueKey<String>('askLetterList.sealedTurnItem.$turnId');

  static ValueKey<String> openedTurnItem(String turnId) =>
      ValueKey<String>('askLetterList.openedTurnItem.$turnId');

  static ValueKey<String> answerPreview(String turnId) =>
      ValueKey<String>('askLetterList.answerPreview.$turnId');

  static ValueKey<String> dateGroup(DateTime date) => ValueKey<String>(
    'askLetterList.dateGroup.${date.year}-${date.month}-${date.day}',
  );
}
