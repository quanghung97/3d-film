import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/loading/widgets/app_circular_progress_painter.dart';
import 'package:lifelight/core/theme/app_colors.dart';

/// An animated circular progress indicator with an optional determinate value.
///
/// The historical `Propgress` spelling is retained for API compatibility.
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
    final progressColor = Color.lerp(
      colors.action.link,
      colors.text.base.white,
      0.35,
    )!;
    final progressColors =
        widget.progressColors ??
        [
          for (final alpha in [0.2, 0.35, 0.5, 0.65, 0.8, 0.9, 1.0])
            progressColor.withValues(alpha: alpha),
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
            painter: AppCircularProgressPainter(
              progress: progress.clamp(0.0, 1.0),
              rotationProgress: _isRepeating ? _controller.value : 0,
              strokeWidth: widget.strokeWidth,
              trackColor:
                  widget.trackColor ??
                  colors.text.primary.withValues(alpha: 0.12),
              progressColors: progressColors,
              glowColor: widget.glowColor ?? progressColor,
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
