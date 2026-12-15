import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// The illustrated Ask landing content, shared by Sidebar Ask and Film drafts
/// (Figma 3208:7638).
class ConversationAskGuide extends StatelessWidget {
  const ConversationAskGuide({
    required this.onQuestionSelected,
    required this.onMoreQuestions,
    this.questionComposer,
    this.moreQuestionsKey = ConversationComposeKey.askSuggestions,
    super.key,
  });

  final ValueChanged<String>? onQuestionSelected;
  final VoidCallback onMoreQuestions;
  final Widget? questionComposer;
  final Key moreQuestionsKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final white = context.appColors.text.base.white;
    final typography = context.textTheme;
    final questionStyle = typography.body.text4Mono.copyWith(color: white);
    final questions = [
      ('guide.growthChapter', l10n.conversationSuggestionGeneralGrowthChapter),
      (
        'guide.repeatingPattern',
        l10n.conversationSuggestionGeneralRepeatingPattern,
      ),
      ('guide.roughPatch', l10n.conversationSuggestionGeneralRoughPatch),
    ];
    final buttonStyle = TextButton.styleFrom(
      padding: EdgeInsets.zero,
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    return LayoutBuilder(
      builder: (context, bounds) => SingleChildScrollView(
        key: ConversationComposeKey.askContent,
        padding: EdgeInsets.fromLTRB(
          context.w(16),
          (bounds.maxHeight * .15).clamp(0.0, context.h(84)),
          context.w(16),
          context.h(16),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.r(600)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                //* Guide Section: Illustrated title.
                const AssetGenImage(
                  'assets/images/conversation_guide.webp',
                ).image(
                  height: context.r(136),
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
                SizedBox(height: context.h(24)),
                Text(
                  l10n.conversationFilmGuide,
                  key: ConversationComposeKey.askTitle,
                  style: typography.title.filmPanel.copyWith(color: white),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: context.h(24)),
                //* Question Section: Edit a supplied question or choose a suggestion.
                if (questionComposer case final composer?) ...[
                  composer,
                  SizedBox(height: context.h(12)),
                ] else
                  for (final (id, question) in questions) ...[
                    TextButton(
                      key: ConversationComposeKey.suggestion(id),
                      onPressed: onQuestionSelected == null
                          ? null
                          : () => onQuestionSelected!(question),
                      style: buttonStyle.copyWith(
                        minimumSize: WidgetStatePropertyAll(
                          Size(
                            0,
                            context.h(id == 'guide.roughPatch' ? 25 : 52),
                          ),
                        ),
                      ),
                      child: Text(
                        question,
                        key: ConversationComposeKey.suggestionText(id),
                        textAlign: TextAlign.center,
                        style: questionStyle,
                      ),
                    ),
                    SizedBox(height: context.h(4)),
                  ],
                TextButton(
                  key: moreQuestionsKey,
                  onPressed: onMoreQuestions,
                  style: buttonStyle.copyWith(
                    minimumSize: WidgetStatePropertyAll(Size(0, context.h(25))),
                  ),
                  child: Text(
                    l10n.conversationFilmMoreQuestions,
                    style: typography.body.text5Mono.copyWith(
                      color: AppColors.lifeCycleStatusText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
