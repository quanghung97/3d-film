import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_planet_art.dart';

/// The planet's general keywords with its orbit artwork at the top right.
class LifeMapPlanetDetailHeader extends StatelessWidget {
  const LifeMapPlanetDetailHeader({required this.planet, super.key});

  final AstrologyPlanet planet;

  static const _artSize = 104.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            l10n.planetDetailKeywords(planet.name),
            key: ChartKey.planetDetailSubtitle,
            style: context.textTheme.body.text4Normal140.copyWith(
              color: context.appColors.text.base.whiteSecondary,
            ),
          ),
        ),
        // Bodies without design artwork (outer planets) keep the full width
        // for their keywords rather than an empty or glyph placeholder.
        if (planet.orbitArt case final art?) ...[
          SizedBox(width: AppSpacing.lg),
          art.image.image(
            key: ChartKey.planetDetailArt,
            width: _artSize,
            height: _artSize,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
        ],
      ],
    );
  }
}
