import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/progress/app_segmented_progress.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';

/// Heading and saved progress for the numbered onboarding forms.
class OnboardingStepHeader extends StatelessWidget {
  const OnboardingStepHeader({
    required this.step,
    required this.totalSteps,
    required this.title,
    this.localizations,
    this.titleWidget,
    this.completedSegments,
    this.onSegmentTap,
    this.showTitle = true,
    super.key,
  });

  final int step;
  final int totalSteps;
  final String title;
  final AppLocalizations? localizations;
  final Widget? titleWidget;
  final Set<int>? completedSegments;
  final ValueChanged<int>? onSegmentTap;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final l10n = localizations ?? AppLocalizations.of(context)!;
    final body = context.textTheme.body;
    final color = context.appColors.text.onOverlaySecondary;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.w(24),
        vertical: context.h(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.onboardingAstrologyAlignment,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body.text4Mono.copyWith(color: color),
                ),
              ),
              SizedBox(width: context.w(8)),
              Expanded(
                child: Text(
                  l10n.onboardingStepOneOfEight(step, totalSteps),
                  key: OnboardingKey.stepLabel,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body.text5Mono.copyWith(color: color),
                ),
              ),
            ],
          ),
          SizedBox(
            height: context.h(12),
            child: AppSegmentedProgress(
              total: totalSteps,
              current: step,
              completedSegments: completedSegments,
              onSegmentTap: onSegmentTap,
              monochrome: true,
            ),
          ),
          if (showTitle) ...[
            SizedBox(height: context.h(16)),
            titleWidget ??
                Text(
                  title,
                  key: OnboardingKey.title,
                  style: body.text2Intrinsic.copyWith(
                    color: context.appColors.text.onOverlay,
                  ),
                ),
          ],
        ],
      ),
    );
  }
}
