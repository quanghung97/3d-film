import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';

/// New-conversation suggestions from Figma frame `2174:24097`.
///
/// The topic strip is descriptive; the design supplies one fixed question set,
/// not per-topic variants or a remote recommendation contract.
class ConversationSuggestedQuestions extends StatelessWidget {
  const ConversationSuggestedQuestions({
    required this.onQuestionSelected,
    this.scrollable = true,
    super.key,
  });

  final ValueChanged<String>? onQuestionSelected;

  /// False when the owning inbox already supplies its refresh scrollable.
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final questions = [
      ('communication', l10n.conversationSuggestionCommunication, 4.0),
      ('travel', l10n.conversationSuggestionTravel, 11.0),
      ('relationship', l10n.conversationSuggestionRelationship, 2.0),
      ('activity', l10n.conversationSuggestionActivity, 2.0),
      ('focus', l10n.conversationSuggestionFocus, 2.0),
    ];
    final topics = [
      ('general', l10n.conversationSuggestionTopicGeneral),
      ('self', l10n.conversationSuggestionTopicSelf),
      ('love', l10n.conversationSuggestionTopicLove),
      ('social', l10n.conversationSuggestionTopicSocial),
      ('work', l10n.conversationSuggestionTopicWork),
    ];
    final body = context.textTheme.body;
    final white = context.appColors.text.base.white;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        key: ConversationComposeKey.content,
        constraints: const BoxConstraints(maxWidth: 600),
        child: _scrollContent(
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //* Question Topics Section: Show the design's fixed topic labels.
                Wrap(
                  spacing: 16,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final topic in topics) ...[
                      Text(
                        topic.$2,
                        key: ConversationComposeKey.topic(topic.$1),
                        style: body.text4Intrinsic.copyWith(
                          color: white,
                          decorationColor: white,
                          decoration: topic.$1 == 'general'
                              ? TextDecoration.underline
                              : TextDecoration.none,
                        ),
                      ),
                      if (topic.$1 != 'work')
                        Assets.icons.conversationCategorySeparator.svg(
                          width: 3,
                          height: 3,
                        ),
                    ],
                  ],
                ),
                const SizedBox(height: 24),
                //* Suggested Questions Section: Send the selected question to chat.
                for (final question in questions) ...[
                  _SuggestedQuestion(
                    id: question.$1,
                    question: question.$2,
                    gap: question.$3,
                    onSelected: onQuestionSelected,
                  ),
                  if (question.$1 != 'focus') const SizedBox(height: 4),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _scrollContent(Widget child) => scrollable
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
    required this.gap,
    required this.onSelected,
  });

  final String id;
  final String question;
  final double gap;
  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return TextButton(
      key: ConversationComposeKey.suggestion(id),
      onPressed: onSelected == null ? null : () => onSelected!(question),
      style: TextButton.styleFrom(
        foregroundColor: colors.text.base.white,
        padding: const EdgeInsets.symmetric(vertical: 10),
        minimumSize: const Size(48, 40),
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
          SizedBox(width: gap),
          Assets.icons.conversationSuggestionArrow.svg(
            width: 16,
            height: 16,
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
