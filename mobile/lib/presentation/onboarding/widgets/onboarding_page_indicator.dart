import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';

/// A row of dots marking the current page of the onboarding carousel.
class OnboardingPageIndicator extends StatelessWidget {
  const OnboardingPageIndicator({
    required this.pageCount,
    required this.currentPage,
    super.key,
  });

  final int pageCount;
  final int currentPage;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(pageCount, (index) {
        final isActive = index == currentPage;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs / 2),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: isActive ? 20.w : 6.w,
            height: 6.h,
            decoration: BoxDecoration(
              color: isActive
                  ? context.appColors.action.link
                  : context.appColors.border.subtle,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
        );
      }),
    );
  }
}
