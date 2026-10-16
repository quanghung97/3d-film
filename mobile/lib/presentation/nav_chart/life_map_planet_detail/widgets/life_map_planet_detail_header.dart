import 'package:flutter/material.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/widgets/life_map_theme_decoration.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_planet_art.dart';

/// Centered planet and keyword pills from Figma `2538:25743` / `2538:25764`.
class LifeMapPlanetDetailHeader extends StatelessWidget {
  const LifeMapPlanetDetailHeader({required this.planet, super.key});

  final AstrologyPlanet planet;

  @override
  Widget build(BuildContext context) {
    final keywords = AppLocalizations.of(
      context,
    )!.planetDetailKeywords(planet.name).split(' • ');
    final art = planet == AstrologyPlanet.moon
        ? Assets.images.lifemap.planetDetailMoon
        : planet.orbitArt?.image;
    const roles = ['primary', 'secondary', 'tertiary'];

    return Column(
      children: [
        if (art != null) ...[
          art.image(
            key: ChartKey.planetDetailArt,
            width: 200,
            height: 200,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
          const SizedBox(height: 16),
        ],
        Wrap(
          key: ChartKey.planetDetailSubtitle,
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (index, keyword) in keywords.indexed)
              LifeMapThemePill(
                label: keyword,
                labelKey: ChartKey.planetKeyword(roles[index]),
                // The source's inside stroke participates in auto-layout.
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
              ),
          ],
        ),
      ],
    );
  }
}
