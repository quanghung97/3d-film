import 'dart:math' as math;

import 'package:astara/presentation/astara_3d/model/astara_3d_timeline.dart';

/// A camera pose resolved from a point along an authored scene flight.
final class Astara3dCameraPose {
  const Astara3dCameraPose({required this.position, required this.focus});

  /// Camera position in scene-world coordinates.
  final Astara3dScenePoint position;

  /// Camera look-at point in scene-world coordinates.
  final Astara3dScenePoint focus;
}

/// Motion used to carry the camera between authored chart shots.
enum Astara3dCameraMotion {
  quadratic,
  arc,
  orbitLeft,
  orbitRight,
  push,
  crane,
  rise,
  slide,
}

/// Progress curve used by a camera flight.
enum Astara3dCameraEasing { smoothstep, cinematic }

/// Resolves a deterministic camera path for a timeline shot.
final class Astara3dCameraFlight {
  const Astara3dCameraFlight({
    required this.from,
    required this.to,
    required this.focusFrom,
    required this.focusTo,
    required this.durationMilliseconds,
    this.controlPoint,
    this.waypoint,
    this.waypointProgress = 0.25,
    this.motion = Astara3dCameraMotion.quadratic,
    this.easing = Astara3dCameraEasing.smoothstep,
    this.preserveFraming = false,
  });

  /// Starting camera position in scene-world coordinates.
  final Astara3dScenePoint from;

  /// Optional quadratic control point in scene-world coordinates.
  final Astara3dScenePoint? controlPoint;

  /// Optional intermediate camera pose for a multi-beat shot.
  final Astara3dCameraPose? waypoint;

  /// Portion of the flight spent reaching [waypoint].
  final double waypointProgress;

  /// Ending camera position in scene-world coordinates.
  final Astara3dScenePoint to;

  /// Starting camera focus in scene-world coordinates.
  final Astara3dScenePoint focusFrom;

  /// Ending camera focus in scene-world coordinates.
  final Astara3dScenePoint focusTo;

  /// Authored duration of the camera move, in milliseconds.
  final int durationMilliseconds;

  /// Cinematic camera move; all coordinates and offsets use scene-world units.
  final Astara3dCameraMotion motion;

  /// Deterministic easing selected for this shot.
  final Astara3dCameraEasing easing;

  /// Keeps the shot's fitted radius fixed while its camera angle drifts.
  final bool preserveFraming;

  /// Returns the camera pose at an absolute timeline position.
  Astara3dCameraPose poseAtTimelinePosition({
    required int positionMilliseconds,
    required int cueStartMilliseconds,
  }) => poseAtProgress(
    progressAtTimelinePosition(
      positionMilliseconds: positionMilliseconds,
      cueStartMilliseconds: cueStartMilliseconds,
    ),
  );

  /// Returns normalized progress for an absolute timeline position.
  double progressAtTimelinePosition({
    required int positionMilliseconds,
    required int cueStartMilliseconds,
  }) {
    final elapsedMilliseconds = positionMilliseconds - cueStartMilliseconds;
    if (durationMilliseconds <= 0) return 1;
    return (elapsedMilliseconds / durationMilliseconds).clamp(0.0, 1.0);
  }

  /// Returns the camera pose at a normalized, clamped flight progress.
  Astara3dCameraPose poseAtProgress(double rawProgress) {
    final progress = rawProgress.clamp(0.0, 1.0);
    final waypoint = this.waypoint;
    late final Astara3dScenePoint position;
    late final Astara3dScenePoint focus;
    if (waypoint == null) {
      final easedProgress = _ease(progress, easing);
      position = switch (motion) {
        Astara3dCameraMotion.quadratic => _quadraticPosition(easedProgress),
        Astara3dCameraMotion.arc ||
        Astara3dCameraMotion.orbitLeft ||
        Astara3dCameraMotion.orbitRight ||
        Astara3dCameraMotion.push ||
        Astara3dCameraMotion.crane ||
        Astara3dCameraMotion.rise ||
        Astara3dCameraMotion.slide => _arcPosition(easedProgress),
      };
      focus = _interpolate(focusFrom, focusTo, easedProgress);
    } else {
      final split = waypointProgress.clamp(0.01, 0.99);
      final firstLeg = progress <= split;
      final legProgress = firstLeg
          ? progress / split
          : (progress - split) / (1 - split);
      final easedLegProgress = _ease(legProgress, easing);
      final legFrom = firstLeg ? from : waypoint.position;
      final legTo = firstLeg ? waypoint.position : to;
      final focusLegFrom = firstLeg ? focusFrom : waypoint.focus;
      final focusLegTo = firstLeg ? waypoint.focus : focusTo;
      position = motion == Astara3dCameraMotion.quadratic
          ? _interpolate(legFrom, legTo, easedLegProgress)
          : _arcPositionBetween(legFrom, legTo, easedLegProgress);
      focus = _interpolate(focusLegFrom, focusLegTo, easedLegProgress);
    }
    return Astara3dCameraPose(position: position, focus: focus);
  }

  /// Returns a bounded, continuously changing camera rest pose for a shot.
  /// Motion offsets use Filament scene-world units; the camera FOV handles fit.
  Astara3dCameraPose restPoseAtProgress(double rawProgress) {
    final progress = _ease(rawProgress.clamp(0.0, 1.0), easing);
    final offsetX = to.x - focusTo.x;
    final offsetY = to.y - focusTo.y;
    final offsetZ = to.z - focusTo.z;
    final horizontalRadius = math.sqrt(offsetX * offsetX + offsetZ * offsetZ);
    final angle = math.atan2(offsetX, offsetZ);
    final angleDelta = switch (motion) {
      Astara3dCameraMotion.orbitLeft => -0.22,
      Astara3dCameraMotion.orbitRight => 0.22,
      Astara3dCameraMotion.arc => -0.18,
      Astara3dCameraMotion.slide => 0.12,
      Astara3dCameraMotion.crane => 0.04,
      Astara3dCameraMotion.rise => -0.04,
      Astara3dCameraMotion.push => 0.02,
      Astara3dCameraMotion.quadratic => 0.05,
    };
    final verticalDrift = switch (motion) {
      Astara3dCameraMotion.crane => 0.28,
      Astara3dCameraMotion.rise => 0.24,
      Astara3dCameraMotion.arc => 0.16,
      Astara3dCameraMotion.slide => 0.08,
      Astara3dCameraMotion.orbitLeft || Astara3dCameraMotion.orbitRight => 0.1,
      Astara3dCameraMotion.push || Astara3dCameraMotion.quadratic => 0,
    };
    final zoom = preserveFraming || motion != Astara3dCameraMotion.push
        ? 1.0
        : 1 - 0.06 * progress;
    final restRadius = horizontalRadius * zoom;
    return Astara3dCameraPose(
      position: Astara3dScenePoint(
        focusTo.x + math.sin(angle + angleDelta * progress) * restRadius,
        focusTo.y + offsetY * zoom + verticalDrift * progress,
        focusTo.z + math.cos(angle + angleDelta * progress) * restRadius,
      ),
      focus: focusTo,
    );
  }

  Astara3dScenePoint _quadraticPosition(double progress) {
    final control = controlPoint;
    if (control == null) return _interpolate(from, to, progress);
    final inverse = 1 - progress;
    return Astara3dScenePoint(
      from.x * (inverse * inverse) +
          control.x * (2 * inverse * progress) +
          to.x * (progress * progress),
      from.y * (inverse * inverse) +
          control.y * (2 * inverse * progress) +
          to.y * (progress * progress),
      from.z * (inverse * inverse) +
          control.z * (2 * inverse * progress) +
          to.z * (progress * progress),
    );
  }

  Astara3dScenePoint _arcPosition(double progress) {
    return _arcPositionBetween(from, to, progress);
  }

  Astara3dScenePoint _arcPositionBetween(
    Astara3dScenePoint from,
    Astara3dScenePoint to,
    double progress,
  ) {
    final fromAngle = math.atan2(from.x, from.z);
    final toAngle = math.atan2(to.x, to.z);
    var angleDelta = toAngle - fromAngle;
    if (angleDelta > math.pi) angleDelta -= math.pi * 2;
    if (angleDelta < -math.pi) angleDelta += math.pi * 2;

    final angularTravel = angleDelta.abs();
    final fromRadius = math.sqrt(from.x * from.x + from.z * from.z);
    final toRadius = math.sqrt(to.x * to.x + to.z * to.z);
    final midFlight = math.sin(progress * math.pi);
    final lift = _arcLift(angularTravel);
    final radialPush = _radialPush(angularTravel);
    final radius = math.max(
      0.001,
      fromRadius * (1 - progress) +
          toRadius * progress +
          radialPush * midFlight,
    );
    final angle = fromAngle + angleDelta * progress;
    return Astara3dScenePoint(
      math.sin(angle) * radius,
      from.y * (1 - progress) + to.y * progress + lift * midFlight,
      math.cos(angle) * radius,
    );
  }

  double _arcLift(double angularTravel) {
    final lift = switch (motion) {
      Astara3dCameraMotion.arc => 1.3,
      Astara3dCameraMotion.orbitLeft || Astara3dCameraMotion.orbitRight => 0.8,
      Astara3dCameraMotion.push => 0.35,
      Astara3dCameraMotion.crane => 1.9,
      Astara3dCameraMotion.rise => 1.35,
      Astara3dCameraMotion.slide => 0.55,
      Astara3dCameraMotion.quadratic => 0,
    };
    return lift + angularTravel * 0.42;
  }

  double _radialPush(double angularTravel) => switch (motion) {
    Astara3dCameraMotion.arc => math.min(1.4, 0.25 + angularTravel * 0.45),
    Astara3dCameraMotion.orbitLeft || Astara3dCameraMotion.orbitRight =>
      math.min(0.9, 0.15 + angularTravel * 0.3),
    Astara3dCameraMotion.push => -math.min(0.85, 0.2 + angularTravel * 0.25),
    Astara3dCameraMotion.crane => 0.1,
    Astara3dCameraMotion.rise => 0.2,
    Astara3dCameraMotion.slide => 0.35,
    Astara3dCameraMotion.quadratic => 0,
  };

  static double _ease(double progress, Astara3dCameraEasing easing) =>
      switch (easing) {
        Astara3dCameraEasing.smoothstep =>
          progress * progress * (3 - 2 * progress),
        Astara3dCameraEasing.cinematic => _cinematicEase(progress),
      };

  /// Matches the 0.45, 0, 0.25, 1 cubic-bezier used for ban-giao camera flights.
  static double _cinematicEase(double x) {
    if (x <= 0 || x >= 1) return x;
    var low = 0.0;
    var high = 1.0;
    for (var index = 0; index < 16; index++) {
      final t = (low + high) / 2;
      if (_cubic(t, 0.45, 0.25) < x) {
        low = t;
      } else {
        high = t;
      }
    }
    return _cubic((low + high) / 2, 0, 1);
  }

  static double _cubic(double t, double firstControl, double secondControl) {
    final inverse = 1 - t;
    return 3 * inverse * inverse * t * firstControl +
        3 * inverse * t * t * secondControl +
        t * t * t;
  }

  static Astara3dScenePoint _interpolate(
    Astara3dScenePoint from,
    Astara3dScenePoint to,
    double progress,
  ) => Astara3dScenePoint(
    from.x * (1 - progress) + to.x * progress,
    from.y * (1 - progress) + to.y * progress,
    from.z * (1 - progress) + to.z * progress,
  );
}
