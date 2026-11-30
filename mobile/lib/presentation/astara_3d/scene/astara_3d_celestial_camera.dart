import 'dart:math' as math;

import 'package:astara/presentation/astara_3d/model/astara_3d_timeline.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_camera_flight.dart';

/// Composes shared-scene camera poses for the celestial overview and focus views.
///
/// Scene positions use the chart's convention: 0° points toward -Z and
/// longitude increases clockwise when viewed from above.
abstract final class Astara3dCelestialCamera {
  static const _signCount = 12;
  static const _nakshatraCount = 27;
  static const _fittedOverviewElevationRatio = 0.86;
  static const _overviewBreathingRoomScale = 1.05;

  /// Representative display radii for the persistent celestial layers.
  static const celestialShellRadius = 6.9;
  static const zodiacBandElevationDegrees = 7.5;
  static const nakshatraBandElevationDegrees = 22.5;
  static const planetDisplayRadius = 2.8;
  static const planetDisplayHeight = 0.14;
  static const zodiacInnerRadius = 4.0;
  static const zodiacOuterRadius = 5.2;
  static const zodiacCenterHeight = 0.0;
  static const nakshatraInnerRadius = 5.7;
  static const nakshatraOuterRadius = 6.6;
  static const nakshatraCenterHeight = 1.0;
  static const constellationBackgroundHeight = 1.2;
  static const planetForegroundElevationDegrees = 15.0;

  /// Returns an oblique overview that reveals the depth of the star band.
  ///
  /// [horizontalDistance] is the horizontal fit distance computed with the
  /// previous overview pitch. The tilt retains the existing fit distance.
  static Astara3dCameraPose overviewPose({double horizontalDistance = 15}) {
    if (!horizontalDistance.isFinite ||
        horizontalDistance <= nakshatraOuterRadius) {
      throw ArgumentError.value(horizontalDistance, 'horizontalDistance');
    }
    final fittedDistance =
        horizontalDistance *
        math.sqrt(
          1 + _fittedOverviewElevationRatio * _fittedOverviewElevationRatio,
        );
    final distance = fittedDistance * _overviewBreathingRoomScale;
    const offAxis = 20 * math.pi / 180;
    return Astara3dCameraPose(
      position: Astara3dScenePoint(
        0,
        distance * math.cos(offAxis),
        -distance * math.sin(offAxis),
      ),
      focus: const Astara3dScenePoint(0, 0, 0),
    );
  }

  /// Returns a near-center pose aimed at the curved zodiac belt midpoint.
  static Astara3dCameraPose zodiacSignFocusPose(int signIndex) {
    RangeError.checkValueInInterval(signIndex, 0, _signCount - 1, 'signIndex');
    final longitudeDegrees = (signIndex + 0.5) * 360 / _signCount;
    return Astara3dCameraPose(
      position: _pointAtElevation(
        longitudeDegrees: longitudeDegrees,
        sphericalRadius: 0.5,
        elevationDegrees: zodiacBandElevationDegrees,
      ),
      focus: _pointAtElevation(
        longitudeDegrees: longitudeDegrees,
        sphericalRadius: celestialShellRadius,
        elevationDegrees: zodiacBandElevationDegrees,
      ),
    );
  }

  /// Returns a near-center pose aimed at one curved Nakshatra belt midpoint.
  static Astara3dCameraPose nakshatraFocusPose(int index) {
    RangeError.checkValueInInterval(index, 0, _nakshatraCount - 1, 'index');
    final longitudeDegrees = (index + 0.5) * 360 / _nakshatraCount;
    return Astara3dCameraPose(
      position: _pointAtElevation(
        longitudeDegrees: longitudeDegrees,
        sphericalRadius: 0.5,
        elevationDegrees: nakshatraBandElevationDegrees,
      ),
      focus: _pointAtElevation(
        longitudeDegrees: longitudeDegrees,
        sphericalRadius: celestialShellRadius,
        elevationDegrees: nakshatraBandElevationDegrees,
      ),
    );
  }

  /// Returns a near-center hero pose aimed outward through a chart planet.
  ///
  /// The eye stays at the planet's natal longitude, with a 15-degree pitch
  /// toward the far focus. With [lookLongitudeDegrees] omitted, the view ray
  /// still crosses the planet; a supplied value changes only its far aim.
  static Astara3dCameraPose planetForegroundPose({
    required double longitudeDegrees,
    double planetRadius = planetDisplayRadius,
    double planetHeight = planetDisplayHeight,
    double? lookLongitudeDegrees,
  }) {
    const eyeRadius = 0.25;
    const focusRadius = nakshatraOuterRadius + 0.6;
    if (!planetRadius.isFinite ||
        planetRadius <= eyeRadius ||
        planetRadius >= focusRadius) {
      throw ArgumentError.value(planetRadius, 'planetRadius');
    }
    if (!planetHeight.isFinite) {
      throw ArgumentError.value(planetHeight, 'planetHeight');
    }
    const elevation = planetForegroundElevationDegrees * math.pi / 180;
    final elevationTangent = math.tan(elevation);
    final eyeHeight =
        planetHeight - elevationTangent * (planetRadius - eyeRadius);
    if (lookLongitudeDegrees == null) {
      final focusHeight =
          eyeHeight + elevationTangent * (focusRadius - eyeRadius);
      return _interiorPose(
        longitudeDegrees: longitudeDegrees,
        eyeRadius: eyeRadius,
        eyeHeight: eyeHeight,
        focusRadius: focusRadius,
        focusHeight: focusHeight,
      );
    }

    final natalLongitude = _normalizeLongitude(longitudeDegrees);
    final focusLongitude = _normalizeLongitude(lookLongitudeDegrees);
    final longitudeDifference =
        (focusLongitude - natalLongitude) * math.pi / 180;
    final horizontalFocusDistance = math.sqrt(
      eyeRadius * eyeRadius +
          focusRadius * focusRadius -
          2 * eyeRadius * focusRadius * math.cos(longitudeDifference),
    );
    final focusHeight = eyeHeight + elevationTangent * horizontalFocusDistance;
    return Astara3dCameraPose(
      position: pointAtLongitude(
        longitudeDegrees: natalLongitude,
        radius: eyeRadius,
        height: eyeHeight,
      ),
      focus: pointAtLongitude(
        longitudeDegrees: focusLongitude,
        radius: focusRadius,
        height: focusHeight,
      ),
    );
  }

  /// Maps a longitude and radius into the shared XZ reference plane.
  static Astara3dScenePoint pointAtLongitude({
    required double longitudeDegrees,
    required double radius,
    double height = 0,
  }) {
    if (!radius.isFinite || radius < 0) {
      throw ArgumentError.value(radius, 'radius');
    }
    if (!height.isFinite) throw ArgumentError.value(height, 'height');
    final angle = _normalizeLongitude(longitudeDegrees) * math.pi / 180;
    return Astara3dScenePoint(
      radius * math.sin(angle),
      height,
      -radius * math.cos(angle),
    );
  }

  static Astara3dScenePoint _pointAtElevation({
    required double longitudeDegrees,
    required double sphericalRadius,
    required double elevationDegrees,
  }) {
    final elevation = elevationDegrees * math.pi / 180;
    return pointAtLongitude(
      longitudeDegrees: longitudeDegrees,
      radius: sphericalRadius * math.cos(elevation),
      height: sphericalRadius * math.sin(elevation),
    );
  }

  static Astara3dCameraPose _interiorPose({
    required double longitudeDegrees,
    required double focusRadius,
    required double focusHeight,
    double eyeRadius = 0.35,
    double eyeHeight = -0.15,
  }) {
    return Astara3dCameraPose(
      position: pointAtLongitude(
        longitudeDegrees: longitudeDegrees,
        radius: eyeRadius,
        height: eyeHeight,
      ),
      focus: pointAtLongitude(
        longitudeDegrees: longitudeDegrees,
        radius: focusRadius,
        height: focusHeight,
      ),
    );
  }

  static double _normalizeLongitude(double longitudeDegrees) {
    if (!longitudeDegrees.isFinite) {
      throw ArgumentError.value(longitudeDegrees, 'longitudeDegrees');
    }
    return longitudeDegrees % 360;
  }
}
