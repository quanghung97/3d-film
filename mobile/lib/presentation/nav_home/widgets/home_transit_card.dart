import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/app_dialog_bg.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';

/// One transit row on Home (Figma `847:8514` → `Frame 20`/`21`/`22`).
///
/// The parchment frame with its notched corners is the shared `CardBg`
/// component, so it ships as [AppCardBg] behind the copy rather than being
/// rebuilt with [BoxDecoration].
class HomeTransitCard extends StatelessWidget {
  const HomeTransitCard({
    required this.cardKey,
    required this.titleKey,
    required this.subtitleKey,
    required this.timingKey,
    required this.title,
    required this.subtitle,
    required this.timing,
    this.onTap,
    super.key,
  });

  /// Key for the card itself. Supplied by the owning feature rather than
  /// derived here, so the same card serves both event and aspect rows.
  final ValueKey<String> cardKey;

  /// Key for the headline text.
  final ValueKey<String> titleKey;

  /// Key for the interpretation/positions line.
  final ValueKey<String> subtitleKey;

  /// Key for the trailing time.
  final ValueKey<String> timingKey;

  /// The transit headline, e.g. "Moon in Rohini".
  final String title;

  /// The interpretation line under the headline.
  final String subtitle;

  /// The event occurrence time, localized for the device.
  final String timing;

  /// Opens the detail for this event/aspect when provided.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    ScreenUtilPlus.of(context);
    final colors = context.appColors;
    final body = context.textTheme.body;

    return InkWell(
      key: cardKey,
      onTap: onTap,
      child: Stack(
        children: [
          const Positioned.fill(child: AppCardBg()),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: 20.h,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final timingMetrics = TextPainter(
                  text: TextSpan(text: timing, style: body.text5),
                  textDirection: Directionality.of(context),
                  textScaler: MediaQuery.textScalerOf(context),
                )..layout();
                // Measure actual localized copy instead of scaling a viewport
                // breakpoint alongside the viewport itself.
                final stacked = timingMetrics.width > 70.w;
                timingMetrics.dispose();
                final heading = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      key: titleKey,
                      style: body.text3.semibold.copyWith(
                        color: colors.text.onPrimary,
                      ),
                      softWrap: true,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      key: subtitleKey,
                      style: body.text4.copyWith(color: colors.text.muted),
                      softWrap: true,
                    ),
                  ],
                );
                final time = Text(
                  timing,
                  key: timingKey,
                  style: body.text5.copyWith(color: colors.text.muted),
                  textAlign: stacked ? TextAlign.left : TextAlign.right,
                  softWrap: true,
                );
                return stacked
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          heading,
                          SizedBox(height: AppSpacing.sm),
                          time,
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(child: heading),
                          SizedBox(width: AppSpacing.md),
                          ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: 70.w),
                            child: time,
                          ),
                        ],
                      );
              },
            ),
          ),
        ],
      ),
    );
  }
}
