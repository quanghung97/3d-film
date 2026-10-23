import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_bar_wrapper.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/widgets/conversation_suggested_questions.dart';

/// Full-screen suggestions from Figma 2830:23646, without a composer.
class ConversationQuestionsPage extends StatefulWidget {
  const ConversationQuestionsPage({
    required this.onQuestionSelected,
    required this.onBack,
    super.key,
  });

  final FutureOr<void> Function(String) onQuestionSelected;
  final VoidCallback onBack;

  @override
  State<ConversationQuestionsPage> createState() =>
      _ConversationQuestionsPageState();
}

class _ConversationQuestionsPageState extends State<ConversationQuestionsPage> {
  bool _openingQuestion = false;

  Future<void> _selectQuestion(String question) async {
    if (_openingQuestion) return;
    _openingQuestion = true;
    try {
      await widget.onQuestionSelected(question);
    } finally {
      _openingQuestion = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      key: ConversationComposeKey.questionsScreen,
      backgroundColor: context.appColors.bg.scaffold,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Assets.images.conversationBackground.image(
            key: ConversationComposeKey.questionsBackground,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
          SafeArea(
            child: Column(
              children: [
                //* Questions Header Section: Back and localized title, without quota.
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: context.w(20)),
                  child: AppBarWrapper(
                    title: l10n.conversationQuestionsTitle,
                    titleStyle: context.textTheme.body.text2Intrinsic.medium,
                    padding: EdgeInsets.symmetric(vertical: context.h(16)),
                    onBack: widget.onBack,
                    backButtonKey: ConversationComposeKey.questionsBack,
                  ),
                ),
                //* Suggested Questions Section: Reuse the existing topics and choices.
                Expanded(
                  child: ConversationSuggestedQuestions(
                    onQuestionSelected: _selectQuestion,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
