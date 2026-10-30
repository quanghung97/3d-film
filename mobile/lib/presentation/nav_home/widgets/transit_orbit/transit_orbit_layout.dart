import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

/// Geometry and motion of the Home transit orbit, in design pixels.
///
/// Positions come from the Figma Home frame (`2174:27943`, orbit group
/// `2174:27972`) and are measured from the orbit's center. The orbit turns
/// by one "slot" per section: a section's offset `d` from the focus is 0 when
/// focused, -1 in the previous slot above, and +1 in the next slot below;
/// fractional offsets are the frames in between.
abstract final class TransitOrbitLayout {
  /// Orbit center measured from the top of the orbit box (the bottom of the
  /// Home header), matching the frame's distance below the status bar.
  static const center = Offset(-50.5, 269.7);

  /// Outer radius of the ring (`Ellipse 7`, 369 × 369, 1px inside stroke).
  static const ringRadius = 184.5;

  static const ringStrokeWidth = 1.0;

  /// Opacity of the ring's white stroke.
  static const ringOpacity = 0.5;

  static const dotSize = 8.0;

  /// Angle between neighbouring slots: the dots sit at -66.43°, 0° and
  /// 66.43° around the center (`Ellipse 9`, `Ellipse 8`, `Ellipse 10`).
  static const slotAngle = 66.43 * math.pi / 180;

  /// Drag distance that turns the orbit by one section.
  static const sectionExtent = 240.0;

  /// A release faster than this, in sections per second, moves one section
  /// whatever the distance dragged.
  static const flickVelocity = 0.8;

  /// Date-label top-left of each slot, from the center.
  static const _previousAnchor = Offset(65.5, -232.5);
  static const _focusAnchor = Offset(201.5, -100.5);
  static const _nextAnchor = Offset(69.5, 183.5);

  /// How far, in radians, a section keeps travelling past a neighbouring
  /// slot while it fades off the arc.
  static const _exitAngle = 50 * math.pi / 180;

  /// Width of the focused slot's content column (`Frame 1000004535`).
  static const focusContentWidth = 228.0;

  /// Width of the next slot's content column (`Frame 1000004536`).
  static const nextContentWidth = 261.0;

  /// Width of the previous slot's title (`Title row` text, two lines).
  static const previousTitleWidth = 166.0;

  /// Sections further than this from the focus are not drawn.
  static const visibleExtent = 1.5;

  /// Where the section at offset [d] draws its date label, from the center.
  ///
  /// Interpolates the slot anchors in polar coordinates so text travels
  /// along an arc around the orbit rather than cutting straight across it.
  static Offset anchorFor(double d) {
    final (radius, angle) = switch (d) {
      < -1 => (
        _polar(_previousAnchor).$1,
        _polar(_previousAnchor).$2 - (-d - 1) * _exitAngle,
      ),
      <= 0 => _lerpPolar(_focusAnchor, _previousAnchor, -d),
      <= 1 => _lerpPolar(_focusAnchor, _nextAnchor, d),
      _ => (
        _polar(_nextAnchor).$1,
        _polar(_nextAnchor).$2 + (d - 1) * _exitAngle,
      ),
    };
    return Offset(radius * math.cos(angle), radius * math.sin(angle));
  }

  /// Where the section at offset [d] puts its dot on the ring.
  static Offset dotFor(double d) {
    final angle = d * slotAngle;
    return Offset(ringRadius * math.cos(angle), ringRadius * math.sin(angle));
  }

  /// Fade applied to a whole section as it travels past a neighbouring slot.
  static double exitFade(double d) =>
      (1 - (d.abs() - 1) / (visibleExtent - 1)).clamp(0.0, 1.0);

  /// Opacity of a section's dot and date label: full when focused, half in
  /// a neighbouring slot (Figma's 50% layers), gone past it.
  static double markerOpacity(double d) =>
      d.abs() <= 1 ? 1 - d.abs() / 2 : exitFade(d) / 2;

  /// Weight of the focused layout. It hands over to the neighbour layout
  /// across the middle of the turn, while both draw their content at the
  /// same shifting point, so the text morphs rather than swaps.
  static double focusWeight(double d) => 1 - _handover(d.abs());

  /// Weight of the previous/next layout.
  static double neighbourWeight(double d) => _handover(d.abs()) * exitFade(d);

  static double _handover(double travel) =>
      Curves.easeInOut.transform(((travel - 0.25) / 0.5).clamp(0.0, 1.0));

  static (double, double) _polar(Offset point) =>
      (point.distance, point.direction);

  static (double, double) _lerpPolar(Offset from, Offset to, double t) {
    final (fromRadius, fromAngle) = _polar(from);
    final (toRadius, toAngle) = _polar(to);
    return (
      lerpDouble(fromRadius, toRadius, t)!,
      lerpDouble(fromAngle, toAngle, t)!,
    );
  }
}

/// How a planet's artwork changes while the orbit turns between two planets.
///
/// The planet never leaves the ring: the outgoing one rotates on the spot as
/// it fades out, and the incoming one rotates into place as it fades in, so
/// the camera reads as circling the planet rather than panning away from it.
@immutable
final class TransitOrbitPlanetMotion {
  const TransitOrbitPlanetMotion({required this.turns, required this.opacity});

  /// Motion for a planet whose section sits at offset [d] from the focus.
  /// Both planets turn the same way the sections travel round the ring.
  factory TransitOrbitPlanetMotion.at(double d) => TransitOrbitPlanetMotion(
    turns: d.clamp(-1.0, 1.0) * _spinTurns,
    // Eased so the two planets overlap mostly opaque mid-turn instead of
    // dipping to a see-through blend.
    opacity: 1 - Curves.easeIn.transform(d.abs().clamp(0.0, 1.0)),
  );

  /// A planet that stays in focus across two sections of its own still
  /// rocks as the orbit turns, so the camera never looks frozen.
  factory TransitOrbitPlanetMotion.within(double progress) =>
      TransitOrbitPlanetMotion(
        turns: _spinTurns / 2 * math.sin(progress * math.pi),
        opacity: 1,
      );

  static const _spinTurns = 30 / 360;

  /// Rotation about the artwork's center, in full turns.
  final double turns;
  final double opacity;
}
