import 'package:flutter/material.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';

/// The five destinations in the bottom navigation bar, in Figma's order
/// (`665:6455`). [journal] is labelled "Calendar" and still hosts the journal.
enum AppBottomNavDestination { home, journal, ask, chart, profile }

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
      AppBottomNavDestination.journal => Assets.icons.iconNavJournal,
      AppBottomNavDestination.chart => Assets.icons.iconNavChart,
      AppBottomNavDestination.profile => Assets.icons.iconNavProfile,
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
    AppBottomNavDestination.journal => l10n.bottomNavCalendar,
    AppBottomNavDestination.chart => l10n.bottomNavChart,
    AppBottomNavDestination.profile => l10n.bottomNavProfile,
  };
}
