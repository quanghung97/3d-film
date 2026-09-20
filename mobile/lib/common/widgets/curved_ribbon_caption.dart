import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// A localized caption laid along the curved writing panel of a ribbon
/// banner image.
///
/// The ribbon art ships as a blank image (the panel's engraved curve is
/// baked into the asset) and [caption] is painted over it one grapheme at a
/// time, following the panel's arc, so Vietnamese diacritic clusters stay
/// intact and a long caption scales down instead of overflowing the panel.
///
/// Shared by the Home transit overview ribbon and the notification detail
/// sheet's ribbon banner: both ribbon assets measure to the same panel
/// geometry (see [RibbonCaptionGeometry]).
class CurvedRibbonCaption extends StatelessWidget {
  const CurvedRibbonCaption({
    required this.caption,
    required this.ribbon,
    required this.width,
    required this.height,
    required this.style,
    this.labelKey,
    super.key,
  });

  /// Localized text drawn along the ribbon's curve.
  final String caption;

  /// Blank ribbon artwork the caption is painted over.
  final AssetGenImage ribbon;

  /// The ribbon's rendered width; the panel geometry is expressed as
  /// fractions of it so both ribbon assets share the same curve.
  final double width;

  /// The ribbon's rendered height.
  final double height;

  /// Resolved caption style. Callers pass their own design-system token
  /// (e.g. `context.textTheme.body.text2.medium`) so this shared widget
  /// doesn't hardcode a typography variant.
  final TextStyle style;

  /// Optional key for the painted caption layer, when a feature needs to
  /// target it independently of the ribbon as a whole.
  final Key? labelKey;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      label: caption,
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ribbon.image(fit: BoxFit.contain, excludeFromSemantics: true),
            ExcludeSemantics(
              key: labelKey,
              child: CustomPaint(
                painter: _RibbonCaptionPainter(
                  caption: caption,
                  style: style,
                  textDirection: Directionality.of(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The ribbon's writing-panel geometry, expressed as fractions of the
/// ribbon's own size so it scales with the artwork.
///
/// Measured directly off both ribbon assets' pixels: the opaque, bright,
/// low-saturation cream panel's largest contiguous run per column, keeping
/// columns at >=85% of the run's peak thickness (this excludes the tapering
/// hanging tails, which otherwise skew the fit), then a quadratic
/// least-squares fit through the run's vertical centreline. Re-measuring
/// independently landed within ~1% of these values on both
/// `image_transit_overview_banner.webp` (466x224) and
/// `notification_detail_ribbon_banner.webp` (699x336) — the two ribbons
/// share one geometry.
///
/// The path follows the panel's *centreline*, not a text baseline: glyphs
/// are painted centred on it, so the curve directly matches what was
/// measured instead of needing a baseline offset.
///
/// The caption arcs *upward* — [centerY] sits above (i.e. numerically below)
/// [edgeY] because the panel's centre rides over the ribbon's raised fold.
abstract final class RibbonCaptionGeometry {
  /// Fraction of the ribbon's width inset from each side to the panel
  /// curve's endpoints.
  static const sideInset = 0.1567;

  /// Panel centreline height (fraction of the ribbon's height) at the
  /// curve's endpoints.
  static const edgeY = 0.4317;

  /// Panel centreline height (fraction of the ribbon's height) at the
  /// curve's midpoint.
  static const centerY = 0.2676;
}

/// One grapheme's resolved placement along the ribbon's curved writing
/// panel.
@immutable
class RibbonCaptionGlyphPlacement {
  const RibbonCaptionGlyphPlacement({
    required this.grapheme,
    required this.center,
    required this.angle,
    required this.scale,
    required this.painter,
    required this.inkHeight,
    required this.inkCenterOffset,
  });

  /// The grapheme cluster painted at this position (may span more than one
  /// UTF-16 code unit, e.g. a Vietnamese diacritic cluster).
  final String grapheme;

  /// The glyph's centre point on the curve, in the painter's local
  /// coordinate space.
  final Offset center;

  /// Rotation applied to the glyph, matching the curve's tangent at
  /// [center].
  final double angle;

  /// Uniform down-scale applied so a long caption never overflows the
  /// panel; `1.0` when the caption already fits.
  final double scale;

  /// The grapheme laid out at its natural (unscaled) size; used to paint
  /// and to derive the glyph's rendered width (`painter.width * scale`).
  final TextPainter painter;

  /// The glyph's *ink* extent (ascent + descent, unscaled) — the font's
  /// own vertical metric, not [painter]'s full line box. A style's `height`
  /// multiplier (e.g. `text3Intrinsic`'s `20.48 / 16`) pads the line box
  /// with extra leading above and below the glyph; that padding isn't ink
  /// and shouldn't count toward how tall the caption actually renders.
  final double inkHeight;

  /// Unscaled vertical offset, from [painter]'s own box top, to the centre
  /// of its ink (`baseline + (descent - ascent) / 2`, measured via
  /// [TextPainter.computeDistanceToActualBaseline] rather than assumed —
  /// leading isn't always split evenly above/below the baseline).
  final double inkCenterOffset;

  /// The glyph's rendered (post-scale) box size, using the ink extent
  /// rather than the padded line box for [Size.height].
  Size get size => Size(painter.width * scale, inkHeight * scale);
}

/// Computes each grapheme's placement along the ribbon's curved writing
/// panel for a ribbon of [size], scaling the whole run down so it never
/// overflows the panel.
///
/// Pure and stateless (no [Canvas]) so the geometry can be asserted directly
/// in tests without rendering.
List<RibbonCaptionGlyphPlacement> computeRibbonCaptionPlacements({
  required String caption,
  required TextStyle style,
  required TextDirection textDirection,
  required Size size,
}) {
  if (caption.trim().isEmpty) return const [];
  final graphemes = caption.characters.toList();

  final left = size.width * RibbonCaptionGeometry.sideInset;
  final right = size.width * (1 - RibbonCaptionGeometry.sideInset);
  final edgeY = size.height * RibbonCaptionGeometry.edgeY;
  final centerY = size.height * RibbonCaptionGeometry.centerY;
  final path = Path()
    ..moveTo(left, edgeY)
    // A quadratic only reaches halfway to its control point, so the control
    // is pulled twice as far from the ends as the apex should sit.
    ..quadraticBezierTo(size.width / 2, centerY * 2 - edgeY, right, edgeY);
  final metric = path.computeMetrics().first;

  // Per-grapheme painters are still needed to paint and rotate each
  // grapheme cluster independently (so accented clusters stay intact), but
  // summing their isolated widths overestimates the caption's true width:
  // laying graphemes out in isolation drops any kerning the font applies
  // between adjacent characters when shaped together, which over-shrinks
  // `scale` and renders the caption squeezed tighter than it needs to be.
  // Measure the true run width once, from the whole caption laid out
  // together, and drive `scale` from that instead.
  final painters = <TextPainter>[];
  for (final grapheme in graphemes) {
    painters.add(
      TextPainter(
        text: TextSpan(text: grapheme, style: style),
        textDirection: textDirection,
      )..layout(),
    );
  }
  final runPainter = TextPainter(
    text: TextSpan(text: caption, style: style),
    textDirection: textDirection,
  )..layout();
  final textWidth = runPainter.width;
  if (textWidth == 0) return const [];

  // Centre the run on the arc, and never let it overflow the panel.
  final scale = math.min(1.0, metric.length / textWidth);
  var distance = (metric.length - textWidth * scale) / 2;

  final placements = <RibbonCaptionGlyphPlacement>[];
  for (var i = 0; i < graphemes.length; i++) {
    final painter = painters[i];
    final advance = painter.width * scale;
    final tangent = metric.getTangentForOffset(distance + advance / 2);
    if (tangent == null) break;

    final lineMetrics = painter.computeLineMetrics().single;
    final baselineFromTop = painter.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    placements.add(
      RibbonCaptionGlyphPlacement(
        grapheme: graphemes[i],
        center: tangent.position,
        angle: tangent.angle,
        scale: scale,
        painter: painter,
        inkHeight: lineMetrics.ascent + lineMetrics.descent,
        inkCenterOffset:
            baselineFromTop + (lineMetrics.descent - lineMetrics.ascent) / 2,
      ),
    );
    distance += advance;
  }
  return placements;
}

/// Paints each of [caption]'s grapheme placements, rotated to the curve's
/// tangent, so accented Vietnamese clusters stay intact.
class _RibbonCaptionPainter extends CustomPainter {
  const _RibbonCaptionPainter({
    required this.caption,
    required this.style,
    required this.textDirection,
  });

  final String caption;
  final TextStyle style;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final placements = computeRibbonCaptionPlacements(
      caption: caption,
      style: style,
      textDirection: textDirection,
      size: size,
    );

    for (final placement in placements) {
      canvas
        ..save()
        ..translate(placement.center.dx, placement.center.dy)
        ..rotate(placement.angle)
        ..scale(placement.scale);
      // The tangent marks the glyph's centre; shift back by half the
      // (unscaled — the canvas is already scaled) glyph width, and by the
      // ink's centre offset (not half the padded line box) vertically.
      placement.painter.paint(
        canvas,
        Offset(-placement.painter.width / 2, -placement.inkCenterOffset),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_RibbonCaptionPainter oldDelegate) =>
      oldDelegate.caption != caption ||
      oldDelegate.style != style ||
      oldDelegate.textDirection != textDirection;
}
