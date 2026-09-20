import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';

/// The engraved ribbon heading above the Home transit list (Figma
/// `847:8514` → `Frame 18`).
///
/// Figma draws the caption as a `TEXT_PATH` curving along the ribbon's sag.
/// Flutter has no text-on-path primitive and the copy is localized, so the
/// ribbon art ships as an image and [_CurvedTextPainter] lays the localized
/// caption over it one grapheme at a time.
class HomeTransitRibbon extends StatelessWidget {
  const HomeTransitRibbon({required this.title, super.key});

  /// Localized caption drawn along the ribbon's curve.
  final String title;

  /// The ribbon artwork's Figma size; the caption geometry is expressed as
  /// fractions of it so both scale together.
  static const _designSize = Size(233, 112);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      key: HomeKey.transitOverviewBanner,
      header: true,
      label: title,
      child: ExcludeSemantics(
        child: SizedBox(
          width: _designSize.width.w,
          height: _designSize.height.h,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Assets.images.imageTransitOverviewBanner.image(
                fit: BoxFit.contain,
              ),
              CustomPaint(
                painter: _CurvedTextPainter(
                  text: title,
                  style: context.textTheme.body.text2.medium.copyWith(
                    color: context.appColors.text.onPrimary,
                  ),
                  textDirection: Directionality.of(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lays [text] along a shallow arc matching the ribbon's sag.
///
/// Each grapheme is painted separately, rotated to the arc's tangent at its
/// own midpoint, so accented Vietnamese clusters stay intact.
class _CurvedTextPainter extends CustomPainter {
  const _CurvedTextPainter({
    required this.text,
    required this.style,
    required this.textDirection,
  });

  final String text;
  final TextStyle style;
  final TextDirection textDirection;

  /// The caption's geometry, measured off Figma's own render of this node by
  /// fitting a parabola through the glyph tops (see the handoff report).
  /// Expressed as fractions of the ribbon so both scale together.
  ///
  /// The caption arcs *upward* — its middle rides higher than its ends, over
  /// the ribbon's raised centre fold.
  static const _sideInset = 0.125;
  static const _edgeY = 0.50;
  static const _centerY = 0.38;

  @override
  void paint(Canvas canvas, Size size) {
    final left = size.width * _sideInset;
    final right = size.width * (1 - _sideInset);
    final path = Path()
      ..moveTo(left, size.height * _edgeY)
      // A quadratic only reaches halfway to its control point, so the control
      // is pulled twice as far from the ends as the apex should sit.
      ..quadraticBezierTo(
        size.width / 2,
        size.height * (_centerY * 2 - _edgeY),
        right,
        size.height * _edgeY,
      );

    final metric = path.computeMetrics().first;
    final graphemes = text.characters.toList();
    final painters = <TextPainter>[];
    var textWidth = 0.0;
    for (final grapheme in graphemes) {
      final painter = TextPainter(
        text: TextSpan(text: grapheme, style: style),
        textDirection: textDirection,
      )..layout();
      painters.add(painter);
      textWidth += painter.width;
    }
    if (textWidth == 0) return;

    // Centre the run on the arc, and never let it overflow the ribbon.
    final scale = math.min(1.0, metric.length / textWidth);
    var distance = (metric.length - textWidth * scale) / 2;

    for (final painter in painters) {
      final advance = painter.width * scale;
      final tangent = metric.getTangentForOffset(distance + advance / 2);
      if (tangent == null) break;

      canvas
        ..save()
        ..translate(tangent.position.dx, tangent.position.dy)
        ..rotate(tangent.angle);
      // The tangent marks the glyph's midpoint on the baseline; shift up and
      // back so the glyph box is centred on it.
      painter.paint(canvas, Offset(-painter.width / 2, -painter.height));
      canvas.restore();

      distance += advance;
    }
  }

  @override
  bool shouldRepaint(_CurvedTextPainter oldDelegate) =>
      oldDelegate.text != text ||
      oldDelegate.style != style ||
      oldDelegate.textDirection != textDirection;
}
