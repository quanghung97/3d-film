import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// The five destinations in the bottom navigation bar, in Figma's order.
enum AppBottomNavDestination { home, ask, journal, synastry, profile }

extension on AppBottomNavDestination {
  /// The tab glyph, tinted with [tint] at [size].
  ///
  /// Every icon is an SVG export except Home: Figma's SVG export drops the
  /// compass needle for that one vector (confirmed against its own PNG
  /// render, which has the needle) — a Figma-side export inconsistency, not
  /// a project convention — so Home renders from a PNG export instead.
  Widget iconWidget({required double size, required Color tint}) {
    if (this == AppBottomNavDestination.home) {
      return Assets.icons.iconNavHome.image(
        width: size,
        height: size,
        color: tint,
        colorBlendMode: BlendMode.srcIn,
      );
    }
    final asset = switch (this) {
      AppBottomNavDestination.ask => Assets.icons.iconNavAsk,
      AppBottomNavDestination.journal => Assets.icons.iconNavJournal,
      AppBottomNavDestination.synastry => Assets.icons.iconNavSynastry,
      AppBottomNavDestination.profile => Assets.icons.iconNavProfile,
      AppBottomNavDestination.home => throw StateError('handled above'),
    };
    return asset.svg(
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
    );
  }

  String get label => switch (this) {
    AppBottomNavDestination.home => 'Home',
    AppBottomNavDestination.ask => 'Ask',
    AppBottomNavDestination.journal => 'Journal',
    AppBottomNavDestination.synastry => 'Synastry',
    AppBottomNavDestination.profile => 'Profile',
  };
}

/// The app's bottom navigation bar (Figma `bottom-nav`).
///
/// Presentational only — it reports taps and does not navigate, since the
/// destinations beyond Home have no routes yet.
///
/// Selection is expressed purely by opacity (1.0 selected, 0.3 otherwise);
/// Figma uses one tint for both states with no pill or color change.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({required this.selectedIndex, this.onTap, super.key});

  final int selectedIndex;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    const destinations = AppBottomNavDestination.values;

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
                padding: EdgeInsets.fromLTRB(8.r, 12.h, 8.r, 12.h),
                child: Row(
                  children: [
                    // Figma lays the five tabs edge to edge across the bar, so
                    // they share the width rather than each taking a fixed
                    // 74.8 — which would overflow anything narrower than 390.
                    for (var index = 0; index < destinations.length; index++)
                      Expanded(
                        child: _NavTab(
                          destination: destinations[index],
                          selected: index == selectedIndex,
                          onTap: onTap == null ? null : () => onTap!(index),
                        ),
                      ),
                  ],
                ),
              ),
              const _HomeIndicator(),
            ],
          ),
          Positioned(top: -6.h, left: 0, right: 0, child: const _TopFlourish()),
        ],
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.destination,
    required this.selected,
    this.onTap,
  });

  final AppBottomNavDestination destination;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return GestureDetector(
      key: AppBottomNavKey.tab(destination.name),
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Opacity(
        opacity: selected ? 1.0 : 0.3,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 2.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              destination.iconWidget(size: 24.r, tint: colors.icon.onDark),
              SizedBox(height: 4.h),
              Text(
                destination.label,
                style: AppTypography.of(
                  context,
                ).label.small.medium.copyWith(color: colors.icon.onDark),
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

/// The iOS-style home indicator strip drawn at the bar's foot.
class _HomeIndicator extends StatelessWidget {
  const _HomeIndicator();

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: 8.h),
    child: Center(
      child: Opacity(
        opacity: 0.3,
        child: Container(
          width: 134.r,
          height: 5.h,
          decoration: BoxDecoration(
            color: context.appColors.surface.frame,
            borderRadius: BorderRadius.circular(100),
          ),
        ),
      ),
    ),
  );
}

/// The star-and-rules ornament straddling the bar's top edge.
class _TopFlourish extends StatelessWidget {
  const _TopFlourish();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SizedBox(
      height: 12.h,
      child: Center(
        child: Icon(Icons.star, size: 12.r, color: colors.icon.onDark),
      ),
    );
  }
}
