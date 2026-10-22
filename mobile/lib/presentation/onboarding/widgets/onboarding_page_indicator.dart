import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_spacing.dart';

/// A row of dots marking the current page of the onboarding carousel.
class OnboardingPageIndicator extends StatelessWidget {
  const OnboardingPageIndicator({
    required this.pageCount,
    required this.currentPage,
    this.useCarouselDesign = false,
    super.key,
  });

  final int pageCount;
  final int currentPage;

  /// Intro carousel's 24px metallic active mark; other journeys retain theirs.
  final bool useCarouselDesign;

  @override
  Widget build(BuildContext context) {
    final dots = Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(pageCount, (index) {
        final isActive = index == currentPage;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs / 2),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: useCarouselDesign
                ? (isActive ? 24 : 6)
                : (isActive ? 20.w : 6.w),
            height: useCarouselDesign ? 6 : 6.h,
            decoration: BoxDecoration(
              gradient: useCarouselDesign && isActive
                  ? AppGradients.primaryBorder
                  : null,
              color: useCarouselDesign && isActive
                  ? null
                  : isActive
                  ? context.appColors.action.link
                  : useCarouselDesign
                  ? context.appColors.border.onOverlay
                  : context.appColors.border.subtle,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
        );
      }),
    );
    return useCarouselDesign
        ? SizedBox(width: pageCount * 14.0 + 18, height: 6, child: dots)
        : dots;
  }
}
