import 'package:flutter/material.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';

/// The six destinations in the bottom navigation bar, in display order
/// (`665:6455`). [calendar] hosts the journal as a PIN-locked sub-tab.
enum AppBottomNavDestination { home, calendar, ask, chart, profile, astara3d }

extension AppBottomNavDestinationX on AppBottomNavDestination {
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
      AppBottomNavDestination.calendar => Assets.icons.iconNavJournal,
      AppBottomNavDestination.chart => Assets.icons.iconNavChart,
      AppBottomNavDestination.profile => Assets.icons.iconNavProfile,
      AppBottomNavDestination.astara3d => Assets.icons.iconNavStar,
      AppBottomNavDestination.home => throw StateError('handled above'),
    };
    return asset.svg(
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
    );
  }

  String label(AppLocalizations l10n) => switch (this) {
    AppBottomNavDestination.home => l10n.bottomNavHome,
    AppBottomNavDestination.ask => l10n.bottomNavAsk,
    AppBottomNavDestination.calendar => l10n.bottomNavCalendar,
    AppBottomNavDestination.chart => l10n.bottomNavChart,
    AppBottomNavDestination.profile => l10n.bottomNavProfile,
    AppBottomNavDestination.astara3d => l10n.bottomNav3d,
  };
}
