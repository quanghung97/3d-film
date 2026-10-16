import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';

/// Filtered sky and stellar layers from Figma `2538:21566` / `2504:20025`.
class LifeMapPlanetDetailBackground extends StatelessWidget {
  const LifeMapPlanetDetailBackground({super.key});

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: LayoutBuilder(
      builder: (context, constraints) {
        // Keep the original canvas crop rather than stretching the tiny stars.
        final scale = math.max(
          constraints.maxWidth / 390,
          constraints.maxHeight / 877,
        );
        final left = (constraints.maxWidth - 390 * scale) / 2;
        return Stack(
          children: [
            Positioned(
              left: left - 24 * scale,
              top: 0,
              width: 438 * scale,
              height: 878 * scale,
              child: Assets.images.lifemap.planetDetailBackground.image(
                key: ChartKey.planetBackground,
                fit: BoxFit.fill,
                excludeFromSemantics: true,
              ),
            ),
            Positioned(
              left: left + 320 * scale,
              top: 220 * scale,
              child: Transform.scale(
                scale: scale,
                alignment: Alignment.topLeft,
                child: Assets.images.lifemap.planetDetailBackgroundStar.svg(
                  key: ChartKey.planetBackgroundStar,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}
