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
    this.dotKeyBuilder,
    this.page,
    super.key,
  });

  final int pageCount;
  final int currentPage;

  /// Intro carousel's 24px metallic active mark; other journeys retain theirs.
  final bool useCarouselDesign;

  /// Stable keys for marks targeted by an owning feature's tests.
  final Key Function(int index)? dotKeyBuilder;

  /// Fractional carousel position, so marks follow a drag without another tween.
  final double? page;

  @override
  Widget build(BuildContext context) {
    final inactiveWidth = context.w(6);
    final activeWidth = context.w(24);
    final indicatorHeight = context.h(6);
    final dots = Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(pageCount, (index) {
        final isActive = index == currentPage;
        if (useCarouselDesign && page != null) {
          final progress = (1 - (page! - index).abs()).clamp(0.0, 1.0);
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs / 2),
            child: Container(
              key: dotKeyBuilder?.call(index),
              width: inactiveWidth + (activeWidth - inactiveWidth) * progress,
              height: indicatorHeight,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: AppGradients.primaryBorder.colors
                      .map(
                        (color) => Color.lerp(
                          context.appColors.border.onOverlay,
                          color,
                          progress,
                        )!,
                      )
                      .toList(growable: false),
                ),
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
          );
        }
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs / 2),
          child: AnimatedContainer(
            key: dotKeyBuilder?.call(index),
            duration: const Duration(milliseconds: 200),
            width: useCarouselDesign
                ? (isActive ? activeWidth : inactiveWidth)
                : (isActive ? 20.w : 6.w),
            height: indicatorHeight,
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
        ? SizedBox(
            width:
                activeWidth +
                (pageCount - 1) * inactiveWidth +
                pageCount * AppSpacing.xs,
            height: indicatorHeight,
            child: dots,
          )
        : dots;
  }
}
