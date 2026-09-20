import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/widgets/home_transit_card.dart';
import 'package:lifelight/presentation/nav_home/widgets/home_transit_ribbon.dart';

/// The ribbon heading and today's transit rows (Figma `847:8514` →
/// `166:291`).
///
/// The rows repeat one placeholder reading until a transit feed exists, so
/// the copy comes from [AppLocalizations] rather than from a caller.
class HomeTransitOverview extends StatelessWidget {
  const HomeTransitOverview({required this.transitIds, super.key});

  /// Identifies each row; one card is built per entry.
  final List<String> transitIds;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        HomeTransitRibbon(title: l10n.homeTransitOverviewTitle),
        SizedBox(height: AppSpacing.md),
        for (final id in transitIds) ...[
          HomeTransitCard(
            transitId: id,
            title: l10n.homeTransitMoonTitle,
            subtitle: l10n.homeTransitMoonSubtitle,
            timing: l10n.homeTransitMoonTiming,
          ),
          SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}
