import 'package:flutter/material.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_planet_art.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_sky.dart';

/// The same sky images, crop and planet tint as the focused Home orbit.
class TransitDetailBackdrop extends StatelessWidget {
  const TransitDetailBackdrop({required this.planet, super.key});

  final AstrologyPlanet planet;

  @override
  Widget build(BuildContext context) {
    final images = Assets.images.transitOrbit;
    final art = planet.orbitArt;
    final tint = art?.tint?.withValues(alpha: art.tintOpacity);

    return Stack(
      fit: StackFit.expand,
      children: [
        TransitOrbitSky(image: images.backgroundMoon),
        if (tint != null)
          ColorFiltered(
            colorFilter: ColorFilter.mode(tint, BlendMode.overlay),
            child: TransitOrbitSky(image: images.backgroundPlanet),
          ),
      ],
    );
  }
}
