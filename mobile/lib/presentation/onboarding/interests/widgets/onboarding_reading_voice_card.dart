import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';

/// A single selectable interpretation voice styled by the Figma card variants.
class OnboardingReadingVoiceCard extends StatelessWidget {
  const OnboardingReadingVoiceCard({
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = AppTypography.of(context);
    final borderRadius = BorderRadius.circular(2.r);

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: title,
      onTap: onTap,
      child: SizedBox(
        child: Material(
          color: Colors.transparent,
          borderRadius: borderRadius,
          child: InkWell(
            onTap: onTap,
            borderRadius: borderRadius,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 3.h),
                    child: AppCardBg(isActive: selected),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 20.h,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: typography.body.emphasis.copyWith(
                                color: selected
                                    ? colors.text.onPrimary
                                    : colors.text.onOverlaySecondary,
                                fontSize: 16.sp,
                                height: 20.48 / 16,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              description,
                              style: typography.body.compact.copyWith(
                                color: selected
                                    ? colors.text.muted
                                    : colors.text.onOverlaySecondary,
                                fontSize: 14.sp,
                                height: 17.92 / 14,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      if (selected)
                        Container(
                          width: 8.r,
                          height: 8.r,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [Color(0xFFA5734A), Color(0xFFE0B177)],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
