import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';

class OnboardingProfileHeader extends StatelessWidget {
  const OnboardingProfileHeader({
    required this.step,
    required this.totalSteps,
    required this.title,
    super.key,
  });

  final int step;
  final int totalSteps;
  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = AppTypography.of(context);
    final progress = step / totalSteps;

    return SizedBox(
      height: 109.h,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
        child: Column(
          children: [
            SizedBox(
              height: 30.h,
              child: Column(
                children: [
                  SizedBox(
                    height: 18.h,
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            l10n.onboardingAstrologyAlignment,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: typography.body.compact.semibold.copyWith(
                              color: context.appColors.text.accent,
                              fontSize: 14.sp,
                              height: 18 / 14,
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          l10n.onboardingStepOneOfEight(step, totalSteps),
                          key: OnboardingKey.stepLabel,
                          style: typography.body.compact.copyWith(
                            color: const Color(0xFFA39E93),
                            fontSize: 14.sp,
                            height: 18 / 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 8.h),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2.r),
                    child: SizedBox(
                      height: 4.h,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ColoredBox(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                          FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: progress,
                            child: ColoredBox(
                              color: context.appColors.text.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                key: OnboardingKey.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: typography.title.large.copyWith(
                  color: Colors.white,
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w400,
                  height: 31 / 24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
