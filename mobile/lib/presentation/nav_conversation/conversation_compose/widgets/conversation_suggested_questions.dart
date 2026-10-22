import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/conversation_suggestion_topic.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';

/// Localized new-conversation questions grouped by topic.
class ConversationSuggestedQuestions extends StatefulWidget {
  const ConversationSuggestedQuestions({
    required this.onQuestionSelected,
    this.scrollPhysics = const ClampingScrollPhysics(),
    this.scrollableKey = ConversationComposeKey.suggestionsScrollable,
    super.key,
  });

  final ValueChanged<String>? onQuestionSelected;

  final ScrollPhysics scrollPhysics;
  final Key scrollableKey;

  @override
  State<ConversationSuggestedQuestions> createState() =>
      _ConversationSuggestedQuestionsState();
}

class _ConversationSuggestedQuestionsState
    extends State<ConversationSuggestedQuestions> {
  ConversationSuggestionTopic _topic = ConversationSuggestionTopic.general;
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final questions = _topic.questions(l10n);
    final body = context.textTheme.body;
    final white = context.appColors.text.base.white;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        key: ConversationComposeKey.content,
        constraints: const BoxConstraints(maxWidth: 600),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            //* Categories Section: Keep centered topic actions above the scroll area.
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              child: Row(
                key: ConversationComposeKey.topics,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final topic in ConversationSuggestionTopic.values) ...[
                    Flexible(
                      child: TextButton(
                        key: ConversationComposeKey.topic(topic.name),
                        style: TextButton.styleFrom(
                          foregroundColor: white,
                          padding: EdgeInsets.zero,
                          minimumSize: Size(0, context.r(48)),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () {
                          setState(() => _topic = topic);
                          _scrollController.jumpTo(0);
                        },
                        child: Semantics(
                          selected: topic == _topic,
                          child: Text(
                            topic.label(l10n),
                            key: ConversationComposeKey.topicText(topic.name),
                            textAlign: TextAlign.center,
                            style: body.text4Intrinsic.copyWith(
                              color: white,
                              decorationColor: white,
                              decoration: topic == _topic
                                  ? TextDecoration.underline
                                  : TextDecoration.none,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (topic != ConversationSuggestionTopic.work)
                      Assets.icons.conversationCategorySeparator.svg(
                        key: ConversationComposeKey.topicSeparator(topic.name),
                        width: context.r(3),
                        height: context.r(3),
                      ),
                  ],
                ],
              ),
            ),
            //* Questions Section: Scroll and refresh only the suggested questions.
            Expanded(
              child: _scrollContent(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final question in questions) ...[
                      _SuggestedQuestion(
                        id: question.$1,
                        question: question.$2,
                        onSelected: widget.onQuestionSelected,
                      ),
                      if (question != questions.last)
                        SizedBox(height: AppSpacing.xs),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scrollContent(Widget child) {
    return SingleChildScrollView(
      key: widget.scrollableKey,
      controller: _scrollController,
      physics: widget.scrollPhysics,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: child,
    );
  }
}

class _SuggestedQuestion extends StatelessWidget {
  const _SuggestedQuestion({
    required this.id,
    required this.question,
    required this.onSelected,
  });

  final String id;
  final String question;
  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return TextButton(
      key: ConversationComposeKey.suggestion(id),
      onPressed: onSelected == null ? null : () => onSelected!(question),
      style: TextButton.styleFrom(
        foregroundColor: colors.text.base.white,
        padding: EdgeInsets.symmetric(vertical: 10.r),
        minimumSize: Size(48.r, 40.r),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        alignment: Alignment.centerLeft,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: Container(
              key: ConversationComposeKey.suggestionUnderline(id),
              padding: EdgeInsets.only(bottom: context.h(2)),
              decoration: BoxDecoration(
                border: Border(
                  // Intentional one-logical-pixel underline, independent of font.
                  bottom: BorderSide(color: colors.text.base.white),
                ),
              ),
              child: Text(
                question,
                key: ConversationComposeKey.suggestionText(id),
                textWidthBasis: TextWidthBasis.longestLine,
                style: context.textTheme.body.text4Normal140.fontNormal
                    .copyWith(
                      color: colors.text.base.white,
                      decoration: TextDecoration.none,
                    ),
              ),
            ),
          ),
          SizedBox(width: AppSpacing.xs),
          Assets.icons.conversationSuggestionArrow.svg(
            width: 16.r,
            height: 16.r,
            colorFilter: ColorFilter.mode(
              colors.text.base.white,
              BlendMode.srcIn,
            ),
          ),
        ],
      ),
    );
  }
}
