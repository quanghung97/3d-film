import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/core/theme/app_typography.dart';

class AppLoading extends StatelessWidget {
  final double size;
  final Color? glowColor;

  const AppLoading({super.key, this.size = 70, this.glowColor});

  // show function
  static Future<void> show() async {
    await showDialog(
      context: rootNavigatorKey.currentContext!,
      barrierDismissible: false,
      builder: (context) => const Center(child: AppLoading()),
    );
  }

  // hide function
  static Future<void> dismiss(BuildContext context) async {
    if (Navigator.of(rootNavigatorKey.currentContext!).canPop()) {
      Navigator.of(rootNavigatorKey.currentContext!).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Expanded(child: Center(child: AppCircularPropgress())),
        if (kDebugMode)
          TextButton(
            onPressed: () => AppLoading.dismiss(context),
            child: Text(
              'Hide loading',
              style: AppTypography.of(context).body.regular.bold.copyWith(
                color: glowColor ?? context.appColors.action.link,
              ),
            ),
          ),
      ],
    );
  }
}

class AppCircularPropgress extends StatefulWidget {
  const AppCircularPropgress({
    super.key,
    this.progress,
    this.size = 40,
    this.strokeWidth = 2,
    this.trackColor,
    this.progressColors,
    this.glowColor,
    this.glowBlur = 16,
    this.glowStrokeMultiplier = 1.55,
    this.progressOpacity = 0.88,
    this.startAngle = -90,
    this.repeatDuration = const Duration(milliseconds: 1000),
    this.progressAnimationDuration = const Duration(milliseconds: 450),
  });

  final double? progress;

  final double size;
  final double strokeWidth;
  final Color? trackColor;
  final List<Color>? progressColors;
  final Color? glowColor;
  final double glowBlur;
  final double glowStrokeMultiplier;
  final double progressOpacity;
  final double startAngle;
  final Duration repeatDuration;
  final Duration progressAnimationDuration;

  @override
  State<AppCircularPropgress> createState() => _AppCircularPropgressState();
}

class _AppCircularPropgressState extends State<AppCircularPropgress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  Animation<double>? _progressAnimation;
  double _currentProgress = 0;

  bool get _isRepeating => widget.progress == null;

  double get _normalizedProgress {
    return widget.progress?.clamp(0.0, 1.0) ?? 0.7;
  }

  @override
  void initState() {
    super.initState();

    _currentProgress = _normalizedProgress;

    _controller = AnimationController(
      vsync: this,
      duration: _isRepeating
          ? widget.repeatDuration
          : widget.progressAnimationDuration,
    );

    if (_isRepeating) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant AppCircularPropgress oldWidget) {
    super.didUpdateWidget(oldWidget);

    final wasRepeating = oldWidget.progress == null;
    final isRepeating = widget.progress == null;

    if (isRepeating) {
      _controller.duration = widget.repeatDuration;

      if (!wasRepeating || !_controller.isAnimating) {
        _controller
          ..stop()
          ..reset()
          ..repeat();
      }

      return;
    }

    final targetProgress = _normalizedProgress;

    _controller
      ..stop()
      ..duration = widget.progressAnimationDuration;

    if (wasRepeating) {
      _currentProgress = 0;
    } else {
      _currentProgress = _progressAnimation?.value ?? _currentProgress;
    }

    if (_currentProgress == targetProgress) {
      return;
    }

    _progressAnimation = Tween<double>(
      begin: _currentProgress,
      end: targetProgress,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller
      ..reset()
      ..forward().whenCompleteOrCancel(() {
        _currentProgress = targetProgress;
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final progressColors =
        widget.progressColors ??
        [
          for (final alpha in [0.2, 0.35, 0.5, 0.65, 0.8, 0.9, 1.0])
            colors.action.link.withValues(alpha: alpha),
        ];
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, _) {
          final progress = _isRepeating
              ? 0.7
              : (_progressAnimation?.value ?? _currentProgress);

          return CustomPaint(
            painter: _OtiaCircularProgressPainter(
              progress: progress.clamp(0.0, 1.0),
              rotationProgress: _isRepeating ? _controller.value : 0,
              strokeWidth: widget.strokeWidth,
              trackColor:
                  widget.trackColor ??
                  colors.text.primary.withValues(alpha: 0.12),
              progressColors: progressColors,
              glowColor: widget.glowColor ?? colors.action.link,
              glowBlur: widget.glowBlur,
              glowStrokeMultiplier: widget.glowStrokeMultiplier,
              progressOpacity: widget.progressOpacity,
              startAngle: widget.startAngle,
            ),
          );
        },
      ),
    );
  }
}

class _OtiaCircularProgressPainter extends CustomPainter {
  _OtiaCircularProgressPainter({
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
  bool shouldRepaint(covariant _OtiaCircularProgressPainter oldDelegate) {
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
