import 'package:flutter/foundation.dart';

/// Stable selectors for the Ask reply reader and its user actions.
abstract final class AskReadReplyKey {
  static const screen = ValueKey<String>('askReadReply.screen');
  static const background = ValueKey<String>('askReadReply.background');
  static const backgroundGlowOne = ValueKey<String>(
    'askReadReply.backgroundGlowOne',
  );
  static const backgroundGlowTwo = ValueKey<String>(
    'askReadReply.backgroundGlowTwo',
  );
  static const inquiryCard = ValueKey<String>('askReadReply.inquiryCard');
  static const question = ValueKey<String>('askReadReply.question');
  static const replyCard = ValueKey<String>('askReadReply.replyCard');
  static const replyTextScrollable = ValueKey<String>(
    'askReadReply.replyTextScrollable',
  );
  static const answer = ValueKey<String>('askReadReply.answer');
  static const reportButton = ValueKey<String>('askReadReply.reportButton');
  static const shareButton = ValueKey<String>('askReadReply.shareButton');
  static const loading = ValueKey<String>('askReadReply.loading');
  static const errorMessage = ValueKey<String>('askReadReply.errorMessage');
  static const contentColumn = ValueKey<String>('askReadReply.contentColumn');
  static const scrollable = ValueKey<String>('askReadReply.scrollable');
}
