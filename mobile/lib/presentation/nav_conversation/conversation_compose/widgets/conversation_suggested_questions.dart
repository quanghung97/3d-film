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
    this.scrollable = true,
    super.key,
  });

  final ValueChanged<String>? onQuestionSelected;

  /// False when the owning inbox already supplies its refresh scrollable.
  final bool scrollable;

  @override
  State<ConversationSuggestedQuestions> createState() =>
      _ConversationSuggestedQuestionsState();
}

class _ConversationSuggestedQuestionsState
    extends State<ConversationSuggestedQuestions> {
  ConversationSuggestionTopic _topic = ConversationSuggestionTopic.general;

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
        child: _scrollContent(
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  key: ConversationComposeKey.topics,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.md,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final topic in ConversationSuggestionTopic.values) ...[
                      TextButton(
                        key: ConversationComposeKey.topic(topic.name),
                        style: TextButton.styleFrom(
                          foregroundColor: white,
                          padding: EdgeInsets.zero,
                          minimumSize: Size.square(48.r),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => setState(() => _topic = topic),
                        child: Semantics(
                          selected: topic == _topic,
                          child: Text(
                            topic.label(l10n),
                            key: ConversationComposeKey.topicText(topic.name),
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
                      if (topic != ConversationSuggestionTopic.work)
                        Assets.icons.conversationCategorySeparator.svg(
                          width: 3.r,
                          height: 3.r,
                        ),
                    ],
                  ],
                ),
                SizedBox(height: AppSpacing.xl),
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
      ),
    );
  }

  Widget _scrollContent(Widget child) => widget.scrollable
      ? SingleChildScrollView(
          key: ConversationComposeKey.suggestionsScrollable,
          physics: const ClampingScrollPhysics(),
          child: child,
        )
      : child;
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
            child: Text(
              question,
              key: ConversationComposeKey.suggestionText(id),
              style: context.textTheme.body.text4Normal140.fontNormal.copyWith(
                color: colors.text.base.white,
                decorationColor: colors.text.base.white,
                decoration: TextDecoration.underline,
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
