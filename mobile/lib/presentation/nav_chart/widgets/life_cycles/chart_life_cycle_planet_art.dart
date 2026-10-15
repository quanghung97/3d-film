import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_planet_art.dart';

/// Dynamic ruler art with the exported halos from Figma 2448:18125.
class ChartLifeCyclePlanetArt extends StatelessWidget {
  const ChartLifeCyclePlanetArt({
    required this.planet,
    required this.size,
    this.emphasis = 1,
    this.haloKey,
    super.key,
  });

  final AstrologyPlanet planet;
  final double size;
  final double emphasis;
  final Key? haloKey;

  @override
  Widget build(BuildContext context) {
    final art = planet.orbitArt;
    final isSaturn = planet == AstrologyPlanet.saturn;
    final centerSize = isSaturn ? 120.0 : 100.0;
    final sideSize = isSaturn ? 80.0 : 64.0;
    final scale = size / (sideSize + (centerSize - sideSize) * emphasis);
    final frame = (120 + 30 * emphasis) * scale;
    return SizedBox.square(
      dimension: size,
      child: ExcludeSemantics(
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: (size - frame) / 2,
              top: (size - frame) / 2,
              width: frame,
              height: frame,
              child: Opacity(
                key: haloKey,
                opacity: .6,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: Opacity(
                        opacity: 1 - emphasis,
                        child: ClipOval(
                          child: OverflowBox(
                            maxWidth: 240 * scale,
                            maxHeight: 240 * scale,
                            child: Assets.images.lifeCycles.sideHalo.image(
                              width: 240 * scale,
                              height: 240 * scale,
                              fit: BoxFit.fill,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: (frame - 250 * scale) / 2,
                      top: (frame - 250 * scale) / 2,
                      width: 250 * scale,
                      height: 250 * scale,
                      child: Opacity(
                        opacity: emphasis,
                        child: Assets.images.lifeCycles.centerHaloBackground
                            .image(),
                      ),
                    ),
                    Positioned(
                      left: (frame - 150 * scale) / 2 - 32.96484 * scale,
                      top: (frame - 150 * scale) / 2 - 25.979 * scale,
                      width: 220.45703 * scale,
                      height: 189.58887 * scale,
                      child: Opacity(
                        opacity: emphasis,
                        child: Assets.images.lifeCycles.centerHaloGlow.image(
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (art == null)
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.appColors.surface.muted,
                ),
                child: SizedBox.square(dimension: size),
              )
            else
              art.image.image(fit: BoxFit.contain, width: size, height: size),
          ],
        ),
      ),
    );
  }
}
