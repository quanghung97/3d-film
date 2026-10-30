import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_ask/widgets/conversation_ask_history_action.dart';
import 'package:astara/presentation/nav_conversation/conversation_ask/widgets/conversation_ask_intro.dart';
import 'package:astara/presentation/nav_conversation/conversation_ask/widgets/conversation_ask_question_card.dart';
import 'package:astara/presentation/nav_conversation/conversation_ask/widgets/conversation_ask_quota.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';

/// Ask tab content. Home owns its background, top safe area and navigation.
class ConversationAskPage extends StatefulWidget {
  const ConversationAskPage({
    required this.hasUnreadReply,
    required this.canAsk,
    required this.permissionGate,
    required this.onQuestionSubmitted,
    required this.onHistory,
    required this.onSuggestions,
    super.key,
  });

  final bool hasUnreadReply;
  final bool canAsk;
  final Widget permissionGate;

  /// Returns whether the question was accepted; only then is the draft cleared.
  final bool Function(String question) onQuestionSubmitted;
  final VoidCallback onHistory;
  final VoidCallback onSuggestions;

  @override
  State<ConversationAskPage> createState() => _ConversationAskPageState();
}

class _ConversationAskPageState extends State<ConversationAskPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Column(
      key: ConversationComposeKey.askScreen,
      children: [
        //* History Action Section: Always accessible, including permission denial.
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.w(24),
              vertical: context.h(12),
            ),
            child: ConversationAskHistoryAction(
              hasUnreadReply: widget.hasUnreadReply,
              onPressed: () {
                FocusScope.of(context).unfocus();
                widget.onHistory();
              },
            ),
          ),
        ),
        Expanded(
          child: widget.canAsk
              ? LayoutBuilder(
                  builder: (context, constraints) {
                    final topGap = keyboardVisible
                        ? context.h(16)
                        : math.min(
                            context.h(120),
                            constraints.maxHeight * 0.25,
                          );
                    return SingleChildScrollView(
                      key: ConversationComposeKey.askContent,
                      padding: EdgeInsets.fromLTRB(
                        context.w(16),
                        topGap,
                        context.w(16),
                        context.h(24),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: context.r(600)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              //* Ask Introduction Section: Chart-grounded guidance copy.
                              const ConversationAskIntro(),
                              SizedBox(height: context.h(40)),
                              //* Question Card Section: Multiline input with a bottom-right send.
                              ConversationAskQuestionCard(
                                controller: _controller,
                                canAsk: widget.canAsk,
                                onSubmitted: (question) {
                                  if (question.trim().isEmpty) return;
                                  FocusScope.of(context).unfocus();
                                  if (widget.onQuestionSubmitted(question)) {
                                    _controller.clear();
                                  }
                                },
                              ),
                              const ConversationAskQuota(),
                              _suggestions(context, l10n),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                )
              : Column(
                  children: [
                    Expanded(child: widget.permissionGate),
                    _suggestions(context, l10n),
                    SizedBox(height: context.h(24)),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _suggestions(BuildContext context, AppLocalizations l10n) {
    //* Suggestions Link Section: Opens the existing localized question choices.
    return TextButton(
      key: ConversationComposeKey.askSuggestions,
      onPressed: widget.onSuggestions,
      style: TextButton.styleFrom(
        foregroundColor: context.appColors.text.base.white,
        minimumSize: const Size(0, kMinInteractiveDimension),
        padding: EdgeInsets.symmetric(vertical: context.h(8)),
      ),
      child: Text(
        l10n.conversationAskSuggestions,
        textAlign: TextAlign.center,
        style: context.textTheme.body.text4Normal140.fontNormal.copyWith(
          color: context.appColors.text.base.white,
          decoration: TextDecoration.underline,
          decorationColor: context.appColors.text.base.white,
        ),
      ),
    );
  }
}
