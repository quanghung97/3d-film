import 'package:flutter/material.dart';
import 'package:lifelight/common/display/astrology_display.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/life_map_house_detail.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_planet_art.dart';

class LifeMapHouseDetailPlanets extends StatelessWidget {
  const LifeMapHouseDetailPlanets({required this.detail, super.key});

  final LifeMapHouseDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors.text;
    final body = context.textTheme.body;
    final seen = <String, int>{};

    return Column(
      key: ChartKey.houseDetailPlanets,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.houseDetailPlanets,
            style: body.text3Intrinsic.copyWith(color: colors.yellow.primary),
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.sm,
          children: (detail.planets ?? const []).map((planet) {
            final identity = planet.planet ?? AstrologyPlanet.unknown;
            final occurrence = seen.update(
              identity.name,
              (value) => value + 1,
              ifAbsent: () => 0,
            );
            final id = occurrence == 0
                ? identity.name
                : '${identity.name}.$occurrence';
            return Semantics(
              key: ChartKey.housePlanet(id),
              container: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (identity.orbitArt case final art?) ...[
                    art.image.image(
                      key: ChartKey.housePlanetArt(id),
                      width: 24,
                      height: 24,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
                    SizedBox(width: AppSpacing.sm),
                  ],
                  Flexible(
                    child: Text(
                      identity.displayName(l10n, mode: detail.mode),
                      key: ChartKey.housePlanetName(id),
                      style: body.text4Normal140.copyWith(
                        color: colors.base.white,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
