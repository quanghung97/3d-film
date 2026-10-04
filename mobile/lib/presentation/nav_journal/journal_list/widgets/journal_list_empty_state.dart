import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// Empty-state block (`Frame 42`, G-11/G-12): shown for both the Chronicle
/// List and Time Wheel tabs when there is nothing to show yet.
class JournalListEmptyState extends StatelessWidget {
  const JournalListEmptyState({
    required this.title,
    required this.description,
    required this.ctaLabel,
    required this.onCta,
    this.showMainImage = true,
    super.key,
  });

  final String title;
  final String description;
  final String ctaLabel;
  final VoidCallback onCta;
  final bool showMainImage;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final body = context.textTheme.body;

    return KeyedSubtree(
      key: NavJournalKey.emptyState,
      // Not centred: Figma `363:11819` pins the block 48dp below the top of
      // the content area (Frame 42 at y=217, artwork at y=265). Centring it
      // pushed the artwork 90dp low and dragged the copy down with it.
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            (showMainImage ? AppSpacing.xxl : 0) + AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Figma `363:11819` opens the empty block with the book
              // artwork (`image 81`, 134x123 — the same asset the PIN header
              // uses), then spaces every element 12dp apart.
              if (showMainImage) ...[
                Assets.images.bookPin.image(height: 123.h, width: 134.w),
                SizedBox(height: AppSpacing.md),
              ],
              Text(
                title,
                textAlign: TextAlign.center,
                // Figma Bodytext 2/Regular (`2174:26475`).
                style: body.text2Intrinsic.copyWith(
                  color: colors.text.base.white,
                ),
              ),
              SizedBox(height: AppSpacing.md),
              Text(
                description,
                textAlign: TextAlign.center,
                style: body.text4Intrinsic.copyWith(
                  color: colors.text.base.whiteSecondary,
                ),
              ),
              SizedBox(height: AppSpacing.md),
              // Figma `Button` (`2174:26477`) is 290pt wide, narrower than
              // the copy above it.
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                child: AppButton(
                  leading: Padding(
                    padding: EdgeInsets.only(bottom: 2.h),
                    child: Assets.icons.iconJournalQuillTopbar.image(
                      height: 24.h,
                    ),
                  ),
                  buttonKey: NavJournalKey.emptyCta,
                  label: ctaLabel,
                  onPressed: onCta,
                ),
              ),
              if (!showMainImage) 40.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }
}
