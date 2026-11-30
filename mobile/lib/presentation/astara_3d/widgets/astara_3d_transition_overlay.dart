import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_timeline.dart';

/// Adds a restrained pulse around cinematic cuts while the film is playing.
class Astara3dTransitionOverlay extends StatefulWidget {
  const Astara3dTransitionOverlay({
    required this.timeline,
    required this.positionMilliseconds,
    required this.isPlaying,
    super.key,
  });

  /// Chart-derived cue boundaries used to place each pulse.
  final Astara3dTimeline timeline;

  /// Current playback position in milliseconds.
  final int positionMilliseconds;

  /// Whether continuous film playback is active.
  final bool isPlaying;

  @override
  State<Astara3dTransitionOverlay> createState() =>
      _Astara3dTransitionOverlayState();
}

class _Astara3dTransitionOverlayState extends State<Astara3dTransitionOverlay> {
  static const _pulseHalfWidthMilliseconds = 583;
  static const _maximumPlaybackStepMilliseconds = 250;

  int? _suppressedBoundaryMilliseconds;

  @override
  void didUpdateWidget(covariant Astara3dTransitionOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!widget.isPlaying || !identical(widget.timeline, oldWidget.timeline)) {
      _suppressedBoundaryMilliseconds = _nearestBoundaryWithinPulse();
      return;
    }

    final step = widget.positionMilliseconds - oldWidget.positionMilliseconds;
    if (step.abs() > _maximumPlaybackStepMilliseconds) {
      _suppressedBoundaryMilliseconds = _nearestBoundaryWithinPulse();
      return;
    }

    final suppressed = _suppressedBoundaryMilliseconds;
    if (suppressed != null &&
        (widget.positionMilliseconds - suppressed).abs() >
            _pulseHalfWidthMilliseconds) {
      _suppressedBoundaryMilliseconds = null;
    }
  }

  int? _nearestBoundaryWithinPulse() {
    final cues = widget.timeline.cues;
    int? nearest;
    var nearestDistance = _pulseHalfWidthMilliseconds + 1;
    for (var index = 1; index < cues.length; index++) {
      final boundary = cues[index].startMilliseconds;
      final distance = (widget.positionMilliseconds - boundary).abs();
      if (distance < nearestDistance) {
        nearest = boundary;
        nearestDistance = distance;
      }
    }
    return nearestDistance <= _pulseHalfWidthMilliseconds ? nearest : null;
  }

  _TransitionPulse? _pulseAtPosition() {
    if (!widget.isPlaying) return null;

    final cues = widget.timeline.cues;
    _TransitionPulse? nearestPulse;
    var nearestDistance = _pulseHalfWidthMilliseconds + 1;
    for (var index = 1; index < cues.length; index++) {
      final previous = cues[index - 1];
      final next = cues[index];
      final boundary = next.startMilliseconds;
      if (boundary == _suppressedBoundaryMilliseconds) continue;

      final offset = widget.positionMilliseconds - boundary;
      final distance = offset.abs();
      if (distance > _pulseHalfWidthMilliseconds ||
          distance >= nearestDistance) {
        continue;
      }

      final progress =
          (offset + _pulseHalfWidthMilliseconds) /
          (_pulseHalfWidthMilliseconds * 2);
      nearestPulse = _TransitionPulse(
        kind: _kindFor(previous, next),
        progress: progress,
        strength: math.sin(progress * math.pi),
      );
      nearestDistance = distance;
    }
    return nearestPulse;
  }

  _TransitionKind _kindFor(
    Astara3dTimelineCue previous,
    Astara3dTimelineCue next,
  ) {
    if ((previous.kind == Astara3dCueKind.opening &&
            next.kind == Astara3dCueKind.overview) ||
        next.kind == Astara3dCueKind.closing) {
      return _TransitionKind.navyDip;
    }
    if (next.kind == Astara3dCueKind.lifePeriod ||
        previous.kind == Astara3dCueKind.lifePeriod) {
      return _TransitionKind.dayNight;
    }
    if (next.kind == Astara3dCueKind.aspect ||
        previous.kind == Astara3dCueKind.aspect) {
      return _TransitionKind.streak;
    }
    if (next.kind == Astara3dCueKind.ascendant) {
      return _TransitionKind.iris;
    }
    if (previous.kind == Astara3dCueKind.opening) {
      return _TransitionKind.flare;
    }
    return _TransitionKind.sweep;
  }

  @override
  Widget build(BuildContext context) {
    final pulse = _pulseAtPosition();
    if (pulse == null) return const SizedBox.shrink();

    return Positioned.fill(
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: pulse.strength),
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          builder: (context, strength, _) => _buildPulse(
            kind: pulse.kind,
            strength: strength,
            progress: pulse.progress,
          ),
        ),
      ),
    );
  }

  Widget _buildPulse({
    required _TransitionKind kind,
    required double strength,
    required double progress,
  }) {
    if (strength <= 0.005) return const SizedBox.expand();

    return switch (kind) {
      _TransitionKind.navyDip => ColoredBox(
        color: Color.fromRGBO(4, 8, 22, 0.48 * strength),
      ),
      _TransitionKind.flare => Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: Color.fromRGBO(5, 10, 25, 0.08 * strength)),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-0.16, 0.02),
                radius: 1.1,
                colors: [
                  Color.fromRGBO(174, 204, 255, 0.2 * strength),
                  Color.fromRGBO(77, 117, 201, 0.08 * strength),
                  Colors.transparent,
                ],
                stops: const [0, 0.44, 1],
              ),
            ),
          ),
        ],
      ),
      _TransitionKind.sweep => Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: Color.fromRGBO(5, 10, 25, 0.035 * strength)),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-1 + progress * 2, -1),
                end: Alignment(progress * 2, 1),
                colors: [
                  Colors.transparent,
                  Color.fromRGBO(180, 205, 255, 0.11 * strength),
                  Colors.transparent,
                ],
                stops: const [0.42, 0.5, 0.58],
              ),
            ),
          ),
        ],
      ),
      _TransitionKind.streak => LayoutBuilder(
        builder: (context, constraints) {
          final height = constraints.maxHeight;
          final blurRadius = height * 0.004;
          return Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: Color.fromRGBO(5, 10, 25, 0.24 * strength)),
              Align(
                alignment: const Alignment(0, -0.04),
                child: FractionallySizedBox(
                  widthFactor: 1,
                  heightFactor: 0.002 + 0.009 * strength,
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(
                      sigmaX: blurRadius,
                      sigmaY: blurRadius,
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Color.fromRGBO(220, 235, 255, 0.3 * strength),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
      _TransitionKind.dayNight => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(-1 + progress * 2 - 0.65, 0),
            end: Alignment(-1 + progress * 2 + 0.65, 0),
            colors: [
              Colors.transparent,
              Color.fromRGBO(1, 2, 8, 0.72 * strength),
              Colors.transparent,
            ],
            stops: const [0, 0.5, 1],
          ),
        ),
      ),
      _TransitionKind.iris => DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-0.16, 0.02),
            radius: 1.35,
            colors: [
              Colors.transparent,
              Colors.transparent,
              Color.fromRGBO(2, 3, 10, 0.92 * strength),
              Color.fromRGBO(2, 3, 10, 0.92 * strength),
            ],
            stops: [0, 0.84 * (1 - strength), 0.84 * (1 - strength) + 0.12, 1],
          ),
        ),
      ),
    };
  }
}

enum _TransitionKind { navyDip, flare, sweep, streak, dayNight, iris }

final class _TransitionPulse {
  const _TransitionPulse({
    required this.kind,
    required this.progress,
    required this.strength,
  });

  final _TransitionKind kind;
  final double progress;
  final double strength;
}
