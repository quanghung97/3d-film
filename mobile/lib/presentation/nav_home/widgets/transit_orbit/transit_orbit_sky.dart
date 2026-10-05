import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// A sky image placed as the Figma frame places it: 490 × 849 design px
/// over a 390 × 849 frame, top-aligned and centred, scaled with the screen
/// width — or its height, on a screen taller than the frame's proportions.
class TransitOrbitSky extends StatelessWidget {
  const TransitOrbitSky({required this.image, super.key});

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
