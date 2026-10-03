import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/home_transit_orbit_scope.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_planet_art.dart';

/// The sky behind Home, coloured by the focused transit's planet.
///
/// The Moon keeps the plain night sky (`image 112` of `2174:27943`). Every
/// other planet's frame swaps in a darker, cooler sky and overlays its own
/// colour (`Rectangle 1255`, blend `OVERLAY`); while the orbit turns, the
/// tint blends from one planet to the next. Size it to the whole screen —
/// Figma tints behind the status bar too.
class HomeTransitOrbitBackdrop extends StatelessWidget {
  const HomeTransitOrbitBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = HomeTransitOrbitScope.of(context);
    final images = Assets.images.transitOrbit;

    return Stack(
      key: HomeKey.transitOrbitBackdrop,
      fit: StackFit.expand,
      children: [
        _Sky(image: images.backgroundMoon),
        AnimatedBuilder(
          animation: scope.position,
          builder: (context, child) {
            final tint = _tintAt(scope);
            if (tint == null) return const SizedBox.shrink();
            return Opacity(
              opacity: tint.weight,
              child: ColorFiltered(
                key: HomeKey.transitOrbitBackdropTint,
                colorFilter: ColorFilter.mode(tint.color, BlendMode.overlay),
                child: child,
              ),
            );
          },
          child: _Sky(image: images.backgroundPlanet),
        ),
      ],
    );
  }

  /// The planet sky's tint and how much of it shows, blending the two
  /// sections the orbit is between; null while only the Moon's sky shows.
  static ({Color color, double weight})? _tintAt(
    HomeTransitOrbitScopeState scope,
  ) {
    final sections = scope.sections;
    if (sections.isEmpty) return null;
    final last = sections.length - 1;
    final turned = scope.position.value.clamp(0.0, last.toDouble());
    final from = turned.floor();
    final progress = turned - from;
    final fromTint = _tintOf(sections[from].planet.orbitArt);
    final toTint = _tintOf(sections[math.min(from + 1, last)].planet.orbitArt);

    final weight = lerpDouble(
      fromTint == null ? 0 : 1,
      toTint == null ? 0 : 1,
      progress,
    )!;
    if (weight <= 0) return null;
    final color = switch ((fromTint, toTint)) {
      (final from?, final to?) when progress > 0 => Color.lerp(
        from,
        to,
        progress,
      )!,
      (final from?, _) => from,
      (_, final to?) => to,
      _ => null,
    };
    return color == null ? null : (color: color, weight: weight);
  }

  static Color? _tintOf(TransitOrbitPlanetArt? art) {
    if (art == null) return null;
    return art.tint?.withValues(alpha: art.tintOpacity);
  }
}

/// A sky image placed as the Figma frame places it: 490 × 849 design px
/// over a 390 × 849 frame, top-aligned and centred, scaled with the screen
/// width — or its height, on a screen taller than the frame's proportions.
class _Sky extends StatelessWidget {
  const _Sky({required this.image});

  final AssetGenImage image;

  static const _frame = Size(390, 849);
  static const _sky = Size(490, 849);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = math.max(
          constraints.maxWidth / _frame.width,
          constraints.maxHeight / _frame.height,
        );
        final width = _sky.width * scale;
        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              left: (constraints.maxWidth - width) / 2,
              top: 0,
              width: width,
              height: _sky.height * scale,
              // Recorded once; the turn only recomposites its tint layer.
              child: RepaintBoundary(child: image.image(fit: BoxFit.fill)),
            ),
          ],
        );
      },
    );
  }
}
