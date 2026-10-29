import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/bottom_nav/app_bottom_nav_destination.dart';
import 'package:astara/common/widgets/bottom_nav/widgets/app_bottom_nav_tab.dart';
import 'package:astara/common/widgets/bottom_nav/widgets/app_bottom_nav_top_flourish.dart';
import 'package:astara/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:astara/core/theme/app_gradients.dart';

export 'app_bottom_nav_destination.dart';

/// The app's bottom navigation bar (Figma `bottom-nav`).
///
/// Presentational only — it reports taps and leaves destination behavior to the
/// parent screen and router.
///
/// Selection is expressed purely by opacity (1.0 selected, 0.55 otherwise);
/// Figma uses one tint for both states with no pill or color change.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    required this.selectedIndex,
    this.onTap,
    this.busyIndex,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int>? onTap;

  /// Tab whose destination is still resolving whether it can be opened — its
  /// icon becomes a spinner. Null while nothing is pending.
  final int? busyIndex;

  @override
  Widget build(BuildContext context) {
    const destinations = AppBottomNavDestination.values;
    ScreenUtilPlus.of(context);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final bottomPadding = (12.h + bottomInset).clamp(33.h, double.infinity);

    return DecoratedBox(
      key: AppBottomNavKey.bar,
      decoration: const BoxDecoration(gradient: AppGradients.navBackground),
      child: Stack(
        // The decorative star sits above the bar's top edge.
        clipBehavior: Clip.none,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                // Preserve the design minimum while clearing system navigation.
                padding: EdgeInsets.fromLTRB(8.r, 12.h, 8.r, bottomPadding),
                child: Row(
                  children: [
                    // Figma lays the five tabs edge to edge across the bar, so
                    // they share the width rather than each taking a fixed
                    // 74.8 — which would overflow anything narrower than 390.
                    for (var index = 0; index < destinations.length; index++)
                      Expanded(
                        child: AppBottomNavTab(
                          destination: destinations[index],
                          selected: index == selectedIndex,
                          busy: index == busyIndex,
                          onTap: onTap == null ? null : () => onTap!(index),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            top: -6.h,
            left: 0,
            right: 0,
            child: const AppBottomNavTopFlourish(),
          ),
        ],
      ),
    );
  }
}
