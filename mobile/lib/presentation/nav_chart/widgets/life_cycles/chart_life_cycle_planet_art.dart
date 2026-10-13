import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_planet_art.dart';

/// A planet's orbit artwork scaled into a square of [size].
class ChartLifeCyclePlanetArt extends StatelessWidget {
  const ChartLifeCyclePlanetArt({
    required this.planet,
    required this.size,
    super.key,
  });

  final AstrologyPlanet planet;
  final double size;

  @override
  Widget build(BuildContext context) {
    final art = planet.orbitArt;
    return SizedBox.square(
      dimension: size,
      child: art == null
          ? DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.appColors.surface.muted,
              ),
            )
          : ExcludeSemantics(
              child: art.image.image(fit: BoxFit.contain, width: size.w),
            ),
    );
  }
}
