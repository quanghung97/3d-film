import 'package:astara/app/router/routes.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/conversation_suggestion_topic.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';

/// Empty Film draft layout, Figma 3208:7638. The route owns sending.
class ConversationFilmGuide extends StatelessWidget {
  const ConversationFilmGuide({required this.onQuestionSelected, super.key});

  final ValueChanged<String>? onQuestionSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;
    return LayoutBuilder(
      builder: (context, bounds) => SingleChildScrollView(
        key: ConversationDetailKey.filmGuide,
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          (bounds.maxHeight * .15).clamp(0.0, context.h(84)),
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Column(
          children: [
            const AssetGenImage('assets/images/conversation_guide.webp').image(
              width: context.r(136),
              height: context.r(136),
              excludeFromSemantics: true,
            ),
            SizedBox(height: AppSpacing.xl),
            Text(
              l10n.conversationFilmGuide,
              style: context.textTheme.title.filmPanel.copyWith(
                color: colors.text.base.white,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSpacing.lg),
            for (final (id, question)
                in ConversationSuggestionTopic.general.questions(l10n).take(3))
              TextButton(
                key: ConversationComposeKey.suggestion(id),
                onPressed: onQuestionSelected == null
                    ? null
                    : () => onQuestionSelected!(question),
                style: TextButton.styleFrom(
                  foregroundColor: colors.text.base.white,
                  minimumSize: Size.fromHeight(context.h(44)),
                ),
                child: Text(
                  question,
                  textAlign: TextAlign.center,
                  style: body.text4Mono,
                ),
              ),
            TextButton(
              key: ConversationDetailKey.filmGuideMore,
              onPressed: () => context.push<void>(Routes.conversationQuestions),
              child: Text(
                l10n.conversationFilmMoreQuestions,
                style: body.text5Mono.copyWith(
                  color: AppColors.lifeCycleStatusText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
