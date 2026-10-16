import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:lifelight/common/display/astrology_display.dart';
import 'package:lifelight/core/theme/app_colors.dart';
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

    return Column(
      key: ChartKey.houseDetailPlanets,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.houseDetailPlanets,
            textAlign: TextAlign.center,
            style: body.text3Intrinsic.regular.copyWith(
              color: colors.base.whiteSecondary,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final seen = <String, int>{};
              var index = 0;
              final columns = (detail.planets?.length ?? 0).clamp(1, 3);
              final cellWidth =
                  (constraints.maxWidth - 32 * (columns - 1)) / columns;
              return Wrap(
                alignment: WrapAlignment.center,
                spacing: 32,
                runSpacing: 16,
                children: (detail.planets ?? const []).map((planet) {
                  final column = index++ % columns;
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
                    child: SizedBox(
                      width: cellWidth,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          if (column != 0)
                            Positioned(
                              left: -16,
                              top: 4,
                              height: 34,
                              child: Container(
                                width: 1,
                                color: context.appColors.stroke.strokeColor4,
                              ),
                            ),
                          SizedBox(
                            width: double.infinity,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (identity.orbitArt case final art?) ...[
                                  art.image.image(
                                    key: ChartKey.housePlanetArt(id),
                                    width: 20,
                                    height: 20,
                                    fit: BoxFit.contain,
                                    excludeFromSemantics: true,
                                  ),
                                  const SizedBox(height: 4),
                                ],
                                OverflowBox(
                                  fit: OverflowBoxFit.deferToChild,
                                  minWidth: 0,
                                  maxWidth: cellWidth + 24,
                                  child: Text(
                                    identity.displayName(
                                      l10n,
                                      mode: detail.mode,
                                    ),
                                    key: ChartKey.housePlanetName(id),
                                    textAlign: TextAlign.center,
                                    style: body.text4Intrinsic.regular.copyWith(
                                      color: colors.base.whiteSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ),
      ],
    );
  }
}
