import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_parchment_sheet.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/transit/entities/transit_aspect.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

/// Detail of the event or Drishti aspect tapped on Home. Figma `1154:11364`
/// defines the parchment/close shell only; the main content comes from the
/// partner's Markdown description rather than from a Figma text layout.
class TransitDetailBottomSheet extends StatelessWidget {
  const TransitDetailBottomSheet({
    required this.title,
    required this.timing,
    required this.onClose,
    this.event,
    this.aspect,
    super.key,
  }) : assert(
         (event == null) != (aspect == null),
         'Supply exactly one transit event or aspect',
       );

  final TransitEvent? event;
  final TransitAspect? aspect;
  final String title;
  final String timing;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final body = context.textTheme.body;
    final transitEvent = event;
    final transitAspect = aspect;
    final description = transitEvent?.description ?? transitAspect?.description;
    final descriptionStyle = body.text4Intrinsic.copyWith(
      color: colors.text.darkBlue.primary,
    );

    return FractionallySizedBox(
      key: HomeKey.transitDetailSheet,
      widthFactor: 1,
      heightFactor: 0.9,
      child: AppParchmentSheet(
        onClose: () => context.pop(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //* Transit Heading Section: identify the selected Home row.
            Text(
              title,
              key: HomeKey.transitDetailTitle,
              style: body.text1.semibold.copyWith(
                color: colors.text.darkBlue.primary,
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              timing,
              key: HomeKey.transitDetailTiming,
              style: body.text5Intrinsic.copyWith(color: colors.text.muted),
            ),
            SizedBox(height: AppSpacing.xl),
            if (description != null && description.trim().isNotEmpty)
              LifelightMarkdown(
                description,
                key: HomeKey.transitDetailDescription,
                style: descriptionStyle,
                styleSheet: LifelightMarkdownStyleSheet(
                  blockSpacing: AppSpacing.md,
                  strongStyle: body.text4Intrinsic.semibold.copyWith(
                    color: colors.text.darkBlue.primary,
                  ),
                  emphasisStyle: descriptionStyle.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                  heading: HeadingStyle(
                    textStyle: body.text3.semibold.copyWith(
                      color: colors.text.darkBlue.primary,
                    ),
                    showDivider: false,
                  ),
                  list: ListStyle(
                    bulletColor: colors.text.darkBlue.primary,
                    markerTextStyle: descriptionStyle,
                    indent: AppSpacing.lg,
                    gapAfterMarker: AppSpacing.sm,
                  ),
                  blockQuote: BlockQuoteStyle(
                    barColor: colors.border.secondary,
                    barWidth: 2.w,
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    textStyle: descriptionStyle.copyWith(
                      color: colors.text.secondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  link: LinkStyle(
                    color: colors.text.darkBlue.primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
