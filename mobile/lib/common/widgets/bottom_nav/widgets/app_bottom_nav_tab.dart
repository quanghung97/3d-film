import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav_destination.dart';
import 'package:lifelight/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';

class AppBottomNavTab extends StatelessWidget {
  const AppBottomNavTab({
    required this.destination,
    required this.selected,
    this.onTap,
    this.busy = false,
    super.key,
  });

  final AppBottomNavDestination destination;
  final bool selected;
  final VoidCallback? onTap;

  /// Replaces this tab's icon with a spinner while its destination resolves
  /// whether it can be opened at all — the journal tab probes its PIN gate
  /// before the page is allowed to change.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    return GestureDetector(
      key: AppBottomNavKey.tab(destination.name),
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Opacity(
        key: AppBottomNavKey.tabOpacity(destination.name),
        // 0.55, not Figma's 0.3: at 0.3 an inactive label reads 2.4:1 on the
        // bar, below WCAG AA's 4.5:1; 0.55 reaches 4.9:1.
        opacity: selected ? 1.0 : 0.55,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 2.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 24.r,
                width: 24.r,
                child: busy
                    ? AppCircularProgress(size: 20.r)
                    : destination.iconWidget(
                        size: 24.r,
                        tint: colors.icon.onDark,
                      ),
              ),
              SizedBox(height: 4.h),
              Text(
                destination.label(l10n),
                key: AppBottomNavKey.label(destination.name),
                // Figma Bodytext 5/Medium.
                style: context.textTheme.body.text5Intrinsic128.medium.copyWith(
                  color: colors.icon.onDark,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
