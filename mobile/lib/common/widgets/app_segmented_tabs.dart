import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';
import 'app_segmented_tab_overflow_label.dart';

/// One tab in an [AppSegmentedTabs] row.
class AppSegmentedTabItem {
  const AppSegmentedTabItem({
    required this.label,
    this.itemKey,
    this.labelKey,
    this.labelViewportKey,
    this.animateOverflow = false,
    this.needPro = false,
    this.isExpanded = false,
    this.selectedSemantics = false,
  });

  /// Localized tab label.
  final String label;

  /// Key supplied by the owning feature for test selection (testing.md —
  /// shared widgets accept explicit keys rather than importing feature keys).
  final Key? itemKey;

  /// Optional key for the visible label.
  final Key? labelKey;

  /// Optional key for the clipped label viewport.
  final Key? labelViewportKey;

  /// Slides labels that exceed their tab's available width.
  final bool animateOverflow;

  /// Whether this tab requires a Pro subscription.
  final bool needPro;

  final bool isExpanded;

  /// Exposes the active tab's selected state to assistive technology.
  final bool selectedSemantics;
}

/// A 2-tab ornate segmented control (N-1, Figma `view-selector` `332:9813`).
/// Reusable wherever the app needs an "active tab with ornate background"
/// pattern, not only the journal.
class AppSegmentedTabs extends StatelessWidget {
  const AppSegmentedTabs({
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
    this.scrollable = false,
    this.isTransparent = false,
    this.itemPadding,
    this.maxItemsPerRow,
    super.key,
  }) : assert(
         maxItemsPerRow == null || maxItemsPerRow > 0,
         'maxItemsPerRow must be positive',
       );

  final List<AppSegmentedTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  // Allow scrollable toggle by adding a `scrollable` parameter in the future if needed.
  final bool scrollable;

  final bool isTransparent;

  /// Padding inside each tab; 16pt across and 8pt down when null.
  final EdgeInsetsGeometry? itemPadding;

  /// Maximum tabs per centered row in the non-scrollable layout.
  final int? maxItemsPerRow;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: isTransparent
            ? Colors.transparent
            : const Color(0x0AFFFFFF).withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: isTransparent
            ? null
            : Border.all(color: colors.text.base.white.withValues(alpha: 0.1)),
      ),
      width: double.infinity,
      child: scrollable
          ? SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var index = 0; index < items.length; index++) ...[
                    _AppSegmentedTab(
                      key: items[index].itemKey,
                      label: items[index].label,
                      labelKey: items[index].labelKey,
                      labelViewportKey: items[index].labelViewportKey,
                      animateOverflow: items[index].animateOverflow,
                      isActive: index == selectedIndex,
                      onTap: () => onChanged(index),
                      needPro: items[index].needPro,
                      isExpanded: items[index].isExpanded,
                      selectedSemantics: items[index].selectedSemantics,
                      padding: itemPadding,
                    ),
                    if (index < items.length - 1)
                      Container(
                        width: 8.w,
                        alignment: .center,
                        child: Container(
                          alignment: .center,
                          height: 21.h,
                          width: 0.5.w,
                          decoration: BoxDecoration(
                            color: colors.text.base.white,
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            )
          : maxItemsPerRow != null && items.length > maxItemsPerRow!
          ? LayoutBuilder(
              builder: (context, constraints) {
                final count = maxItemsPerRow!;
                final separatorWidth = 9.w;
                final itemWidth =
                    (constraints.maxWidth - separatorWidth * (count - 1)) /
                    count;
                return Column(
                  children: [
                    for (
                      var start = 0;
                      start < items.length;
                      start += count
                    ) ...[
                      if (start > 0) SizedBox(height: 4.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (
                            var index = start;
                            index < items.length && index < start + count;
                            index++
                          ) ...[
                            if (index > start)
                              SizedBox(
                                width: separatorWidth,
                                child: Center(
                                  child: Container(
                                    height: 23.h,
                                    width: 1.w,
                                    color: colors.text.base.white,
                                  ),
                                ),
                              ),
                            SizedBox(
                              width: itemWidth,
                              child: _AppSegmentedTab(
                                key: items[index].itemKey,
                                label: items[index].label,
                                labelKey: items[index].labelKey,
                                labelViewportKey: items[index].labelViewportKey,
                                animateOverflow: items[index].animateOverflow,
                                isActive: index == selectedIndex,
                                onTap: () => onChanged(index),
                                needPro: items[index].needPro,
                                isExpanded: items[index].isExpanded,
                                selectedSemantics:
                                    items[index].selectedSemantics,
                                padding: itemPadding,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                );
              },
            )
          : Row(
              children: [
                for (var index = 0; index < items.length; index++) ...[
                  Expanded(
                    child: _AppSegmentedTab(
                      key: items[index].itemKey,
                      label: items[index].label,
                      labelKey: items[index].labelKey,
                      labelViewportKey: items[index].labelViewportKey,
                      animateOverflow: items[index].animateOverflow,
                      isActive: index == selectedIndex,
                      onTap: () => onChanged(index),
                      needPro: items[index].needPro,
                      isExpanded: items[index].isExpanded,
                      selectedSemantics: items[index].selectedSemantics,
                      padding: itemPadding,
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
                        decoration: BoxDecoration(
                          color: colors.text.base.white,
                        ),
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
    required this.labelKey,
    required this.labelViewportKey,
    required this.animateOverflow,
    required this.isActive,
    required this.onTap,
    required this.needPro,
    required this.isExpanded,
    required this.selectedSemantics,
    this.padding,
    super.key,
  });

  final EdgeInsetsGeometry? padding;
  final String label;
  final Key? labelKey;
  final Key? labelViewportKey;
  final bool animateOverflow;
  final bool isActive;
  final VoidCallback onTap;
  final bool needPro;
  final bool isExpanded;
  final bool selectedSemantics;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    final tab = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.xxs),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xxs),
        child: Container(
          alignment: Alignment.center,
          child: Stack(
            children: [
              Positioned.fill(
                child: isActive
                    ? Assets.images.imageJournalButtonOrnateBg.image(
                        fit: BoxFit.fill,
                        // The gold artwork alone leaves the white label at
                        // 2.2:1; a 35% black scrim lifts it to WCAG AA 4.5:1.
                        color: Colors.black.withValues(alpha: 0.35),
                        colorBlendMode: BlendMode.srcATop,
                      )
                    : const SizedBox.shrink(),
              ),
              Padding(
                padding:
                    padding ??
                    EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Flexible, not a bare Text: in the non-scrollable layout
                    // each tab is an `Expanded`, so the Row gets a hard width
                    // and a label that does not fit would overflow rather than
                    // shrink. The lock keeps its intrinsic size — it is the
                    // part that must stay legible.
                    if (isExpanded)
                      Expanded(
                        child: _buildLabel(
                          label: label,
                          labelKey: labelKey,
                          labelViewportKey: labelViewportKey,
                          animateOverflow: animateOverflow,
                          needPro: needPro,
                          context: context,
                          colors: colors,
                        ),
                      )
                    else
                      Flexible(
                        child: _buildLabel(
                          label: label,
                          labelKey: labelKey,
                          labelViewportKey: labelViewportKey,
                          animateOverflow: animateOverflow,
                          needPro: needPro,
                          context: context,
                          colors: colors,
                        ),
                      ),
                    if (needPro)
                      Padding(
                        padding: EdgeInsets.only(left: 6.w),
                        child: Assets.images.imageCardSelectLock.image(
                          height: 16.h,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return selectedSemantics
        ? Semantics(selected: isActive, child: tab)
        : tab;
  }

  Widget _buildLabel({
    required String label,
    required Key? labelKey,
    required Key? labelViewportKey,
    required bool animateOverflow,
    required bool needPro,
    required BuildContext context,
    required AppColors colors,
  }) {
    final style = context.textTheme.body.text4Intrinsic.copyWith(
      color: colors.text.base.white.withValues(alpha: needPro ? 0.5 : 1.0),
    );

    if (!animateOverflow) {
      return Text(
        label,
        key: labelKey,
        style: style,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return AppSegmentedTabOverflowLabel(
      key: ValueKey<String>(label),
      label: label,
      labelKey: labelKey,
      labelViewportKey: labelViewportKey,
      style: style,
    );
  }
}
