import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/markdown/app_markdown.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/conversation/entities/conversation_transit.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

/// The Home transit a conversation was asked from (Figma `2174:28296`): its
/// date beside its headline and a one-line excerpt of its reading, on the
/// `bg-unactive` card with a `stroke-color-4` border.
class ConversationTransitCard extends StatelessWidget {
  const ConversationTransitCard({required this.transit, super.key});

  final ConversationTransit transit;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final body = context.textTheme.body;
    final textColors = colors.text.base;
    final occursAt = transit.occursAt.toLocal();
    final description = transit.description;
    final descriptionStyle = body.text5Intrinsic128.copyWith(
      color: textColors.whiteSecondary,
    );

    return Container(
      key: ConversationDetailKey.transitCard,
      padding: EdgeInsets.all(8.r),
      decoration: BoxDecoration(
        color: colors.bg.unactive,
        border: Border.all(color: colors.border.faint),
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Row(
        children: [
          // `Mar 12`: Lora 400/16 at 128%, the day line in 600.
          MergeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  occursAt.toShortMonthLabel(Localizations.localeOf(context)),
                  key: ConversationDetailKey.transitCardMonth,
                  style: body.text3Intrinsic.copyWith(
                    color: textColors.whiteSecondary,
                  ),
                ),
                Text(
                  occursAt.toDayLabel,
                  key: ConversationDetailKey.transitCardDay,
                  style: body.text3Intrinsic.semibold.copyWith(
                    color: textColors.white,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 16.r),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  transit.title,
                  key: ConversationDetailKey.transitCardTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body.text4Intrinsic.semibold.copyWith(
                    color: textColors.white,
                  ),
                ),
                if (description != null) ...[
                  SizedBox(height: 8.r),
                  AppMarkdown(
                    description,
                    rendererKey: ConversationDetailKey.transitCardDescription,
                    surface: AppMarkdownSurface.dark,
                    style: descriptionStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    styleSheet: LifelightMarkdownStyleSheet(
                      blockSpacing: 0,
                      strongStyle: descriptionStyle.bold,
                      emphasisStyle: descriptionStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
