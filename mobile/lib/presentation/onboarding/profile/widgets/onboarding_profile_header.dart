import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/progress/app_segmented_progress.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:lifelight/presentation/onboarding/bloc/onboarding_bloc/onboarding_checkpoint_page.dart';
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
    return BlocBuilder<OnboardingBloc, OnboardingState>(
      buildWhen: (previous, current) =>
          previous.currentUser != current.currentUser ||
          previous.currentPage != current.currentPage,
      builder: (context, state) => Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
        child: Column(
          children: [
            SizedBox(
              height: 50.h,
              child: Column(
                children: [
                  SizedBox(
                    height: 18.h,
                    child: Row(
                      children: [
                        Expanded(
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
                          style: typography.body.compact.medium.copyWith(
                            color: context.appColors.text.base.white.withValues(
                              alpha: 0.9,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 8.h),
                  AppSegmentedProgress(
                    total: totalSteps,
                    current: step,
                    completedSegments:
                        OnboardingCheckpointPage.completedSegmentIndexes(
                          state.currentUser,
                        ),
                    onSegmentTap: (index) {
                      final pageIndex =
                          OnboardingCheckpointPage.pageIndexForSemanticStep(
                            index + 1,
                          );
                      if (pageIndex != null) {
                        context.read<OnboardingBloc>().add(
                          OnboardingEvent.pageChanged(pageIndex),
                        );
                      }
                    },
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
                maxLines: 2,
                softWrap: true,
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
