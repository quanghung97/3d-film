import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Paints the gradient ring and glow used by [AppCircularPropgress].
class AppCircularProgressPainter extends CustomPainter {
  AppCircularProgressPainter({
    required this.progress,
    required this.rotationProgress,
    required this.strokeWidth,
    required this.trackColor,
    required this.progressColors,
    required this.glowColor,
    required this.glowBlur,
    required this.startAngle,
    required this.glowStrokeMultiplier,
    required this.progressOpacity,
  });

  final double progress;
  final double rotationProgress;
  final double strokeWidth;
  final Color trackColor;
  final List<Color> progressColors;
  final Color glowColor;
  final double glowBlur;
  final double glowStrokeMultiplier;
  final double progressOpacity;
  final double startAngle;

  @override
  void paint(Canvas canvas, Size size) {
    final normalizedProgress = progress.clamp(0.0, 1.0);
    final center = size.center(Offset.zero);

    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final baseStartRad = _degToRad(startAngle);
    final rotationRad = rotationProgress * 2 * math.pi;
    final startRad = baseStartRad + rotationRad;
    final sweepRad = 2 * math.pi * normalizedProgress;

    _drawTrack(canvas, rect);

    if (normalizedProgress <= 0) return;

    final gradient = SweepGradient(
      startAngle: startRad,
      colors: progressColors,
      stops: const [0.00, 0.25, 0.50, 0.60, 0.7, 0.8, 1.00],
      transform: GradientRotation(startRad),
    );

    _drawProgressGlow(
      canvas: canvas,
      rect: rect,
      startRad: startRad,
      sweepRad: sweepRad,
      gradient: gradient,
    );

    _drawProgress(
      canvas: canvas,
      rect: rect,
      startRad: startRad,
      sweepRad: sweepRad,
    );

    _drawCapGlow(
      canvas: canvas,
      center: center,
      radius: radius,
      angle: startRad,
    );

    _drawCapGlow(
      canvas: canvas,
      center: center,
      radius: radius,
      angle: startRad + sweepRad,
    );
  }

  void _drawTrack(Canvas canvas, Rect rect) {
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = trackColor;

    canvas.drawArc(rect, 0, 2 * math.pi, false, trackPaint);
  }

  void _drawProgressGlow({
    required Canvas canvas,
    required Rect rect,
    required double startRad,
    required double sweepRad,
    required SweepGradient gradient,
  }) {
    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * glowStrokeMultiplier
      ..strokeCap = StrokeCap.round
      ..color = glowColor.withValues(alpha: 0.72)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, glowBlur);

    canvas.drawArc(rect, startRad, sweepRad, false, glowPaint);
  }

  void _drawProgress({
    required Canvas canvas,
    required Rect rect,
    required double startRad,
    required double sweepRad,
  }) {
    const stops = <double>[0.00, 0.25, 0.50, 0.70, 0.84, 0.93, 1.00];

    final segmentCount = math.max(48, (sweepRad * 48).round());
    final segmentSweep = sweepRad / segmentCount;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    for (var i = 0; i < segmentCount; i++) {
      final t = i / (segmentCount - 1);
      final color = _colorAt(t, colors: progressColors, stops: stops);

      paint.color = color;

      canvas.drawArc(
        rect,
        startRad + segmentSweep * i,
        segmentSweep + 0.002,
        false,
        paint,
      );
    }

    _drawSolidCap(
      canvas: canvas,
      rect: rect,
      angle: startRad,
      color: _colorAt(0, colors: progressColors, stops: stops),
    );

    _drawSolidCap(
      canvas: canvas,
      rect: rect,
      angle: startRad + sweepRad,
      color: _colorAt(1, colors: progressColors, stops: stops),
    );
  }

  Color _colorAt(
    double t, {
    required List<Color> colors,
    required List<double> stops,
  }) {
    if (colors.isEmpty) return glowColor;
    if (colors.length == 1) return colors.first;

    final safeT = t.clamp(0.0, 1.0);

    for (var i = 0; i < stops.length - 1; i++) {
      final startStop = stops[i];
      final endStop = stops[i + 1];

      if (safeT >= startStop && safeT <= endStop) {
        final localT = (safeT - startStop) / (endStop - startStop);
        return Color.lerp(colors[i], colors[i + 1], localT)!;
      }
    }

    return colors.last;
  }

  void _drawSolidCap({
    required Canvas canvas,
    required Rect rect,
    required double angle,
    required Color color,
  }) {
    final center = rect.center;
    final radius = rect.width / 2;

    final capCenter = Offset(
      center.dx + math.cos(angle) * radius,
      center.dy + math.sin(angle) * radius,
    );

    final capPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = color;

    canvas.drawCircle(capCenter, strokeWidth / 2, capPaint);
  }

  void _drawCapGlow({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double angle,
  }) {
    final capCenter = Offset(
      center.dx + math.cos(angle) * radius,
      center.dy + math.sin(angle) * radius,
    );

    final glowPaint = Paint()
      ..color = glowColor.withValues(alpha: 0.78)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, glowBlur * 1.2);

    canvas.drawCircle(capCenter, strokeWidth * 1.5, glowPaint);
  }

  double _degToRad(double degree) {
    return degree * math.pi / 180;
  }

  @override
  bool shouldRepaint(covariant AppCircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.rotationProgress != rotationProgress ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.trackColor != trackColor ||
        !listEquals(oldDelegate.progressColors, progressColors) ||
        oldDelegate.glowColor != glowColor ||
        oldDelegate.glowBlur != glowBlur ||
        oldDelegate.startAngle != startAngle ||
        oldDelegate.glowStrokeMultiplier != glowStrokeMultiplier ||
        oldDelegate.progressOpacity != progressOpacity;
  }
}
