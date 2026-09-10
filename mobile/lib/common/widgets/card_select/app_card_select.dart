import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/card_select/widgets/app_card_select_pro_badge.dart';
import 'package:lifelight/common/widgets/keys/app_card_select_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// A selectable reading-depth option (Figma `Card-select`).
///
/// The active/deactive card frame and its gradient border come from
/// [AppCardBg]; this widget only lays the content over it. Selecting swaps the
/// frame, recolors the text, and turns the "PRO" badge from flat accent to
/// brand gradient.
class AppCardSelect extends StatelessWidget {
  const AppCardSelect({
    required this.title,
    required this.description,
    required this.selected,
    this.pro = false,
    this.onTap,
    super.key,
  });

  final String title;
  final String description;
  final bool selected;

  /// Whether this option is gated behind the paid tier.
  final bool pro;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = AppTypography.of(context);
    final titleColor = selected
        ? colors.text.onPrimary
        : colors.text.onOverlaySecondary;

    return GestureDetector(
      key: AppCardSelectKey.card,
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        children: [
          Positioned.fill(child: AppCardBg(isActive: selected)),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: 20.r,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              key: AppCardSelectKey.title,
                              style: typography.body.emphasis.copyWith(
                                color: titleColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (pro) ...[
                            SizedBox(width: AppSpacing.sm),
                            AppCardSelectProBadge(selected: selected),
                          ],
                        ],
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        description,
                        key: AppCardSelectKey.description,
                        style: typography.body.compact.copyWith(
                          color: selected
                              ? colors.text.muted
                              : colors.text.onOverlaySecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                Assets.images.imageCardSelectLock.image(
                  width: 22.r,
                  height: 32.r,
                  fit: BoxFit.contain,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
