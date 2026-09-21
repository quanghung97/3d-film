import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// One tab in an [AppSegmentedTabs] row.
class AppSegmentedTabItem {
  const AppSegmentedTabItem({required this.label, this.itemKey});

  /// Localized tab label.
  final String label;

  /// Key supplied by the owning feature for test selection (testing.md —
  /// shared widgets accept explicit keys rather than importing feature keys).
  final Key? itemKey;
}

/// A 2-tab ornate segmented control (N-1, Figma `view-selector` `332:9813`).
/// Reusable wherever the app needs an "active tab with ornate background"
/// pattern, not only the journal.
class AppSegmentedTabs extends StatelessWidget {
  const AppSegmentedTabs({
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
    super.key,
  });

  final List<AppSegmentedTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: const Color(0x0AFFFFFF).withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(
          color: colors.text.base.white.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          for (var index = 0; index < items.length; index++) ...[
            Expanded(
              child: _AppSegmentedTab(
                key: items[index].itemKey,
                label: items[index].label,
                isActive: index == selectedIndex,
                onTap: () => onChanged(index),
              ),
            ),
            if (index < items.length - 1)
              Container(
                width: 9.w,
                alignment: .center,
                child: Container(
                  alignment: .center,
                  height: 23.h,
                  width: 1.w,
                  decoration: BoxDecoration(color: colors.text.base.white),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _AppSegmentedTab extends StatelessWidget {
  const _AppSegmentedTab({
    required this.label,
    required this.isActive,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.xxs),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xxs),
        child: SizedBox(
          height: 44.h,
          child: Stack(
            fit: StackFit.expand,
            alignment: Alignment.center,
            children: [
              if (isActive)
                Assets.images.imageJournalButtonOrnateBg.image(
                  fit: BoxFit.contain,
                ),
              Center(
                child: Text(
                  label,
                  style: context.textTheme.body.text4Intrinsic.copyWith(
                    color: colors.text.base.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
