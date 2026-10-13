import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_hero.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_planet_art.dart';

/// The transit's planet, cut off by the top-right corner (`Mars`).
///
/// Drawn from the orbit artwork at its orbit size so it flies in from the
/// orbit unchanged: Figma's Mars disc matches the orbit art one to one, with
/// the orbit's center [_center] from the frame's top-left, and the frame's
/// 44px status bar swapped for the device's. Every planet keeps its own art
/// bounds around that center.
class TransitDetailPlanet extends StatelessWidget {
  const TransitDetailPlanet({required this.event, super.key});

  final TransitEvent event;

  static const _center = Offset(297.5, 43.8);
  static const _designStatusBar = 44.0;

  @override
  Widget build(BuildContext context) {
    final art = event.planet.orbitArt;
    if (art == null) return const SizedBox.shrink();
    final scale = 1.r;
    final bounds = art.bounds;
    final top =
        MediaQuery.paddingOf(context).top +
        (_center.dy - _designStatusBar + bounds.top) * scale;

    return Positioned(
      left: (_center.dx + bounds.left) * scale,
      top: top,
      width: bounds.width * scale,
      height: bounds.height * scale,
      child: IgnorePointer(
        child: Hero(
          tag: TransitOrbitHero.planet(event.id),
          transitionOnUserGestures: true,
          child: art.image.image(
            key: HomeKey.transitOrbitDetailPlanet(event.planet.name),
            fit: BoxFit.fill,
          ),
        ),
      ),
    );
  }
}
