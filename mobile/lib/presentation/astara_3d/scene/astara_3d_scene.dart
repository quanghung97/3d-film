import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart' hide Texture, Viewport;
import 'package:flutter/services.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/planet_transit_result.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_chart.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_layers.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_timeline.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_asset_fit.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_camera_flight.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_camera_framing.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_celestial_band_geometry.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_celestial_camera.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_conjunction_geometry.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_coordinates.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_demo_camera.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_demo_layout.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_film_constellation_geometry.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_film_wheel_geometry.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_nakshatra_constellations.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_nakshatra_geometry.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_nakshatra_relic_assets.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_natal_nakshatra_framing.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_natal_orbit_geometry.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_node_accretion_geometry.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_node_glow_geometry.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_sky_dome.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_zodiac_glyph_geometry.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_zodiac_signature_geometry.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_zodiac_wheel_geometry.dart';
import 'package:thermion_flutter/thermion_flutter.dart';

/// Compile-time source switch for the experimental imported inner glyphs.
abstract final class Astara3dZodiacGlyphAssetSource {
  static const source = String.fromEnvironment(
    'ASTARA_3D_ZODIAC_GLYPH_SOURCE',
    defaultValue: 'procedural',
  );
  static const useGlbExperiment = source == 'glb-experiment';
  static const diagnosticsEnabled = bool.fromEnvironment(
    'ASTARA_3D_ZODIAC_GLYPH_DIAGNOSTICS',
  );
  static const fillLightChannelEnabled = bool.fromEnvironment(
    'ASTARA_3D_ZODIAC_GLYPH_FILL_LIGHT_ENABLED',
    defaultValue: true,
  );
  static const experimentFillLightIntensity = 100000.0;
  static const assetPath = 'assets/astara_3d/zodiac_glyphs_centered.glb';
  static const experimentFillLightChannel = 1;
  static Map<String, Object?>? _latestDiagnostics;
  static Map<String, Object?>? get latestDiagnostics => _latestDiagnostics;
  static const nodeNames = <String>[
    'Zodiac_Aries',
    'Zodiac_Taurus',
    'Zodiac_Gemini',
    'Zodiac_Cancer',
    'Zodiac_Leo',
    'Zodiac_Virgo',
    'Zodiac_Libra',
    'Zodiac_Scorpio',
    'Zodiac_Sagittarius',
    'Zodiac_Capricorn',
    'Zodiac_Aquarius',
    'Zodiac_Pisces',
  ];

  static double fitScaleForBounds({
    required double localWidth,
    required double localHeight,
  }) {
    if (!localWidth.isFinite || localWidth <= 0) {
      throw ArgumentError.value(localWidth, 'localWidth');
    }
    if (!localHeight.isFinite || localHeight <= 0) {
      throw ArgumentError.value(localHeight, 'localHeight');
    }
    final widthScale =
        Astara3dZodiacGlyphGeometry.interiorGlyphWidth / localWidth;
    final heightScale =
        Astara3dZodiacGlyphGeometry.interiorGlyphHeight / localHeight;
    return math.min(widthScale, heightScale);
  }

  /// Maps each canonical sign node to its index in the GLB child list.
  static Map<int, int> childIndicesBySign(List<String?> childNames) {
    final signIndexByName = <String, int>{
      for (var index = 0; index < nodeNames.length; index++)
        nodeNames[index]: index,
    };
    final indices = <int, int>{};
    for (var childIndex = 0; childIndex < childNames.length; childIndex++) {
      final name = childNames[childIndex];
      final signIndex = signIndexByName[name];
      if (signIndex == null) {
        throw StateError(
          'Unknown zodiac glyph node "${name ?? '<unnamed>'}" in '
          'the experimental GLB.',
        );
      }
      if (indices.containsKey(signIndex)) {
        throw StateError(
          'Duplicate zodiac glyph node "$name" in the experimental GLB.',
        );
      }
      indices[signIndex] = childIndex;
    }
    if (indices.length != nodeNames.length) {
      final missing = [
        for (var signIndex = 0; signIndex < nodeNames.length; signIndex++)
          if (!indices.containsKey(signIndex)) nodeNames[signIndex],
      ];
      throw StateError(
        'Missing zodiac glyph nodes in the experimental GLB: '
        '${missing.join(', ')}.',
      );
    }
    return indices;
  }

  static void _clearDiagnostics() {
    _latestDiagnostics = null;
  }

  static void _publishDiagnostics(Map<String, Object?> diagnostics) {
    _latestDiagnostics = Map<String, Object?>.unmodifiable(diagnostics);
  }
}

/// Layer visibility state for one film cue or exploration overview.
final class Astara3dSceneVisibility {
  const Astara3dSceneVisibility({
    required this.planets,
    required this.zodiac,
    required this.interiorZodiacGlyphs,
    required this.chartDetails,
    required this.planarGuides,
    required this.aspectFocus,
    required this.heroEarth,
    this.interiorZodiacGlyphSignIndex,
    this.chartPlanetGlows = true,
    this.signFocusLeaderLinks = true,
    this.transitPlanetGlows = true,
    this.transitPlanetIndicators = true,
    this.saturnModelRings = true,
    this.nodeAccretionRings = true,
    this.transitOrbit = true,
  });

  /// Creates the layer state for the current timeline cue.
  factory Astara3dSceneVisibility.forCue(
    Astara3dTimelineCue? cue, {
    bool hasAspectFocusTargets = true,
    bool isSelectedExploreAspect = false,
    bool hasInteriorFocus = false,
    bool hasNakshatraFocus = false,
    bool isPlanetFocus = false,
    int? signFocusIndex,
  }) {
    final isOpening = cue?.kind == Astara3dCueKind.opening;
    final isAspectFocus =
        (cue?.kind == Astara3dCueKind.aspect || isSelectedExploreAspect) &&
        hasAspectFocusTargets;
    final zodiacVisible =
        isAspectFocus ||
        (!isOpening && !isAspectFocus) ||
        cue?.id == 'opening-zodiac';
    final isSignFocus = hasInteriorFocus && signFocusIndex != null;
    final interiorZodiacGlyphSignIndex = hasInteriorFocus && !hasNakshatraFocus
        ? signFocusIndex
        : null;
    return Astara3dSceneVisibility(
      planets:
          (!isOpening && !isAspectFocus) || cue?.id == 'opening-solar-system',
      zodiac: zodiacVisible,
      interiorZodiacGlyphs: zodiacVisible && !hasNakshatraFocus,
      interiorZodiacGlyphSignIndex: interiorZodiacGlyphSignIndex,
      chartPlanetGlows: zodiacVisible,
      signFocusLeaderLinks: !isSignFocus,
      transitPlanetGlows: zodiacVisible,
      transitPlanetIndicators: zodiacVisible && !isSignFocus,
      saturnModelRings: !isSignFocus,
      nodeAccretionRings: !isSignFocus,
      transitOrbit:
          zodiacVisible && !isSignFocus && !hasNakshatraFocus && !isPlanetFocus,
      chartDetails: !isOpening && !isAspectFocus,
      planarGuides: !hasInteriorFocus,
      aspectFocus: isAspectFocus,
      heroEarth: cue?.id == 'opening-earth',
    );
  }

  /// Whether chart planets should be visible.
  final bool planets;

  /// Whether zodiac markers should be visible.
  final bool zodiac;

  /// Whether the inner-facing zodiac glyph meshes should be visible.
  final bool interiorZodiacGlyphs;

  /// Sign-only inner glyph filter when the explorer focuses one sign.
  final int? interiorZodiacGlyphSignIndex;

  /// Whether chart planet halos should be shown.
  final bool chartPlanetGlows;

  /// Whether camera-facing links should connect sign diagrams to the wheel.
  final bool signFocusLeaderLinks;

  /// Whether the soft transit planet halos should be shown.
  final bool transitPlanetGlows;

  /// Whether transit planets' thin equatorial indicator rings should be shown.
  final bool transitPlanetIndicators;

  /// Whether the Saturn model's textured ring meshes should be shown.
  final bool saturnModelRings;

  /// Whether Rahu and Ketu's decorative accretion rings should be shown.
  final bool nodeAccretionRings;

  /// Whether the decorative transit orbit should be shown.
  final bool transitOrbit;

  /// Whether houses and ascendant details should be visible.
  final bool chartDetails;

  /// Whether the legacy flat dials and guides should remain visible.
  final bool planarGuides;

  /// Whether a focused aspect's source, house and connecting line should show.
  final bool aspectFocus;

  /// Whether the opening Earth hero should be visible.
  final bool heroEarth;
}

/// Resolves a chart cue's focus point, falling back to the scene overview.
abstract final class Astara3dSceneFocus {
  static ({int index, double distance})? hitTestNakshatraConstellations({
    required Vector3 rayOrigin,
    required Vector3 rayDirection,
  }) {
    ({int index, double distance})? nearest;
    for (final pattern in Astara3dNakshatraConstellations.patterns) {
      final points = List<Vector3>.generate(pattern.points.length, (index) {
        final point = Astara3dNakshatraGeometry.overviewStarPosition(
          pattern.index,
          index,
        );
        return Vector3(point.$1, point.$2, point.$3);
      });
      void consider(double? distance) {
        if (distance != null &&
            distance > 0 &&
            (nearest == null || distance < nearest!.distance)) {
          nearest = (index: pattern.index, distance: distance);
        }
      }

      for (var pointIndex = 0; pointIndex < points.length; pointIndex++) {
        if (pattern.hiddenPointIndices.contains(pointIndex)) continue;
        consider(
          _raySphereDistance(
            rayOrigin,
            rayDirection,
            points[pointIndex],
            0.055,
          ),
        );
      }
      for (var edgeIndex = 0; edgeIndex < pattern.edges.length; edgeIndex++) {
        final path = Astara3dNakshatraGeometry.overviewEdgePath(
          pattern.index,
          edgeIndex,
        );
        for (var segment = 0; segment < path.length - 1; segment++) {
          final a = path[segment];
          final b = path[segment + 1];
          consider(
            _raySegmentDistance(
              rayOrigin,
              rayDirection,
              Vector3(a.$1, a.$2, a.$3),
              Vector3(b.$1, b.$2, b.$3),
              0.035,
            ),
          );
        }
      }
    }
    return nearest;
  }

  static double? _raySphereDistance(
    Vector3 origin,
    Vector3 direction,
    Vector3? center,
    double radius,
  ) {
    if (center == null) return null;
    final offset = origin - center;
    final projection = offset.dot(direction);
    final constant = offset.dot(offset) - radius * radius;
    final discriminant = projection * projection - constant;
    if (discriminant < 0) return null;
    final nearDistance = -projection - math.sqrt(discriminant);
    if (nearDistance > 0) return nearDistance;
    final farDistance = -projection + math.sqrt(discriminant);
    return farDistance > 0 ? farDistance : null;
  }

  static double? _raySegmentDistance(
    Vector3 origin,
    Vector3 direction,
    Vector3 start,
    Vector3 end,
    double radius,
  ) {
    final segment = end - start;
    final offset = origin - start;
    final segmentLengthSquared = segment.dot(segment);
    if (segmentLengthSquared < 0.000001) {
      return _raySphereDistance(origin, direction, start, radius);
    }
    final directionSegment = direction.dot(segment);
    final directionOffset = direction.dot(offset);
    final segmentOffset = segment.dot(offset);
    final denominator =
        segmentLengthSquared - directionSegment * directionSegment;
    var segmentProgress = denominator.abs() < 0.000001
        ? (segmentOffset / segmentLengthSquared)
        : (segmentOffset - directionSegment * directionOffset) / denominator;
    segmentProgress = segmentProgress.clamp(0.0, 1.0);
    var rayDistance = directionSegment * segmentProgress - directionOffset;
    if (rayDistance < 0) {
      rayDistance = 0;
      segmentProgress = (segmentOffset / segmentLengthSquared).clamp(0.0, 1.0);
    }
    final rayPoint = origin + direction * rayDistance;
    final segmentPoint = start + segment * segmentProgress;
    final separation = rayPoint - segmentPoint;
    return separation.dot(separation) <= radius * radius ? rayDistance : null;
  }

  static bool diagramFitsAboveZodiac({
    required Rect diagramBounds,
    required Rect zodiacBounds,
    required double gap,
  }) => diagramBounds.bottom + gap <= zodiacBounds.top + 0.001;

  static double planetSignLookLongitude(double longitudeDegrees) {
    final longitude = longitudeDegrees % 360;
    final signCenter = (longitude / 30).floor() * 30 + 15;
    return (longitude + signCenter) / 2;
  }

  static List<Vector3> zodiacBandOutline(int signIndex) {
    RangeError.checkValueInInterval(signIndex, 0, 11, 'signIndex');
    const radius = Astara3dCelestialCamera.celestialShellRadius;
    return [
      for (var longitudeStep = 0; longitudeStep <= 6; longitudeStep++)
        for (final elevationDegrees in [0.0, 15.0])
          (() {
            final latitude = elevationDegrees * math.pi / 180;
            final longitude =
                (signIndex * 30 + longitudeStep * 5) * math.pi / 180;
            final horizontal = radius * math.cos(latitude);
            return Vector3(
              horizontal * math.sin(longitude),
              radius * math.sin(latitude),
              -horizontal * math.cos(longitude),
            );
          })(),
    ];
  }

  static bool showNatalOrbits({
    required bool planarGuides,
    required double cameraDistance,
  }) => planarGuides && cameraDistance >= 1.0;
  static bool showFlatBandDials({
    required bool isExploring,
    required String? selectedTargetId,
  }) => true;
  static bool showFlatZodiacDisk({
    required bool planarGuides,
    required bool isExploring,
    required String? selectedTargetId,
    required double cameraDistance,
  }) => planarGuides && isExploring && cameraDistance >= 1.0;
  static bool showCurvedZodiacWall({
    required bool isExploring,
    required bool hasInteriorFocus,
    required double cameraDistance,
  }) => !isExploring;
  static bool acceptsTapTarget(
    String? targetId, {
    required Iterable<String> registeredTargetIds,
  }) {
    if (targetId == null) return false;
    if (registeredTargetIds.contains(targetId)) return true;
    const prefix = 'nakshatra-';
    if (!targetId.startsWith(prefix)) return false;
    final index = int.tryParse(targetId.substring(prefix.length));
    return index != null &&
        index >= 0 &&
        index < nakshatraSectorCount &&
        targetId == '$prefix$index';
  }

  static const int nakshatraSectorCount = 27;
  static const nakshatraFocusHaloRevealDuration = Duration(milliseconds: 160);
  static const nakshatraFocusCoreRevealDelay = Duration(milliseconds: 100);
  static const nakshatraFocusCoreRevealDuration = Duration(milliseconds: 200);
  static const nakshatraFocusPointGlowRevealDelay = Duration(milliseconds: 220);
  static const nakshatraFocusPointGlowRevealDuration = Duration(
    milliseconds: 200,
  );
  static const double nakshatraBandThickness = 0.18;
  static const double constellationBackgroundElevationOffset = 0.3;
  static const double nakshatraSelectionOpacity = 0.78;
  static const double nakshatraSelectionRimInnerInset = 0.05;
  static const double nakshatraSelectionRimWidth = 0.02;
  static const double nakshatraSelectionRimHeightOffset = 0.012;
  static const double zodiacSectorBaseOpacity = 0.08;
  static const double zodiacSectorFocusOpacity = 0.025;
  static const double zodiacSectorDimOpacity = 0.01;
  static const double zodiacSectorPlanetFocusOpacity = 0.02;
  static const double zodiacSectorPlanetDimOpacity = 0.01;

  static int? signIndexForTarget(String? targetId) {
    if (targetId == null) return null;
    for (final sign in ZodiacSign.values.take(12)) {
      if ('sign-${sign.name.toLowerCase()}' == targetId) return sign.index;
    }
    return null;
  }

  static bool showsGlobalNakshatraMap({
    required bool zodiacVisible,
    required int? selectedNakshatraIndex,
    int? signFocusIndex,
    bool planarVedicMap = false,
  }) =>
      zodiacVisible &&
      (planarVedicMap ||
          (selectedNakshatraIndex == null && signFocusIndex == null));

  static ({double halo, double core, double pointGlows})
  nakshatraFocusRevealOpacities(Duration elapsed) {
    double progress(Duration delay, Duration duration) {
      final value =
          ((elapsed.inMicroseconds - delay.inMicroseconds) /
                  duration.inMicroseconds)
              .clamp(0.0, 1.0)
              .toDouble();
      return value * value * (3 - 2 * value);
    }

    return (
      halo: progress(Duration.zero, nakshatraFocusHaloRevealDuration),
      core: progress(
        nakshatraFocusCoreRevealDelay,
        nakshatraFocusCoreRevealDuration,
      ),
      pointGlows: progress(
        nakshatraFocusPointGlowRevealDelay,
        nakshatraFocusPointGlowRevealDuration,
      ),
    );
  }

  static bool matchesNakshatraFocus({
    required String expectedTargetId,
    required int expectedIndex,
    required String? selectedTargetId,
    required int? selectedIndex,
  }) => expectedTargetId == selectedTargetId && expectedIndex == selectedIndex;

  static ({int? signFocusIndex, int? vedicSignIndex}) resolveSignFocus({
    required AstrologyMode chartMode,
    required bool isExploring,
    required String? selectedTargetId,
  }) {
    final signFocusIndex = isExploring
        ? signIndexForTarget(selectedTargetId)
        : null;
    return (
      signFocusIndex: signFocusIndex,
      vedicSignIndex: chartMode == AstrologyMode.vedic ? signFocusIndex : null,
    );
  }

  /// Reveals prepared incoming art before retiring outgoing focus.
  ///
  /// If preparation returns false, the caller must have shown the sector
  /// fallback; the constellation reveal is skipped, but the current handoff
  /// may still retire the outgoing focus.
  static Future<bool> runNakshatraFocusHandoff({
    required bool Function() isCurrent,
    required Future<bool> Function() prepareIncoming,
    required Future<void> Function() revealIncoming,
    required Future<void> Function() hideOutgoing,
  }) async {
    if (!isCurrent()) return false;
    final prepared = await prepareIncoming();
    if (!isCurrent()) return false;
    if (prepared) {
      await revealIncoming();
      if (!isCurrent()) return false;
    }
    await hideOutgoing();
    return isCurrent();
  }

  static Geometry nakshatraSelectionRimGeometry(int index) {
    RangeError.checkValueInInterval(
      index,
      0,
      nakshatraSectorCount - 1,
      'index',
    );
    const bandInnerRadius = Astara3dCelestialCamera.nakshatraInnerRadius;
    const bandOuterRadius = Astara3dCelestialCamera.nakshatraOuterRadius;
    const rimInnerRadius = bandInnerRadius + nakshatraSelectionRimInnerInset;
    const rimOuterRadius = rimInnerRadius + nakshatraSelectionRimWidth;
    const boundaryOuterRadius =
        bandOuterRadius - nakshatraSelectionRimInnerInset;
    const sectorSpan = math.pi * 2 / nakshatraSectorCount;
    final startAngle = index * sectorSpan;
    final vertices = <double>[];
    final normals = <double>[];
    final indices = <int>[];

    (double, double) point(double angle, double radius) =>
        (radius * math.sin(angle), -radius * math.cos(angle));

    void addTopQuad(
      (double, double) firstPoint,
      (double, double) secondPoint,
      (double, double) thirdPoint,
      (double, double) fourthPoint,
    ) {
      final first = vertices.length ~/ 3;
      for (final vertex in [firstPoint, secondPoint, thirdPoint, fourthPoint]) {
        vertices.addAll([vertex.$1, 0, vertex.$2]);
        normals.addAll([0, 1, 0]);
      }
      indices.addAll([
        first,
        first + 1,
        first + 2,
        first,
        first + 2,
        first + 3,
      ]);
    }

    for (var segment = 0; segment < 12; segment++) {
      final fromAngle = startAngle + sectorSpan * segment / 12;
      final toAngle = startAngle + sectorSpan * (segment + 1) / 12;
      addTopQuad(
        point(fromAngle, rimInnerRadius),
        point(toAngle, rimInnerRadius),
        point(toAngle, rimOuterRadius),
        point(fromAngle, rimOuterRadius),
      );
    }

    const ribHalfAngle =
        nakshatraSelectionRimWidth /
        (2 * (rimInnerRadius + boundaryOuterRadius) / 2);
    void addBoundaryRib(double angle) {
      addTopQuad(
        point(angle - ribHalfAngle, rimInnerRadius),
        point(angle + ribHalfAngle, rimInnerRadius),
        point(angle + ribHalfAngle, boundaryOuterRadius),
        point(angle - ribHalfAngle, boundaryOuterRadius),
      );
    }

    addBoundaryRib(startAngle);
    addBoundaryRib(startAngle + sectorSpan);
    return Geometry(
      Float32List.fromList(vertices),
      indices,
      normals: Float32List.fromList(normals),
    );
  }

  static double zodiacSectorOpacity({
    required int sectorIndex,
    required int? focusedSectorIndex,
    required bool isPlanetFocus,
    bool isInteriorFocus = false,
  }) {
    if (focusedSectorIndex == null) {
      return isInteriorFocus ? zodiacSectorDimOpacity : zodiacSectorBaseOpacity;
    }
    if (isPlanetFocus) {
      return sectorIndex == focusedSectorIndex
          ? zodiacSectorPlanetFocusOpacity
          : zodiacSectorPlanetDimOpacity;
    }
    return sectorIndex == focusedSectorIndex
        ? zodiacSectorFocusOpacity
        : zodiacSectorDimOpacity;
  }

  static double zodiacSectorMaterialOpacity({
    required double baseOpacity,
    required double reveal,
    required bool curvedWallVisible,
  }) => curvedWallVisible ? baseOpacity * reveal : 0;

  /// Looks up [targetId], falling back to the overview origin when unavailable.
  static Vector3 positionForTarget(
    String? targetId,
    Map<String, Vector3> positions,
  ) =>
      targetId == null ? Vector3.zero() : positions[targetId] ?? Vector3.zero();

  static Matrix4 nakshatraFocusTransform({
    required Vector3 center,
    required double longitudeDegrees,
    required double scale,
  }) => Matrix4.identity()
    ..rotateY(-longitudeDegrees * math.pi / 180)
    ..rotateX(-math.pi / 2)
    ..scaleByVector3(Vector3.all(scale))
    ..setTranslation(center);

  static Astara3dCameraPose planetForegroundCameraPose({
    required double longitudeDegrees,
    required double planetRadius,
    required double planetHeight,
  }) {
    const eyeRadius = 0.25;
    final focusRadius = Astara3dCelestialCamera.nakshatraOuterRadius + 0.6;
    const focusHeight =
        Astara3dCelestialCamera.constellationBackgroundHeight +
        constellationBackgroundElevationOffset;
    final eyeHeight =
        planetHeight -
        (focusHeight - planetHeight) *
            (planetRadius - eyeRadius) /
            (focusRadius - planetRadius);
    return Astara3dCameraPose(
      position: Astara3dCelestialCamera.pointAtLongitude(
        longitudeDegrees: longitudeDegrees,
        radius: eyeRadius,
        height: eyeHeight,
      ),
      focus: Astara3dCelestialCamera.pointAtLongitude(
        longitudeDegrees: longitudeDegrees,
        radius: focusRadius,
        height: focusHeight,
      ),
    );
  }

  /// Finds the nearest ray intersection with a closed, segmented celestial band.
  static ({int index, double distance})? celestialBandHit({
    required Vector3 origin,
    required Vector3 direction,
    required double innerRadius,
    required double outerRadius,
    required double centerHeight,
    required double thickness,
    required int sectorCount,
  }) {
    if (sectorCount < 1 ||
        !innerRadius.isFinite ||
        innerRadius <= 0 ||
        !outerRadius.isFinite ||
        outerRadius <= innerRadius ||
        !centerHeight.isFinite ||
        !thickness.isFinite ||
        thickness <= 0) {
      return null;
    }

    final candidates = <double>[];
    final halfThickness = thickness / 2;
    final verticalDirection = direction.y;
    if (verticalDirection.abs() > 0.000001) {
      for (final height in [
        centerHeight - halfThickness,
        centerHeight + halfThickness,
      ]) {
        final distance = (height - origin.y) / verticalDirection;
        if (distance <= 0 || !distance.isFinite) continue;
        final x = origin.x + direction.x * distance;
        final z = origin.z + direction.z * distance;
        final radius = math.sqrt(x * x + z * z);
        if (radius >= innerRadius - 0.0001 && radius <= outerRadius + 0.0001) {
          candidates.add(distance);
        }
      }
    }

    final horizontalDirectionSquared =
        direction.x * direction.x + direction.z * direction.z;
    if (horizontalDirectionSquared > 0.000001) {
      for (final radius in [innerRadius, outerRadius]) {
        final b = 2 * (origin.x * direction.x + origin.z * direction.z);
        final c = origin.x * origin.x + origin.z * origin.z - radius * radius;
        final discriminant = b * b - 4 * horizontalDirectionSquared * c;
        if (discriminant < 0) continue;
        final root = math.sqrt(discriminant);
        for (final distance in [
          (-b - root) / (2 * horizontalDirectionSquared),
          (-b + root) / (2 * horizontalDirectionSquared),
        ]) {
          if (distance <= 0 || !distance.isFinite) continue;
          final height = origin.y + direction.y * distance;
          if (height >= centerHeight - halfThickness - 0.0001 &&
              height <= centerHeight + halfThickness + 0.0001) {
            candidates.add(distance);
          }
        }
      }
    }

    if (candidates.isEmpty) return null;
    candidates.sort();
    final distance = candidates.first;
    final hitX = origin.x + direction.x * distance;
    final hitZ = origin.z + direction.z * distance;
    var angle = math.atan2(hitX, -hitZ);
    if (angle < 0) angle += math.pi * 2;
    final index = (angle * sectorCount / (math.pi * 2)).floor();
    return (index: index % sectorCount, distance: distance);
  }
}

/// Native Filament scene shared by film playback and chart exploration.
class Astara3dScene extends StatefulWidget {
  const Astara3dScene({
    required this.isActive,
    required this.isExploring,
    required this.chart,
    required this.timeline,
    required this.positionMilliseconds,
    required this.selectedTargetId,
    required this.onSelection,
    required this.onError,
    this.isPlaying = true,
    this.timelineSeekRevision = 0,
    this.transitResult,
    this.showTransits = true,
    this.showDasha = true,
    this.dashaReferenceDay,
    this.focusSafeRectNormalized,
    super.key,
  });

  final bool isActive;
  final bool isExploring;
  final bool isPlaying;
  final int timelineSeekRevision;
  final Astara3dChart chart;
  final Astara3dTimeline timeline;
  final PlanetTransitResult? transitResult;
  final bool showTransits;
  final bool showDasha;
  final DateTime? dashaReferenceDay;
  final Rect? focusSafeRectNormalized;
  final int positionMilliseconds;
  final String? selectedTargetId;
  final ValueChanged<String> onSelection;
  final ValueChanged<Object> onError;

  @override
  State<Astara3dScene> createState() => _Astara3dSceneState();
}

class _Astara3dSceneState extends State<Astara3dScene> {
  static const _heroEarthLayer = VisibilityLayers.BACKGROUND;
  static const _planetLayer = VisibilityLayers.LAYER_3;
  static const _transitLayer = VisibilityLayers.LAYER_2;
  static const _zodiacLayer = VisibilityLayers.LAYER_4;
  static const _chartDetailLayer = VisibilityLayers.LAYER_5;
  static const _aspectLayer = VisibilityLayers.OVERLAY;
  static const _aspectFocusLayer = VisibilityLayers.LAYER_1;
  static const _signSectorFocusRadius = 4.52;
  static const _signSectorFocusFitRadius = 1.75;
  static const _transitOrbitRadius = Astara3dDemoLayout.transitTrackRadius;
  static const _transitOrbitHeight = Astara3dDemoLayout.transitHeight;
  static const _transitOrbitWidth = 0.054 * Astara3dDemoLayout.scale;
  static const _transitIndicatorPickTolerance = 0.045;
  static const _transitOrbitSegments = 144;
  // Native scene units: these radii describe 3D geometry, not Flutter layout.
  static const _celestialBandRadius =
      Astara3dCelestialCamera.celestialShellRadius;
  static const _celestialBandThickness = 0.08;
  static const _nakshatraFocusPatternRadius =
      Astara3dDemoLayout.nakshatraRadius;
  static const _nakshatraFocusPatternScale = 1.0;
  static const _signPickPlaneHeight = 0.087;
  static const _signPickHalfWidth = 0.46;
  static const _signPickHalfHeight = 0.55;
  static const _housePickRadialHalfWidth = 0.045;
  static const _housePickTangentialHalfWidth = 0.12;
  static const _ascendantPickRadialHalfWidth = 0.07;
  static const _ascendantPickTangentialHalfWidth = 0.12;
  static const _aspectPickRadius = 0.065;
  static const _portraitCameraYaw = 0.55;
  static const _portraitCameraPitch = 0.82;
  static const _nakshatraFocusElevation = 1.08;
  static const _signFocusOverlaySafeWidthFraction = 0.92;
  static const _signFocusOverlaySafeHeightFraction = 0.28;
  static const _signFocusOverlayPlanetGapFraction = 0.018;
  // Native chart yaw is measured in radians per second, not Flutter layout px.
  static const _chartRotationAngularVelocity = -0.05;
  static const _chartRotationInterval = Duration(milliseconds: 33);
  static const _chartRotationResumeDelay = Duration(seconds: 3);
  static const _focusedPlanetFillIntensityLux = 30000.0;
  static const _aspectLinkAnimationInterval = Duration(milliseconds: 33);
  static const _aspectLinkMaximumPlaybackFrameLagMilliseconds = 150;
  static const _filmWheelAnimationInterval = Duration(milliseconds: 33);
  static const _filmSpiralRevealFraction = 0.35;
  static const _filmSpiralConnectorWidth = 0.012;
  static const _filmSourceWheelRadius = 48.0;
  static const _filmSourceScale =
      Astara3dFilmWheelGeometry.spiralRadius / _filmSourceWheelRadius;
  static const _filmZodiacGlyphScale = _filmSourceScale * 6.5 / 0.674;
  static const _filmZodiacGlyphRadius =
      Astara3dFilmWheelGeometry.spiralRadius + 4 * _filmSourceScale;
  // Upper radial extent of the normalized glyph paths, including their stroke.
  static const _filmZodiacGlyphBoundsRadius = 0.24 * _filmZodiacGlyphScale;
  static const _filmSpiralGlyphHaloOpacity = 0.16;
  static const _filmSpiralHaloColor = Color(0xff777dff);
  static const _filmSpiralCoreColor = Color(0xffe8f0ff);
  static const _filmSpiralHaloOpacity = 0.58;
  static const _filmSpiralHaloOffset = 0.006;
  static const _filmConstellationNodeColor = Color(0xffdce6ff);
  static const _filmConstellationRingColor = Color(0xffb9a8ff);
  static const _filmConstellationConnectorOpacity = 0.78;
  static const _filmConstellationHaloOpacity = 0.28;
  static const _filmConstellationRingRevealEnd = 0.4;
  static const _filmConstellationConnectorRevealStart = 0.4;
  static const _filmConstellationConnectorRevealEnd = 0.6;
  static const _lifePeriodCameraFocusBlend = 0.06;
  // Scene-world breathing room for perspective around the W5 glyph bounds.
  static const _lifePeriodShotDecorationMargin = 0.22;
  static const _lifePeriodShotWidthFill = 0.92;
  static const _lifePeriodCameraSideRatio = 0.14;
  static const _lifePeriodCameraElevationRatio = 0.9;
  static const _filmOrreryTiltX = <double>[0, 0.42, -0.28];
  static const _filmOrreryTiltZ = <double>[0, 0.18, -0.12];
  static const _filmOrreryColors = <Color>[
    Color(0xffa9bfff),
    Color(0xffffc0d5),
    Color(0xffe8d9b4),
  ];
  static const _filmSpiralElementColors = <Color>[
    Color(0xffff8a5c),
    Color(0xff9fd18b),
    Color(0xfff2d27a),
    Color(0xff7fb6ff),
  ];
  static const _aspectLinkHaloRevealDurationSeconds = 0.9;
  static const _aspectLinkCoreRevealDelaySeconds = 0.12;
  static const _aspectLinkCoreRevealDurationSeconds = 0.72;
  static const _aspectLinkPulseCyclesPerSecond = 0.45;
  static const _aspectLinkBeadEndpointFadeFraction = 0.08;
  static const _aspectLinkCoreWidth = 0.016;
  static const _aspectLinkHaloWidth = 0.04;
  static const _aspectLinkRevealSegments = 64;
  static const _aspectLinkRevealSoftEdge = 0.032;
  static const _aspectLinkBeadRadius = 0.062;
  static const _aspectMinimumShotDistance = 6.2;
  static const _aspectLinkRainbowCyclesPerSecond = 0.018;
  static const _aspectLinkRainbowWriteThreshold = 0.004;
  static const _aspectLinkArcLiftPerWorldUnit = 0.13;
  static const _aspectLinkArcMinimumLift = 0.16;
  static const _aspectLinkArcMaximumLift = 0.56;
  static const _aspectLinkLaneSpacing = 0.12;
  static const _aspectLinkRainbowColors = <Color>[
    Color(0xffff3b8d),
    Color(0xffff8a2a),
    Color(0xffffe739),
    Color(0xff4bff76),
    Color(0xff23e6ff),
    Color(0xff458dff),
    Color(0xffb04dff),
    Color(0xffff3b8d),
  ];
  static const _planetGlowPulseInterval = Duration(milliseconds: 33);
  static const _planetAxialSpinInterval = Duration(milliseconds: 33);
  static const _planetAxialSpinPeriodSeconds = 16.0;
  static const _planetGlowPulseAngularVelocity = 0.65;
  static const _planetGlowFocusAngularVelocity = 1.4;
  static const _planetGlowRadiusScale = 3.1;
  static const _planetGlowBillboardRotationThreshold = 0.004;
  static const _nakshatraOverviewTwinkleInterval = Duration(milliseconds: 100);
  static const _signFocusConstellationAnimationInterval = Duration(
    milliseconds: 33,
  );
  static const _nakshatraOverviewHaloBaseOpacity = 0.12;
  static const _nakshatraOverviewHaloPulseAmplitude = 0.018;
  static const _nakshatraOverviewHaloPulseAngularVelocity = 0.9;
  static const _nakshatraOverviewHaloWriteThreshold = 0.0025;
  static const _zodiacWheelColor = Color(0xffd4dbea);
  static const _zodiacGlyphColor = Color(0xffffd98a);
  static const _zodiacGlyphHaloColor = Color(0xffc33dff);
  static const _zodiacGlyphHaloOpacity = 0.18;
  static const _zodiacSignColors = <Color>[
    Color(0xfff29b64),
    Color(0xff8dc7a7),
    Color(0xff7fc4df),
    Color(0xff91a9e9),
    Color(0xfff1af64),
    Color(0xff9ac59b),
    Color(0xff7cc5d0),
    Color(0xffb48ccb),
    Color(0xffee9a68),
    Color(0xff80b9a4),
    Color(0xff85b7e8),
    Color(0xff9c91db),
  ];
  static const _nakshatraCount = Astara3dSceneFocus.nakshatraSectorCount;
  static const _transitPlanets = <AstrologyPlanet>[
    AstrologyPlanet.sun,
    AstrologyPlanet.moon,
    AstrologyPlanet.mercury,
    AstrologyPlanet.venus,
    AstrologyPlanet.mars,
    AstrologyPlanet.jupiter,
    AstrologyPlanet.saturn,
    AstrologyPlanet.rahu,
    AstrologyPlanet.ketu,
  ];
  ThermionViewer? _viewer;
  _SceneGraph _graph = _SceneGraph();
  late final _sceneInput = _AstaraSceneInputHandler(
    onSelection: widget.onSelection,
    onError: _reportError,
    onResolveTap: _resolveTapTarget,
    onCameraOrbit: _onCameraOrbit,
    onChartInteraction: _onChartInteraction,
    onCameraTransformChanged: _syncCurrentCameraFacingAssets,
    cameraControlsEnabled: widget.isExploring,
  );
  int _generation = 0;
  int _planetFocusFillSyncRevision = 0;
  Future<void> _planetFocusFillQueue = Future<void>.value();
  int _cameraRequestGeneration = 0;
  Vector3 _cameraPreferredUp = Vector3(0, 1, 0);
  bool _userOrientedCamera = false;
  bool _reduceMotion = false;
  bool _hasBeenActive = false;
  bool _ready = false;
  bool _reportedError = false;
  String? _lastFocusKey;
  int? _lastFocusPositionMilliseconds;
  String? _highlightedTarget;
  Timer? _cameraTimer;
  Stopwatch? _cameraStopwatch;
  Timer? _planetGlowPulseTimer;
  Stopwatch? _planetGlowPulseStopwatch;
  Timer? _planetAxialSpinTimer;
  Stopwatch? _planetAxialSpinStopwatch;
  Timer? _filmWheelAnimationTimer;
  final Stopwatch _filmPlaybackStopwatch = Stopwatch();
  int _filmPlaybackAnchorPositionMilliseconds = 0;
  int _filmWheelTransformRevision = 0;
  String? _filmWheelLastRequestedPoseKey;
  Future<void> _filmWheelTransformQueue = Future<void>.value();
  int _planetGlowPulseRevision = 0;
  bool _planetGlowPulseUpdateInFlight = false;
  int _planetAxialSpinRevision = 0;
  Object? _planetAxialSpinUpdateToken;
  Timer? _nakshatraHaloTimer;
  Stopwatch? _nakshatraHaloStopwatch;
  int? _animatingNakshatraHaloIndex;
  String? _animatingNakshatraHaloTargetId;
  int? _animatingNakshatraHaloRequest;
  int _nakshatraHaloAnimationRevision = 0;
  int _nakshatraOverlayTransformRevision = 0;
  Future<void> _nakshatraOverlaySyncQueue = Future<void>.value();
  Future<void>? _nakshatraHaloUpload;
  int _signFocusOverlayTransformRevision = 0;
  Object? _nakshatraHaloUploadToken;
  Timer? _nakshatraOverviewTwinkleTimer;
  Stopwatch? _nakshatraOverviewTwinkleStopwatch;
  int _nakshatraOverviewTwinkleRevision = 0;
  Object? _nakshatraOverviewTwinkleUploadToken;
  bool _nakshatraOverviewMapVisible = false;
  double _cameraDistanceFromCenter = double.infinity;
  int _cameraDistanceProbeRevision = 0;
  Timer? _signFocusConstellationAnimationTimer;
  Stopwatch? _signFocusConstellationAnimationStopwatch;
  int _signFocusConstellationAnimationRevision = 0;
  int? _animatingSignFocusConstellationIndex;
  Object? _signFocusConstellationUploadToken;
  Timer? _chartRotationTimer;
  Timer? _chartRotationResumeTimer;
  Stopwatch? _chartRotationStopwatch;
  int _chartRotationGeneration = 0;
  int _chartRootTransformRevision = 0;
  double _chartRotationRadians = 0;
  double _chartRotationStartRadians = 0;
  double _chartRootRotationRadians = 0;
  Future<void> _chartRootTransformQueue = Future<void>.value();
  Camera? _camera;
  double? _cameraHorizontalFieldOfView;
  double? _cameraVerticalFieldOfView;
  Object? _natalFramingKey;
  Astara3dNatalNakshatraFramingResult? _natalFramingResult;
  Matrix4? _cameraProjectionMatrix;
  Viewport? _sceneViewport;
  Vector3? _cameraFrom;
  Vector3? _cameraControl;
  Vector3? _cameraTo;
  Vector3? _cameraFocusFrom;
  Vector3? _cameraFocus;
  Astara3dCameraPose? _visibleCameraPose;
  Astara3dTimelineCue? _activeCameraShotCue;
  Astara3dCameraFlight? _cameraShotFlight;
  final Map<String, Astara3dCameraPose> _cameraShotSeeds = {};
  int? _lastCameraShotTimelinePositionMilliseconds;
  int _cameraTimelineAnchorMilliseconds = 0;
  Duration? _cameraFlightDuration;
  ({
    ThermionViewer viewer,
    _SceneGraph graph,
    int generation,
    int revision,
    int position,
    bool isExploring,
    String? selectedTargetId,
  })?
  _pendingFilmOpeningReveal;
  bool _filmOpeningRevealRunning = false;
  int _filmOpeningRevealRevision = 0;
  Future<void> _cameraLookAtQueue = Future<void>.value();
  int _cameraLookAtRevision = 0;
  String? _lastVisibilityCueKey;
  String? _activeAspectFocusCueId;
  bool _aspectFocusLayersDirty = false;
  Timer? _aspectLinkAnimationTimer;
  Stopwatch? _aspectLinkAnimationStopwatch;
  String? _aspectLinkAnimationKey;
  String? _aspectLinkLastRenderedCueKey;
  int? _aspectLinkLastRenderedFilmPositionMilliseconds;
  int _aspectLinkAnimationRevision = 0;
  Object? _aspectLinkAnimationUploadToken;
  Future<void> _aspectLinkAnimationQueue = Future<void>.value();
  int _visibilityRequestGeneration = 0;
  Future<void> _visibilityQueue = Future<void>.value();
  bool _transitPositionsDirty = true;
  int? _transitPositionsUpdateRequest;
  int _transitAssetsRequestRevision = 0;
  Future<void>? _transitAssetsLoad;
  final Set<int> _activeNakshatraHighlightIndices = {};

  @override
  void initState() {
    super.initState();
    _hasBeenActive = widget.isActive;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sceneInput.setPixelRatio(MediaQuery.devicePixelRatioOf(context));
    final wasReduced = _reduceMotion;
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) {
      _stopChartRotation();
      _stopNakshatraOverviewTwinkle();
      _stopPlanetGlowPulse();
    } else if (wasReduced && _ready && widget.isActive) {
      _startNakshatraOverviewTwinkle();
      _startPlanetGlowPulse();
      _scheduleChartRotationResume();
    }
  }

  @override
  void didUpdateWidget(covariant Astara3dScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedTargetId != widget.selectedTargetId ||
        oldWidget.isExploring != widget.isExploring) {
      _userOrientedCamera = false;
    }
    if (oldWidget.positionMilliseconds != widget.positionMilliseconds ||
        oldWidget.timeline != widget.timeline) {
      _filmOpeningRevealRevision++;
    }
    if (oldWidget.positionMilliseconds != widget.positionMilliseconds ||
        oldWidget.timeline != widget.timeline ||
        oldWidget.isPlaying != widget.isPlaying ||
        oldWidget.isActive != widget.isActive ||
        oldWidget.isExploring != widget.isExploring) {
      _syncFilmPlaybackClock(reanchor: true);
    }
    if (oldWidget.isExploring != widget.isExploring) {
      _graph.nakshatraOverviewHaloAlpha = null;
      _graph.filmRevealAlphas.remove('constellation-halo');
    }
    if (oldWidget.isActive != widget.isActive ||
        oldWidget.isExploring != widget.isExploring ||
        oldWidget.showTransits != widget.showTransits ||
        oldWidget.transitResult != widget.transitResult ||
        oldWidget.selectedTargetId != widget.selectedTargetId ||
        oldWidget.timeline != widget.timeline ||
        oldWidget.chart != widget.chart) {
      _sceneInput.invalidatePendingPicks();
    }
    if (oldWidget.focusSafeRectNormalized != widget.focusSafeRectNormalized &&
        _ready) {
      _syncCurrentCameraFacingAssets();
      if (oldWidget.chart == widget.chart &&
          (_hasNatalNakshatraFocus || _visibleConjunctions().isNotEmpty)) {
        _lastFocusKey = null;
        _syncFocus();
        unawaited(_syncSceneVisibility(force: true));
      }
    }
    _sceneInput.onSelection = widget.onSelection;
    _sceneInput.enabled = widget.isActive;
    _sceneInput.setCameraControlsEnabled(widget.isExploring);
    if (widget.isActive) _hasBeenActive = true;
    if (oldWidget.isActive && !widget.isActive) {
      _cancelCameraFlight(forgetFocus: true);
      _stopPlanetGlowPulse();
      _stopPlanetAxialSpin();
      _stopFilmWheelAnimation();
      _stopNakshatraHaloAnimation();
      _stopNakshatraOverviewTwinkle();
      _stopSignFocusConstellationAnimation();
      _stopAspectLinkAnimation();
    }
    final animatingSignIndex = _animatingSignFocusConstellationIndex;
    if (animatingSignIndex != null &&
        (!widget.isActive ||
            !_isSignFocusAnimationTarget(animatingSignIndex))) {
      _stopSignFocusConstellationAnimation();
    }
    if (!oldWidget.isActive && widget.isActive && _ready) {
      _startPlanetGlowPulse();
      _startPlanetAxialSpin();
      _startNakshatraOverviewTwinkle();
    }
    if (oldWidget.timeline != widget.timeline) {
      _clearCameraShotSeeds();
      _clearCameraShot();
    }
    if (oldWidget.isPlaying != widget.isPlaying &&
        !(widget.isExploring || _cameraShotForCue(_currentCue()) != null)) {
      if (widget.isPlaying) {
        _resumeCameraFlight();
      } else {
        _pauseCameraFlight();
      }
    }
    if (_viewer != null && oldWidget.isActive != widget.isActive) {
      unawaited(_setRendering(widget.isActive));
    }
    final transitResultChanged =
        oldWidget.transitResult != widget.transitResult;
    if (transitResultChanged) _transitPositionsDirty = true;
    final selectedTransitPlanet = _transitPlanetForTarget(
      widget.selectedTargetId,
    );
    final transitPositionsChanged =
        transitResultChanged &&
        selectedTransitPlanet != null &&
        _validTransitPositions(
              oldWidget.transitResult,
            )[selectedTransitPlanet] !=
            _validTransitPositions(widget.transitResult)[selectedTransitPlanet];
    if (oldWidget.chart != widget.chart) {
      // Chart data belongs to the authenticated identity. Let the native
      // widget recreate the scene so no previous account's geometry survives.
      _graph.startResourceShutdown();
      _cancelSignFocusOverlaySync();
      _ready = false;
      _generation++;
      _lastFocusKey = null;
      _lastVisibilityCueKey = null;
      _activeAspectFocusCueId = null;
      _aspectFocusLayersDirty = false;
      _highlightedTarget = null;
      _transitPositionsDirty = true;
      _activeNakshatraHighlightIndices.clear();
      _stopPlanetGlowPulse();
      _stopPlanetAxialSpin();
      _stopFilmWheelAnimation();
      _stopChartRotation(applySavedAngle: false);
      _stopNakshatraHaloAnimation();
      _stopNakshatraOverviewTwinkle();
      _stopSignFocusConstellationAnimation();
      _stopAspectLinkAnimation();
      _clearCameraShotSeeds();
      _visibleCameraPose = null;
      _chartRotationRadians = 0;
      _chartRootRotationRadians = 0;
      _graph = _SceneGraph();
      _filmWheelLastRequestedPoseKey = null;
      _viewer = null;
      _camera = null;
      _cancelCameraFlight(forgetFocus: true);
      _reportedError = false;
      _sceneInput.detach();
    }
    if (_ready &&
        (oldWidget.isActive != widget.isActive ||
            oldWidget.isExploring != widget.isExploring ||
            oldWidget.selectedTargetId != widget.selectedTargetId)) {
      _syncChartRotationMode(oldWidget);
    }
    if (_ready &&
        (oldWidget.isActive != widget.isActive ||
            oldWidget.isExploring != widget.isExploring ||
            oldWidget.isPlaying != widget.isPlaying ||
            oldWidget.showTransits != widget.showTransits ||
            oldWidget.showDasha != widget.showDasha ||
            oldWidget.dashaReferenceDay != widget.dashaReferenceDay ||
            transitResultChanged ||
            oldWidget.positionMilliseconds != widget.positionMilliseconds ||
            oldWidget.selectedTargetId != widget.selectedTargetId ||
            oldWidget.timeline != widget.timeline)) {
      final visibilityUpdate = _syncSceneVisibility(
        force:
            transitResultChanged ||
            oldWidget.isActive != widget.isActive ||
            oldWidget.showDasha != widget.showDasha ||
            oldWidget.dashaReferenceDay != widget.dashaReferenceDay,
        updateTransitPositions: transitResultChanged,
      );
      if (transitPositionsChanged) {
        unawaited(
          visibilityUpdate.then((_) {
            if (!mounted ||
                !widget.isExploring ||
                !widget.showTransits ||
                _transitPlanetForTarget(widget.selectedTargetId) !=
                    selectedTransitPlanet) {
              return;
            }
            _lastFocusKey = null;
            _syncFocus();
          }),
        );
      } else {
        _syncFocus();
      }
      _syncHighlight();
      _syncFilmWheelAnimation();
    }
  }

  @override
  void dispose() {
    _generation++;
    _cancelSignFocusOverlaySync();
    _graph.startResourceShutdown();
    _nakshatraOverlayTransformRevision++;
    _cancelCameraFlight();
    _stopChartRotation(applySavedAngle: false);
    _stopPlanetGlowPulse();
    _stopPlanetAxialSpin();
    _stopFilmWheelAnimation();
    _filmPlaybackStopwatch.stop();
    _stopNakshatraHaloAnimation();
    _stopNakshatraOverviewTwinkle();
    _stopSignFocusConstellationAnimation();
    _stopAspectLinkAnimation();
    unawaited(_sceneInput.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isActive && !_hasBeenActive) {
      return const ColoredBox(color: Color(0xff080b16));
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        _buildNativeScene(),
        if (_ready) const SizedBox.expand(key: Astara3dKey.ready),
      ],
    );
  }

  Widget _buildNativeScene() => ThermionListenerWidget(
    inputHandler: _sceneInput,
    addKeyboardListener: false,
    child: ThermionWidget.create(
      key: ValueKey<Object>(widget.chart),
      viewerFactory: _createViewer,
      onViewportPrepared: _refreshCameraFieldOfView,
    ),
  );

  Future<ThermionViewer> _createViewer() async {
    _cancelSignFocusOverlaySync();
    _stopPlanetGlowPulse();
    _stopPlanetAxialSpin();
    _stopNakshatraHaloAnimation();
    _stopNakshatraOverviewTwinkle();
    _stopSignFocusConstellationAnimation();
    _stopAspectLinkAnimation();
    final generation = ++_generation;
    _cameraProjectionMatrix = null;
    _sceneViewport = null;
    _transitAssetsLoad = null;
    final chart = widget.chart;
    final graph = _SceneGraph();
    _cameraDistanceFromCenter = double.infinity;
    _cameraDistanceProbeRevision++;
    _clearCameraShotSeeds();
    _visibleCameraPose = null;
    _activeNakshatraHighlightIndices.clear();
    _activeAspectFocusCueId = null;
    _aspectFocusLayersDirty = false;
    ThermionViewer? viewer;
    try {
      viewer = await ThermionFlutterPlugin.createViewer();
      final app = viewer.app;
      viewer.onDispose(() async {
        await graph.closeResourceOperations();
        final errors = <Object>[];
        for (final material in graph.materials) {
          try {
            await material.destroy();
          } catch (error) {
            errors.add(error);
          }
        }
        // A quarantined or unsuccessfully destroyed material may still hold
        // native texture bindings, so retain the texture cache with it.
        if (graph.quarantinedMaterials.isEmpty && errors.isEmpty) {
          for (final sampler in graph.samplers) {
            try {
              await sampler.dispose();
            } catch (error) {
              errors.add(error);
            }
          }
          for (final texture in graph.textures) {
            try {
              await texture.destroy();
            } catch (error) {
              errors.add(error);
            }
          }
        }
        final chartRoot = graph.chartRoot;
        if (chartRoot != null) {
          try {
            await app.destroyEntity(chartRoot);
          } catch (error) {
            errors.add(error);
          }
        }
        if (errors.isNotEmpty) {
          throw StateError(
            'Failed to release ${errors.length} Astara 3D scene resource(s): '
            '${errors.join('; ')}',
          );
        }
      });
      if (!mounted || generation != _generation) {
        await viewer.setRendering(false);
        return viewer;
      }
      _viewer = viewer;
      await viewer.setRendering(false);
      await viewer.setLayerVisibility(_transitLayer, false);
      await viewer.setLayerVisibility(_aspectLayer, false);
      await viewer.setPostProcessing(true);
      await viewer.setAntiAliasing(false, true, false);
      await viewer.setBloom(true, 0.25);
      viewer.app.setTargetFramerate(30);
      await viewer.setBackgroundColor(0.003, 0.005, 0.018, 1);
      await viewer.addDirectLight(
        DirectLight.point(
          color: const LinearColor(1.0, 1.0, 1.0),
          intensity: 1500000,
          position: Vector3(0, 0, 3),
          falloffRadius: 80,
        ),
      );
      await viewer.addDirectLight(
        DirectLight.point(
          color: const LinearColor(0.2, 0.38, 0.85),
          intensity: 180000,
          position: Vector3(-2.5, 0.8, 2),
          falloffRadius: 80,
        ),
      );
      // A restrained counter-fill keeps textured planets readable when the
      // key light falls on their far side. These are Filament world units.
      await viewer.addDirectLight(
        DirectLight.point(
          color: const LinearColor(0.64, 0.7, 0.82),
          intensity: 300000,
          position: Vector3(0, 0, -3),
          falloffRadius: 80,
        ),
      );
      // Existing lights are lateral; this warm fill reaches the upward-facing
      // PBR band surfaces. The position uses Filament world units.
      await viewer.addDirectLight(
        DirectLight.point(
          color: const LinearColor(1.0, 0.84, 0.68),
          intensity: 500000,
          position: Vector3(0, 9, 0),
          falloffRadius: 40,
        ),
      );
      graph.planetFocusFillLight = await viewer.addDirectLight(
        DirectLight.sun(
          color: const LinearColor(1, 1, 1),
          intensity: 0,
          castShadows: false,
          direction: Vector3(0, 0, -1),
        ),
      );
      if (!mounted || generation != _generation) {
        await viewer.setRendering(false);
        return viewer;
      }

      final skyTexture = await _loadSceneTexture(
        viewer,
        graph,
        'assets/astara_3d/gaia-deep-star-map-2k.jpg',
        width: 2048,
        height: 1024,
      );
      final sky = await Astara3dSkyDome.create(
        viewer,
        texture: skyTexture.texture,
        sampler: skyTexture.sampler,
      );
      graph.materials.add(sky.material);

      final earthTexture = await _loadSceneTexture(
        viewer,
        graph,
        'assets/astara_3d/earth-blue-marble-4k.webp',
        width: 1024,
        height: 512,
      );
      graph.positions['earth-hero'] = Vector3.zero();
      await _createMarker(
        viewer,
        graph: graph,
        targetId: null,
        position: Vector3.zero(),
        radius: 0.58,
        color: Colors.white,
        baseColorTexture: earthTexture.texture,
        textureSampler: earthTexture.sampler,
        visibilityLayer: _heroEarthLayer,
        chartSpace: false,
        latitudeBands: 32,
        longitudeBands: 48,
      );

      await _buildChartGeometry(viewer, chart, graph, generation);
      final camera = await _configureCamera(viewer);
      if (!mounted || generation != _generation) {
        await viewer.setRendering(false);
        return viewer;
      }
      _viewer = viewer;
      _graph = graph;
      _camera = camera;
      await _setChartRootRotation(
        widget.isExploring ? _chartRotationRadians : 0,
      );
      await _syncCameraFacingAssets(viewer, graph, camera);
      _sceneInput.attach(viewer, graph.targets);
      await _syncSceneVisibility(force: true);
      await viewer.setRendering(widget.isActive && generation == _generation);
      if (mounted && generation == _generation) {
        _syncFilmPlaybackClock(reanchor: true);
        setState(() => _ready = true);
        _startPlanetGlowPulse();
        _startPlanetAxialSpin();
        _startNakshatraOverviewTwinkle();
        _syncFilmWheelAnimation();
        _syncFocus();
        _syncHighlight();
        if (widget.isExploring && widget.selectedTargetId == null) {
          _scheduleChartRotationResume();
        }
      }
      return viewer;
    } catch (error) {
      final failedViewer = viewer;
      if (failedViewer != null) {
        final plugin = ThermionFlutterPlugin.instance;
        try {
          await failedViewer.setRendering(false);
        } catch (_) {
          // Preserve the setup error and continue even if the viewer is inactive.
        }
        for (final cleanup in <Future<void> Function()>[
          () => plugin.destroyTextureForView(failedViewer.view),
          failedViewer.dispose,
          () => plugin.onViewerDisposed(failedViewer.view),
        ]) {
          try {
            await cleanup();
          } catch (_) {
            // Preserve the setup error while attempting the remaining steps.
          }
        }
      }
      if (generation == _generation) _reportError(error);
      rethrow;
    }
  }

  Future<void> _buildChartGeometry(
    ThermionViewer viewer,
    Astara3dChart chart,
    _SceneGraph graph,
    int generation,
  ) async {
    final chartRoot = await viewer.app.createEntity();
    graph.chartRoot = chartRoot;
    await viewer.app.transformManager.setTransformAsync(
      chartRoot,
      Matrix4.identity(),
    );
    final positions = <String, Vector3>{};
    final bodyOccluders = <({Vector3 center, double radius})>[];
    final natalBodies = <({Astara3dBody body, double longitudeDegrees})>[];
    for (final body in chart.bodies) {
      final sign = body.sign;
      final degree = Astara3dCoordinates.parseDegree(body.degree);
      if (sign == null || sign.index >= 12 || degree == null) continue;
      final longitude = sign.index * 30 + degree;
      natalBodies.add((body: body, longitudeDegrees: longitude));
      graph.natalNakshatraIndices.add(
        Astara3dNakshatraConstellations.indexForLongitude(longitude)!,
      );
    }
    final natalPositions = Astara3dDemoLayout.natalPositions([
      for (final entry in natalBodies)
        (planet: entry.body.planet, longitudeDegrees: entry.longitudeDegrees),
    ]);
    for (final entry in natalBodies) {
      if (generation != _generation) return;
      final body = entry.body;
      final position = natalPositions[body.planet]!;
      positions[body.id] = position;
      graph.positions[body.id] = position;
      bodyOccluders.add((center: position, radius: _planetRadius(body.planet)));
      late final ThermionAsset spinAsset;

      if (body.planet == AstrologyPlanet.sun) {
        final sun = await _loadSun(
          viewer,
          position,
          radius: _planetRadius(body.planet),
        );
        await _registerAsset(
          viewer,
          graph,
          body.id,
          sun,
          visibilityLayer: _planetLayer,
        );
        spinAsset = sun;
        final materials = await _assetMaterials(sun);
        if (materials.isNotEmpty) {
          graph.targetMaterials[body.id] = materials.first;
        }
      } else {
        final modelPath = Astara3dAssetFit.planetModelPath(body.planet);
        if (modelPath != null) {
          final asset = await _loadPlanetModel(
            viewer,
            body.planet,
            modelPath,
            position,
          );
          await _registerAsset(
            viewer,
            graph,
            body.id,
            asset,
            visibilityLayer: _planetLayer,
          );
          spinAsset = asset;
          final materials = await _assetMaterials(asset);
          if (body.planet == AstrologyPlanet.saturn) {
            final surfaceMaterial = await _applySaturnTextures(
              viewer,
              graph,
              asset,
              targetId: body.id,
            );
            if (surfaceMaterial != null) {
              graph.targetMaterials[body.id] = surfaceMaterial;
            } else if (materials.isNotEmpty) {
              graph.targetMaterials[body.id] = materials.first;
            }
          } else if (materials.isNotEmpty) {
            graph.targetMaterials[body.id] = materials.first;
          }
        } else {
          final surface = await _planetSurfaceTexture(
            viewer,
            graph,
            body.planet,
          );
          final marker = await _createMarker(
            viewer,
            graph: graph,
            targetId: body.id,
            position: position,
            radius: _planetRadius(body.planet),
            color: surface == null
                ? _planetColor(body.planet)
                : _planetSurfaceTint(body.planet),
            baseColorTexture: surface?.texture,
            textureSampler: surface?.sampler,
            visibilityLayer: _planetLayer,
            // Keep the lunar albedo visible from every viewing angle.
            lit: surface != null && body.planet != AstrologyPlanet.moon,
          );
          spinAsset = marker.$1;
          graph.targetMaterials[body.id] = marker.$2;
        }
      }
      graph.planetSpinAssets[body.id] = (
        planet: body.planet,
        asset: spinAsset,
        baseTransform: await spinAsset.getLocalTransform(),
        localPole: _planetAxialSpinPole(body.planet),
        poleAlignment: _planetAxialSpinAlignment(body.planet),
      );
      if (_isLunarNode(body.planet)) {
        await _createNodeAccretionRings(
          viewer,
          graph,
          targetId: body.id,
          planet: body.planet,
          position: position,
          radius: _planetRadius(body.planet),
          visibilityLayer: _planetLayer,
          generation: generation,
        );
      }
      final glow = await _createPlanetGlow(
        viewer,
        graph,
        body.planet,
        body.id,
        position,
        generation: generation,
        visibilityLayer: _planetLayer,
      );
      if (glow == null || generation != _generation) return;
      graph.planetGlowsByTargetId[body.id] = glow.asset;
      graph.planetGlowPulses[body.id] = glow.pulse;
      if (chart.birthTimeVerified && chart.lifePeriods.isNotEmpty) {
        final dashaGlow = await _createPlanetGlow(
          viewer,
          graph,
          body.planet,
          body.id,
          position,
          generation: generation,
          visibilityLayer: _planetLayer,
          dasha: true,
        );
        if (dashaGlow == null || generation != _generation) return;
        await _setAssetLayerMask(viewer, dashaGlow.asset, 0);
        graph.dashaPlanetGlows[body.id] = dashaGlow.asset;
      }
    }

    // House numerals follow verified source records; the chart model carries
    // no house-system field to justify deriving missing Western signs.
    final houseSigns = Astara3dZodiacWheelGeometry.houseSignRecords(
      chart.houses,
      birthTimeVerified: chart.birthTimeVerified,
    );
    await _createZodiacWheel(viewer, graph, houseSigns: houseSigns);
    final pickMaterial = await _createInvisiblePickMaterial(viewer, graph);
    await _createNakshatraRing(viewer, graph);
    await _createNakshatraTargets(viewer, graph, generation);
    await _createNakshatraConstellations(viewer, graph, generation);

    final signs = ZodiacSign.values.take(12);
    for (final sign in signs) {
      if (generation != _generation) return;
      final angle = (sign.index * 30 + 15) * math.pi / 180;
      final id = _signTargetId(sign);
      graph.positions[id] = Vector3(
        math.sin(angle) * Astara3dZodiacGlyphGeometry.labelRadius,
        0.085,
        -math.cos(angle) * Astara3dZodiacGlyphGeometry.labelRadius,
      );
      final pickTarget = await viewer.createGeometry(
        Astara3dZodiacGlyphGeometry.createPickTarget(sign.index),
        materialInstances: [pickMaterial],
      );
      await _registerAsset(
        viewer,
        graph,
        id,
        pickTarget,
        visibilityLayer: _zodiacLayer,
      );
    }

    if (Astara3dZodiacGlyphAssetSource.useGlbExperiment) {
      await _loadInteriorZodiacGlyphGlb(viewer, graph, generation);
    } else {
      for (
        var signIndex = 0;
        signIndex < Astara3dZodiacGlyphGeometry.glyphCount;
        signIndex++
      ) {
        if (generation != _generation) return;
        final signatureMaterial = await _createZodiacTintMaterial(
          viewer,
          graph,
          color: _zodiacSignColors[signIndex],
          opacity: 1,
        );
        final interiorGlyphs = await viewer.createGeometry(
          Astara3dZodiacSignatureGeometry.createSign(
            signIndex,
            strokeWidth: Astara3dZodiacSignatureGeometry.glowStrokeWidth,
          ),
          materialInstances: [signatureMaterial],
        );
        if (generation != _generation) return;
        await _registerAsset(
          viewer,
          graph,
          null,
          interiorGlyphs,
          visibilityLayer: _zodiacLayer,
        );
        graph.interiorZodiacGlyphs[signIndex] = interiorGlyphs;
      }
    }

    for (final house in chart.houses) {
      if (generation != _generation) return;
      final sign = houseSigns[house.number];
      if (sign == null) continue;
      // The marker sits in the reported sign sector. The source does not
      // provide a house cusp degree, so this does not claim an exact cusp.
      final angle = (sign.index * 30 + 15) * math.pi / 180;
      final radius = Astara3dZodiacWheelGeometry.houseNumberRadiusFor(
        house.number,
        houseSigns,
      );
      if (radius == null) continue;
      final position = Vector3(
        math.sin(angle) * radius,
        0,
        -math.cos(angle) * radius,
      );
      const radialHalfWidth = 0.045;
      const tangentialHalfWidth = 0.12;
      final displayHeight = _safeChartPickHeight(
        position: position,
        angle: angle,
        radialHalfWidth: radialHalfWidth,
        tangentialHalfWidth: tangentialHalfWidth,
        occluders: bodyOccluders,
      );
      final displayPosition = Vector3(position.x, displayHeight, position.z);
      graph.positions[house.id] = displayPosition;
      final marker = await _createMarker(
        viewer,
        graph: graph,
        targetId: house.id,
        position: displayPosition,
        radius: 0.065,
        color: const Color(0xffd3b477),
        visibilityLayer: _chartDetailLayer,
        chartPoint: true,
      );
      graph.targetMaterials[house.id] = marker.$2;
      // When the lifted strip overlaps a planet in projection, its nearer
      // depth can win the tap; the planet remains visible beside the strip.
      final pickSurface = await viewer.createGeometry(
        _createRadialPickSurface(
          center: displayPosition,
          angle: angle,
          radialHalfWidth: radialHalfWidth,
          tangentialHalfWidth: tangentialHalfWidth,
          height: displayHeight - 0.006,
        ),
        materialInstances: [pickMaterial],
      );
      await _registerAsset(
        viewer,
        graph,
        house.id,
        pickSurface,
        visibilityLayer: _chartDetailLayer,
      );
    }

    final ascendantCoordinates = Astara3dCoordinates.planetPosition(
      sign: chart.ascendantSign,
      degree: chart.ascendantDegree,
      radius: 3.3,
    );
    if (ascendantCoordinates != null) {
      final position = Vector3(
        ascendantCoordinates.$1,
        ascendantCoordinates.$2,
        ascendantCoordinates.$3,
      );
      final angle = math.atan2(position.x, -position.z);
      const radialHalfWidth = 0.07;
      const tangentialHalfWidth = 0.12;
      final displayPosition = Vector3(position.x, 0.12, position.z);
      graph.positions['ascendant'] = displayPosition;
      final marker = await _createMarker(
        viewer,
        graph: graph,
        targetId: 'ascendant',
        position: displayPosition,
        radius: 0.085,
        color: const Color(0xfff1d18b),
        visibilityLayer: _chartDetailLayer,
        chartPoint: true,
      );
      graph.targetMaterials['ascendant'] = marker.$2;
      // This strip wins locally over the sign glyph; sign taps inside its small
      // footprint therefore select the ascendant.
      final pickSurface = await viewer.createGeometry(
        _createRadialPickSurface(
          center: displayPosition,
          angle: angle,
          radialHalfWidth: radialHalfWidth,
          tangentialHalfWidth: tangentialHalfWidth,
          height: 0.104,
        ),
        materialInstances: [pickMaterial],
      );
      await _registerAsset(
        viewer,
        graph,
        'ascendant',
        pickSurface,
        visibilityLayer: _chartDetailLayer,
      );
    }

    final aspectPairLanes = <String, int>{};
    for (final aspect in chart.aspects) {
      if (generation != _generation) return;
      final sourceId = 'planet-${aspect.sourcePlanet.wireValue.toLowerCase()}';
      final source = positions[sourceId];
      final houseId = 'house-${aspect.targetHouseNumber}';
      final house = graph.positions[houseId];
      if (source == null || house == null) continue;
      final pairKey = '$sourceId:$houseId';
      final pairLane = aspectPairLanes[pairKey] ?? 0;
      aspectPairLanes[pairKey] = pairLane + 1;
      final control = _aspectCurveControlPoint(source, house, lane: pairLane);
      final position = _aspectQuadraticPoint(source, control, house, 0.5);
      graph.positions[aspect.id] = position;
      final lineMaterial = await _createAspectLine(
        viewer,
        graph,
        aspect.id,
        source,
        control,
        house,
        visibilityLayer: _aspectLayer,
      );
      final marker = await _createMarker(
        viewer,
        graph: graph,
        targetId: aspect.id,
        position: position,
        radius: 0.06,
        color: const Color(0xffa88df4),
        visibilityLayer: _aspectLayer,
        chartPoint: true,
      );
      graph.targetMaterials[aspect.id] = lineMaterial ?? marker.$2;
    }

    if (generation == _generation && graph.aspectLineEndpoints.isNotEmpty) {
      await _createAspectPulseBead(viewer, graph, generation);
    }

    if (generation == _generation) {
      await _createTransitOrbit(viewer, graph);
      if (generation != _generation) return;
      await _createConjunctionLinks(viewer, graph);
      if (generation != _generation) return;
      await _createFilmWheelAssets(viewer, graph, generation);
    }
  }

  Future<void> _createFilmWheelAssets(
    ThermionViewer viewer,
    _SceneGraph graph,
    int generation,
  ) async {
    for (
      var index = 0;
      index < Astara3dFilmWheelGeometry.orreryRadii.length;
      index++
    ) {
      final material = await _createZodiacTintMaterial(
        viewer,
        graph,
        color: _filmOrreryColors[index],
        opacity: 0.88,
      );
      final ring = await viewer.createGeometry(
        Astara3dFilmWheelGeometry.createOrreryRing(
          Astara3dFilmWheelGeometry.orreryRadii[index],
          accentVariant: index,
        ),
        materialInstances: [material],
      );
      if (generation != _generation) return;
      await _registerAsset(
        viewer,
        graph,
        null,
        ring,
        visibilityLayer: _zodiacLayer,
      );
      await _setAssetLayerMask(viewer, ring, 0);
      graph.filmOrreryRings.add(ring);

      final nodeMaterial = await _createZodiacTintMaterial(
        viewer,
        graph,
        color: _filmOrreryColors[index],
        opacity: 0.82,
        hasVertexColors: true,
      );
      final nodes = await viewer.createGeometry(
        Astara3dFilmWheelGeometry.createOrreryNodes(
          count: Astara3dFilmWheelGeometry.orreryNodeCounts[index],
          radius: Astara3dFilmWheelGeometry.orreryRadii[index],
          sourceSpriteSize:
              Astara3dFilmWheelGeometry.orreryNodeSourceSpriteSizes[index],
          ringIndex: index,
          timeSeconds:
              _filmPlaybackPositionMilliseconds /
              Duration.millisecondsPerSecond,
        ),
        materialInstances: [nodeMaterial],
      );
      if (generation != _generation) return;
      await _registerAsset(
        viewer,
        graph,
        null,
        nodes,
        visibilityLayer: _zodiacLayer,
      );
      await _setAssetLayerMask(viewer, nodes, 0);
      graph.filmOrreryNodes.add(nodes);
      graph.filmOrreryNodeColorBuffers.add(nodes.getVertexBuffer());
    }

    final spiralHaloMaterial = await _createZodiacTintMaterial(
      viewer,
      graph,
      color: _filmSpiralHaloColor,
      opacity: _filmSpiralHaloOpacity,
      hasVertexColors: true,
    );
    await spiralHaloMaterial.setDepthWriteEnabled(false);
    final spiralHalo = await viewer.createGeometry(
      Astara3dFilmWheelGeometry.createSpiralHalo(),
      materialInstances: [spiralHaloMaterial],
    );
    if (generation != _generation) return;
    await spiralHalo.setTransform(
      Matrix4.identity()
        ..translateByVector3(Vector3(0, -_filmSpiralHaloOffset, 0)),
    );
    await _registerAsset(
      viewer,
      graph,
      null,
      spiralHalo,
      visibilityLayer: _zodiacLayer,
    );
    await _setAssetLayerMask(viewer, spiralHalo, 0);
    graph.filmSpiralHalo = spiralHalo;

    final spiralMaterial = await _createZodiacTintMaterial(
      viewer,
      graph,
      color: _filmSpiralCoreColor,
      opacity: 0.96,
    );
    final spiral = await viewer.createGeometry(
      Astara3dFilmWheelGeometry.createSpiral(),
      materialInstances: [spiralMaterial],
    );
    if (generation != _generation) return;
    await _registerAsset(
      viewer,
      graph,
      null,
      spiral,
      visibilityLayer: _zodiacLayer,
    );
    await _setAssetLayerMask(viewer, spiral, 0);
    graph.filmSpiral = spiral;

    for (
      var element = 0;
      element < _filmSpiralElementColors.length;
      element++
    ) {
      final connectorMaterial = await _createZodiacTintMaterial(
        viewer,
        graph,
        color: _filmSpiralElementColors[element],
        opacity: 0.65,
      );
      final connectors = await viewer.createGeometry(
        _filmSpiralConnectorGeometry(element),
        materialInstances: [connectorMaterial],
      );
      if (generation != _generation) return;
      await _registerAsset(
        viewer,
        graph,
        null,
        connectors,
        visibilityLayer: _zodiacLayer,
      );
      await _setAssetLayerMask(viewer, connectors, 0);
      graph.filmSpiralConnectors.add(connectors);
    }

    final glyphHaloMaterials = <MaterialInstance>[];
    final glyphMaterials = <MaterialInstance>[];
    for (final color in _filmSpiralElementColors) {
      final haloMaterial = await _createZodiacTintMaterial(
        viewer,
        graph,
        color: color,
        opacity: _filmSpiralGlyphHaloOpacity,
      );
      await haloMaterial.setDepthWriteEnabled(false);
      glyphHaloMaterials.add(haloMaterial);
      glyphMaterials.add(
        await _createZodiacTintMaterial(
          viewer,
          graph,
          color: Color.lerp(color, const Color(0xfff5f7ff), 0.28) ?? color,
          opacity: 1,
        ),
      );
    }
    for (
      var signIndex = 0;
      signIndex < Astara3dZodiacGlyphGeometry.glyphCount;
      signIndex++
    ) {
      final longitudeDegrees = signIndex * 30 + 15;
      final angle = longitudeDegrees * math.pi / 180;
      final sourceCenter = Vector3(
        math.sin(angle) * Astara3dZodiacGlyphGeometry.labelRadius,
        0.085,
        -math.cos(angle) * Astara3dZodiacGlyphGeometry.labelRadius,
      );
      final targetCenter = Vector3(
        math.sin(angle) * _filmZodiacGlyphRadius,
        Astara3dFilmWheelGeometry.spiralHeight * longitudeDegrees / 360,
        -math.cos(angle) * _filmZodiacGlyphRadius,
      );
      final transform = Matrix4.identity()..setTranslation(targetCenter);
      transform
        ..scaleByDouble(
          _filmZodiacGlyphScale,
          _filmZodiacGlyphScale,
          _filmZodiacGlyphScale,
          1,
        )
        ..translateByVector3(-sourceCenter);
      final halo = await viewer.createGeometry(
        Astara3dZodiacGlyphGeometry.createSignHalo(signIndex),
        materialInstances: [
          glyphHaloMaterials[signIndex % glyphHaloMaterials.length],
        ],
      );
      if (generation != _generation) return;
      await halo.setTransform(transform);
      await _registerAsset(
        viewer,
        graph,
        null,
        halo,
        visibilityLayer: _zodiacLayer,
      );
      await _setAssetLayerMask(viewer, halo, 0);
      graph.filmSpiralGlyphs.add((asset: halo, baseTransform: transform));

      final glyph = await viewer.createGeometry(
        Astara3dZodiacGlyphGeometry.createSign(signIndex),
        materialInstances: [glyphMaterials[signIndex % glyphMaterials.length]],
      );
      if (generation != _generation) return;
      await glyph.setTransform(transform);
      await _registerAsset(
        viewer,
        graph,
        null,
        glyph,
        visibilityLayer: _zodiacLayer,
      );
      await _setAssetLayerMask(viewer, glyph, 0);
      graph.filmSpiralGlyphs.add((asset: glyph, baseTransform: transform));
    }

    await _createFilmConstellationAssets(viewer, graph, generation);
  }

  Future<void> _createFilmConstellationAssets(
    ThermionViewer viewer,
    _SceneGraph graph,
    int generation,
  ) async {
    final connections = <Astara3dFilmConstellationConnection>[];
    for (final body in widget.chart.bodies) {
      final position = graph.positions[body.id];
      if (position == null) continue;

      final longitudeDegrees =
          (math.atan2(position.x, -position.z) * 180 / math.pi + 360) % 360;
      const sectorSpan = 360 / Astara3dFilmConstellationGeometry.nodeCount;
      final nodeIndex = (longitudeDegrees / sectorSpan).floor();
      final planetColor = _planetColor(body.planet);
      connections.add((
        start: position.clone(),
        end: Astara3dFilmConstellationGeometry.nodePositionForIndex(nodeIndex),
        color: Vector4(
          planetColor.r,
          planetColor.g,
          planetColor.b,
          _filmConstellationConnectorOpacity,
        ),
      ));
    }
    graph.filmConstellationConnections.addAll(connections);

    final nodeMaterial = await _createZodiacTintMaterial(
      viewer,
      graph,
      color: _filmConstellationNodeColor,
      opacity: 1,
      hasVertexColors: true,
    );
    await nodeMaterial.setDepthWriteEnabled(false);
    final nodes = await viewer.createGeometry(
      Astara3dFilmConstellationGeometry.createNodes(),
      materialInstances: [nodeMaterial],
    );
    if (generation != _generation) return;
    await _registerAsset(
      viewer,
      graph,
      null,
      nodes,
      visibilityLayer: _zodiacLayer,
    );
    await _setAssetLayerMask(viewer, nodes, 0);
    graph.filmConstellationNodes = nodes;
    graph.filmConstellationNodeColorBuffer = nodes.getVertexBuffer();

    final ringMaterial = await _createZodiacTintMaterial(
      viewer,
      graph,
      color: _filmConstellationRingColor,
      opacity: 0.84,
      hasVertexColors: true,
    );
    await ringMaterial.setDepthWriteEnabled(false);
    final ringLinks = await viewer.createGeometry(
      Astara3dFilmConstellationGeometry.createRingLinks(),
      materialInstances: [ringMaterial],
    );
    if (generation != _generation) return;
    await _registerAsset(
      viewer,
      graph,
      null,
      ringLinks,
      visibilityLayer: _zodiacLayer,
    );
    await _setAssetLayerMask(viewer, ringLinks, 0);
    graph.filmConstellationRingLinks = ringLinks;
    graph.filmConstellationRingLinkColorBuffer = ringLinks.getVertexBuffer();

    final ringHaloMaterial = await _createZodiacTintMaterial(
      viewer,
      graph,
      color: _filmConstellationRingColor,
      opacity: _filmConstellationHaloOpacity,
      hasVertexColors: true,
    );
    await ringHaloMaterial.setDepthWriteEnabled(false);
    final ringLinkHalos = await viewer.createGeometry(
      Astara3dFilmConstellationGeometry.createRingLinkHalos(),
      materialInstances: [ringHaloMaterial],
    );
    if (generation != _generation) return;
    await _registerAsset(
      viewer,
      graph,
      null,
      ringLinkHalos,
      visibilityLayer: _zodiacLayer,
    );
    await _setAssetLayerMask(viewer, ringLinkHalos, 0);
    graph.filmConstellationRingLinkHalos = ringLinkHalos;
    graph.filmConstellationRingLinkHaloColorBuffer = ringLinkHalos
        .getVertexBuffer();

    if (connections.isEmpty) return;
    final connectorMaterial = await _createZodiacTintMaterial(
      viewer,
      graph,
      color: Colors.white,
      opacity: 1,
      hasVertexColors: true,
    );
    await connectorMaterial.setDepthWriteEnabled(false);
    final planetConnectors = await viewer.createGeometry(
      Astara3dFilmConstellationGeometry.createPlanetConnectors(connections),
      materialInstances: [connectorMaterial],
    );
    if (generation != _generation) return;
    await _registerAsset(
      viewer,
      graph,
      null,
      planetConnectors,
      visibilityLayer: _zodiacLayer,
    );
    await _setAssetLayerMask(viewer, planetConnectors, 0);
    graph.filmConstellationPlanetConnectors = planetConnectors;
    graph.filmConstellationPlanetConnectorColorBuffer = planetConnectors
        .getVertexBuffer();

    final connectorHaloMaterial = await _createZodiacTintMaterial(
      viewer,
      graph,
      color: Colors.white,
      opacity: _filmConstellationHaloOpacity,
      hasVertexColors: true,
    );
    await connectorHaloMaterial.setDepthWriteEnabled(false);
    final planetConnectorHalos = await viewer.createGeometry(
      Astara3dFilmConstellationGeometry.createPlanetConnectorHalos(connections),
      materialInstances: [connectorHaloMaterial],
    );
    if (generation != _generation) return;
    await _registerAsset(
      viewer,
      graph,
      null,
      planetConnectorHalos,
      visibilityLayer: _zodiacLayer,
    );
    await _setAssetLayerMask(viewer, planetConnectorHalos, 0);
    graph.filmConstellationPlanetConnectorHalos = planetConnectorHalos;
    graph.filmConstellationPlanetConnectorHaloColorBuffer = planetConnectorHalos
        .getVertexBuffer();
  }

  Geometry _filmSpiralConnectorGeometry(int elementIndex) {
    final vertices = <double>[];
    final indices = <int>[];
    const radius = Astara3dFilmWheelGeometry.spiralRadius;
    const halfWidth = _filmSpiralConnectorWidth / 2;

    for (var boundary = 1; boundary < 12; boundary++) {
      if (boundary % _filmSpiralElementColors.length != elementIndex) continue;
      final angle = boundary * math.pi / 6;
      final sin = math.sin(angle);
      final cos = math.cos(angle);
      final centerX = sin * radius;
      final centerZ = -cos * radius;
      final height = Astara3dFilmWheelGeometry.spiralHeight * boundary / 12;
      final first = vertices.length ~/ 3;
      vertices.addAll([
        centerX - cos * halfWidth,
        0,
        centerZ - sin * halfWidth,
        centerX + cos * halfWidth,
        0,
        centerZ + sin * halfWidth,
        centerX + cos * halfWidth,
        height,
        centerZ + sin * halfWidth,
        centerX - cos * halfWidth,
        height,
        centerZ - sin * halfWidth,
      ]);
      indices.addAll([
        first,
        first + 1,
        first + 2,
        first,
        first + 2,
        first + 3,
      ]);
    }

    return Geometry(Float32List.fromList(vertices), indices);
  }

  Future<void> _createTransitOrbit(
    ThermionViewer viewer,
    _SceneGraph graph,
  ) async {
    final orbitVertices = <double>[];
    final orbitIndices = <int>[];
    for (var segment = 0; segment <= _transitOrbitSegments; segment++) {
      final angle = segment * math.pi * 2 / _transitOrbitSegments;
      const inner = _transitOrbitRadius - _transitOrbitWidth / 2;
      const outer = _transitOrbitRadius + _transitOrbitWidth / 2;
      orbitVertices.addAll([
        math.sin(angle) * inner,
        _transitOrbitHeight,
        -math.cos(angle) * inner,
        math.sin(angle) * outer,
        _transitOrbitHeight,
        -math.cos(angle) * outer,
      ]);
      if (segment < _transitOrbitSegments) {
        final first = segment * 2;
        orbitIndices.addAll([
          first,
          first + 1,
          first + 3,
          first,
          first + 3,
          first + 2,
        ]);
      }
    }
    final orbitMaterial = await viewer.app.createUbershaderMaterialInstance(
      doubleSided: true,
      unlit: true,
      alphaMode: AlphaMode.BLEND,
    );
    graph.materials.add(orbitMaterial);
    await orbitMaterial.setParameterFloat4(
      'baseColorFactor',
      0.08,
      0.42,
      0.58,
      0.7,
    );
    await orbitMaterial.setParameterInt('baseColorIndex', -1);
    final orbit = await viewer.createGeometry(
      Geometry(Float32List.fromList(orbitVertices), orbitIndices),
      materialInstances: [orbitMaterial],
    );
    await _registerAsset(
      viewer,
      graph,
      null,
      orbit,
      visibilityLayer: _transitLayer,
    );
    graph.transitOrbit = orbit;
  }

  bool _isTransitSceneCurrent(ThermionViewer viewer, int generation) =>
      mounted &&
      generation == _generation &&
      identical(viewer, _viewer) &&
      !_graph.isClosing;

  Future<void> _createConjunctionLinks(
    ThermionViewer viewer,
    _SceneGraph graph,
  ) async {
    final material = await _createTrackedMaterial(
      graph,
      () => viewer.app.createUbershaderMaterialInstance(
        doubleSided: true,
        unlit: true,
        alphaMode: AlphaMode.BLEND,
      ),
      configure: (material) async {
        await material.setParameterFloat4(
          'baseColorFactor',
          0.72,
          0.9,
          1,
          0.88,
        );
        await material.setParameterInt('baseColorIndex', -1);
        await material.setDepthWriteEnabled(false);
      },
    );
    if (graph.isClosing) return;
    final asset = await viewer.createGeometry(
      Astara3dConjunctionGeometry.emptyGeometry(),
      materialInstances: [material],
    );
    if (graph.isClosing) return;
    graph.conjunctionLinks = asset;
    graph.conjunctionLinkBuffer = asset.getVertexBuffer();
    await _registerAsset(
      viewer,
      graph,
      null,
      asset,
      visibilityLayer: _transitLayer,
    );
    for (final entity in [asset.entity, ...await asset.getChildEntities()]) {
      if (viewer.app.renderableManager.isRenderable(entity)) {
        // The buffer starts empty and is updated as transit positions change.
        await viewer.app.renderableManager.setCulling(entity, false);
      }
    }
    await _setAssetLayerMask(viewer, asset, 0);
  }

  bool _canLoadTransitAssets(ThermionViewer viewer, int generation) =>
      _isTransitSceneCurrent(viewer, generation) &&
      widget.isActive &&
      widget.isExploring &&
      widget.showTransits;

  bool _hasTransitAsset(AstrologyPlanet planet) =>
      _graph.transitAssets.containsKey(planet) &&
      _graph.transitIndicators.containsKey(planet);

  bool _transitAssetsReady(Map<AstrologyPlanet, double> positions) =>
      positions.keys.every(
        (planet) =>
            _hasTransitAsset(planet) ||
            _graph.failedTransitAssets.contains(planet),
      );

  bool _hasMissingTransitAssets(Map<AstrologyPlanet, double> positions) =>
      positions.keys.any(
        (planet) =>
            !_hasTransitAsset(planet) &&
            !_graph.failedTransitAssets.contains(planet),
      );

  Future<void> _ensureTransitAssets(ThermionViewer viewer, int generation) {
    if (!_canLoadTransitAssets(viewer, generation)) {
      return Future<void>.value();
    }
    if (!_hasMissingTransitAssets(
      _validTransitPositions(widget.transitResult),
    )) {
      return Future<void>.value();
    }
    final requestRevision = ++_transitAssetsRequestRevision;
    final pending = _transitAssetsLoad;
    if (pending != null) return pending;

    late final Future<void> loading;
    loading = _loadTransitAssets(viewer, generation)
        .catchError((Object error) {
          if (_isTransitSceneCurrent(viewer, generation)) _reportError(error);
        })
        .whenComplete(() {
          if (!identical(_transitAssetsLoad, loading)) return;
          _transitAssetsLoad = null;
          if (_transitAssetsRequestRevision != requestRevision &&
              _canLoadTransitAssets(viewer, generation) &&
              _hasMissingTransitAssets(
                _validTransitPositions(widget.transitResult),
              )) {
            unawaited(_ensureTransitAssets(viewer, generation));
          }
        });
    _transitAssetsLoad = loading;
    return loading;
  }

  Future<void> _loadTransitAssets(ThermionViewer viewer, int generation) async {
    final graph = _graph;
    var didLoadAsset = false;
    while (_canLoadTransitAssets(viewer, generation)) {
      final positions = _validTransitPositions(widget.transitResult);
      AstrologyPlanet? nextPlanet;
      for (final planet in _transitPlanets) {
        if (positions.containsKey(planet) &&
            !_hasTransitAsset(planet) &&
            !graph.failedTransitAssets.contains(planet)) {
          nextPlanet = planet;
          break;
        }
      }
      if (nextPlanet == null) break;

      final planet = nextPlanet;
      try {
        await _createTransitBody(
          viewer,
          graph,
          planet,
          _transitPoint(planet, positions[planet]!),
          generation,
        );
        if (_hasTransitAsset(planet)) didLoadAsset = true;
      } catch (error) {
        if (!_isTransitSceneCurrent(viewer, generation)) return;
        graph.failedTransitAssets.add(planet);
        didLoadAsset = true;
        _reportError(error);
      }
    }

    if (!_isTransitSceneCurrent(viewer, generation)) return;
    _sceneInput.updateTargets(graph.targets);
    final positions = _validTransitPositions(widget.transitResult);
    if (!_canLoadTransitAssets(viewer, generation) ||
        !_transitAssetsReady(positions) ||
        !didLoadAsset) {
      return;
    }

    _transitPositionsDirty = true;
    await _syncSceneVisibility(force: true, updateTransitPositions: true);
    if (!_isTransitSceneCurrent(viewer, generation)) return;
    final selectedTransit = _transitPlanetForTarget(widget.selectedTargetId);
    if ((selectedTransit != null &&
            graph.positions.containsKey(_transitTargetId(selectedTransit))) ||
        _visibleConjunctions().isNotEmpty) {
      _lastFocusKey = null;
      _syncFocus();
      _syncHighlight();
    }
  }

  Future<void> _createTransitBody(
    ThermionViewer viewer,
    _SceneGraph graph,
    AstrologyPlanet planet,
    Vector3 position,
    int generation,
  ) async {
    final id = _transitTargetId(planet);
    final radius = _planetRadius(planet, transit: true);
    final modelPath = Astara3dAssetFit.planetModelPath(planet);
    ThermionAsset? body;
    MaterialInstance? bodyMaterial;
    ThermionAsset? indicator;
    ThermionAsset? planetGlow;
    _PlanetGlowPulse? planetGlowPulse;
    MaterialInstance? indicatorMaterial;
    try {
      if (planet == AstrologyPlanet.sun) {
        body = await _loadSun(viewer, position, radius: radius);
        if (!_isTransitSceneCurrent(viewer, generation)) return;
        await _registerAsset(
          viewer,
          graph,
          id,
          body,
          visibilityLayer: _transitLayer,
        );
      } else if (modelPath != null) {
        body = await _loadPlanetModel(
          viewer,
          planet,
          modelPath,
          position,
          radius: radius,
        );
        if (!_isTransitSceneCurrent(viewer, generation)) return;
        if (planet == AstrologyPlanet.saturn) {
          await _applySaturnTextures(viewer, graph, body, targetId: id);
        }
        if (!_isTransitSceneCurrent(viewer, generation)) return;
        await _registerAsset(
          viewer,
          graph,
          id,
          body,
          visibilityLayer: _transitLayer,
        );
      } else {
        final surface = await _planetSurfaceTexture(viewer, graph, planet);
        if (!_isTransitSceneCurrent(viewer, generation)) return;
        final marker = await _createMarker(
          viewer,
          graph: graph,
          targetId: id,
          position: position,
          radius: radius,
          color: surface == null
              ? _planetColor(planet)
              : _planetSurfaceTint(planet),
          baseColorTexture: surface?.texture,
          textureSampler: surface?.sampler,
          visibilityLayer: _transitLayer,
          latitudeBands: 18,
          longitudeBands: 24,
          lit: planet != AstrologyPlanet.moon,
        );
        body = marker.$1;
        bodyMaterial = marker.$2;
      }
      if (!_isTransitSceneCurrent(viewer, generation)) return;
      if (_isLunarNode(planet)) {
        await _createNodeAccretionRings(
          viewer,
          graph,
          targetId: id,
          planet: planet,
          position: position,
          radius: radius,
          visibilityLayer: _transitLayer,
          generation: generation,
        );
        if (!_isTransitSceneCurrent(viewer, generation)) return;
      }

      // Keep the partially built planet hidden until its indicator is ready.
      await _setAssetLayerMask(viewer, body, 0);
      for (final ring in graph.nodeAccretionRingAssetsByTargetId[id] ?? []) {
        await _setAssetLayerMask(viewer, ring, 0);
        if (!_isTransitSceneCurrent(viewer, generation)) return;
      }
      if (!_isTransitSceneCurrent(viewer, generation)) return;
      graph.transitAssets[planet] = body;
      graph.planetSpinAssets[id] = (
        planet: planet,
        asset: body,
        baseTransform: await body.getLocalTransform(),
        localPole: _planetAxialSpinPole(planet),
        poleAlignment: _planetAxialSpinAlignment(planet),
      );
      if (!_isTransitSceneCurrent(viewer, generation)) return;
      final glow = await _createPlanetGlow(
        viewer,
        graph,
        planet,
        id,
        position,
        generation: generation,
        visibilityLayer: _transitLayer,
      );
      if (glow == null || !_isTransitSceneCurrent(viewer, generation)) return;
      planetGlow = glow.asset;
      planetGlowPulse = glow.pulse;
      await _setAssetLayerMask(viewer, planetGlow, 0);
      if (!_isTransitSceneCurrent(viewer, generation)) return;
      graph.transitPlanetGlows[planet] = planetGlow;
      graph.planetGlowPulses[id] = glow.pulse;

      // A cyan equatorial ring keeps the transit layer recognizable while
      // leaving each planet's surface material and colors intact.
      indicatorMaterial = await _createTrackedMaterial(
        graph,
        () => viewer.app.createUbershaderMaterialInstance(
          doubleSided: true,
          unlit: true,
          alphaMode: AlphaMode.BLEND,
        ),
        configure: (material) async {
          await material.setParameterFloat4(
            'baseColorFactor',
            _transitPlanetColor.r,
            _transitPlanetColor.g,
            _transitPlanetColor.b,
            0.45,
          );
          await material.setParameterInt('baseColorIndex', -1);
        },
      );
      if (!_isTransitSceneCurrent(viewer, generation)) return;
      try {
        indicator = await viewer.createGeometry(
          _createTransitIndicatorGeometry(radius),
          materialInstances: [indicatorMaterial],
        );
      } catch (_) {
        // Geometry creation may fail after native allocation without returning
        // an asset handle; keep its material out of the onDispose sweep.
        graph.quarantineMaterial(indicatorMaterial);
        rethrow;
      }
      if (!_isTransitSceneCurrent(viewer, generation)) return;
      final indicatorPosition = Vector3(
        position.x,
        position.y + 0.015,
        position.z,
      );
      await indicator.setTransform(
        Matrix4.identity()..setTranslation(indicatorPosition),
      );
      await _registerAsset(
        viewer,
        graph,
        null,
        indicator,
        visibilityLayer: _transitLayer,
      );
      await _setAssetLayerMask(viewer, indicator, 0);
      if (!_isTransitSceneCurrent(viewer, generation)) return;
      graph.transitIndicators[planet] = indicator;
      graph.targetMaterials[id] = indicatorMaterial;
    } catch (_) {
      if (_isTransitSceneCurrent(viewer, generation)) {
        final ownsTransitBody =
            body != null &&
            (identical(graph.transitAssets[planet], body) ||
                identical(graph.planetSpinAssets[id]?.asset, body));
        final indicatorDestroyed =
            indicator == null ||
            await _destroyAssetOrQuarantine(
              viewer,
              graph,
              indicator,
              material: indicatorMaterial,
            );
        if (body != null) {
          await _destroyAssetOrQuarantine(
            viewer,
            graph,
            body,
            material: bodyMaterial,
          );
        }
        final planetGlowDestroyed =
            planetGlow == null ||
            await _destroyAssetOrQuarantine(
              viewer,
              graph,
              planetGlow,
              material: planetGlowPulse?.material,
            );
        final glowPulse = planetGlowPulse;
        if (glowPulse != null) {
          if (identical(graph.planetGlowPulses[id], glowPulse)) {
            graph.planetGlowPulses.remove(id);
          }
          if (planetGlowDestroyed &&
              graph.materials.contains(glowPulse.material)) {
            try {
              await glowPulse.material.destroy();
              graph.materials.remove(glowPulse.material);
            } catch (_) {}
          }
        }
        if (indicatorMaterial != null &&
            indicatorDestroyed &&
            graph.materials.contains(indicatorMaterial)) {
          try {
            await indicatorMaterial.destroy();
            graph.materials.remove(indicatorMaterial);
          } catch (_) {}
        }
        if (body != null && identical(graph.transitAssets[planet], body)) {
          graph.transitAssets.remove(planet);
        }
        if (body != null &&
            identical(graph.planetSpinAssets[id]?.asset, body)) {
          graph.planetSpinAssets.remove(id);
        }
        if (ownsTransitBody) {
          graph.planetSpinAnglesRadians.remove(id);
          graph.positions.remove(id);
        }
        final nodeRings = graph.nodeAccretionRingAssetsByTargetId.remove(id);
        final nodeRingPulses = graph.nodeAccretionRingPulsesByTargetId.remove(
          id,
        );
        final nodeRingDestructionResults = <bool>[];
        if (nodeRings != null) {
          for (var index = 0; index < nodeRings.length; index++) {
            nodeRingDestructionResults.add(
              await _destroyAssetOrQuarantine(
                viewer,
                graph,
                nodeRings[index],
                material:
                    nodeRingPulses != null && index < nodeRingPulses.length
                    ? nodeRingPulses[index].material
                    : null,
              ),
            );
          }
        }
        if (nodeRingPulses != null) {
          for (var index = 0; index < nodeRingPulses.length; index++) {
            final pulse = nodeRingPulses[index];
            final ringDestroyed =
                index < nodeRingDestructionResults.length &&
                nodeRingDestructionResults[index];
            if (ringDestroyed) {
              try {
                await pulse.material.destroy();
                graph.materials.remove(pulse.material);
              } catch (_) {}
            } else if (nodeRings != null && index < nodeRings.length) {
              graph.quarantine(nodeRings[index], pulse.material);
            }
          }
        }
        if (planetGlow != null &&
            identical(graph.transitPlanetGlows[planet], planetGlow)) {
          graph.transitPlanetGlows.remove(planet);
        }
        graph.transitIndicators.remove(planet);
        graph.saturnRingEntitiesByTargetId.remove(id);
        graph.targets.removeWhere((_, targetId) => targetId == id);
        graph.targetMaterials.remove(id);
      }
      rethrow;
    }
  }

  Future<bool> _destroyAssetOrQuarantine(
    ThermionViewer viewer,
    _SceneGraph graph,
    ThermionAsset asset, {
    MaterialInstance? material,
  }) async {
    try {
      await viewer.destroyAsset(asset);
      return true;
    } catch (_) {
      // Thermion drops viewer tracking before native destruction completes.
      // Keep a possibly live renderable and its material out of the onDispose
      // material sweep; native resources may remain until engine shutdown.
      graph.quarantine(asset, material);
      return false;
    }
  }

  Geometry _createTransitIndicatorGeometry(double planetRadius) {
    const segments = 64;
    const halfWidth = 0.00125;
    final innerRadius = planetRadius * 1.38;
    final outerRadius = innerRadius + halfWidth * 2;
    final vertices = <double>[];
    final indices = <int>[];
    for (var segment = 0; segment <= segments; segment++) {
      final angle = segment * math.pi * 2 / segments;
      final sin = math.sin(angle);
      final cos = math.cos(angle);
      vertices.addAll([
        sin * innerRadius,
        0,
        -cos * innerRadius,
        sin * outerRadius,
        0,
        -cos * outerRadius,
      ]);
      if (segment < segments) {
        final first = segment * 2;
        indices.addAll([
          first,
          first + 1,
          first + 3,
          first,
          first + 3,
          first + 2,
        ]);
      }
    }
    return Geometry(Float32List.fromList(vertices), indices);
  }

  Future<void> _setAssetLayerMask(
    ThermionViewer viewer,
    ThermionAsset asset,
    int mask,
  ) async {
    final entities = [asset.entity, ...await asset.getChildEntities()];
    for (final entity in entities) {
      if (!viewer.app.renderableManager.isRenderable(entity)) continue;
      await viewer.app.renderableManager.setLayerMask(entity, 0xff, mask);
    }
  }

  Future<void> _syncPlanarDialVisibility(
    ThermionViewer viewer,
    _SceneGraph graph, {
    required bool visible,
    required bool Function() isCurrent,
  }) async {
    final bandVisible =
        visible &&
        Astara3dSceneFocus.showFlatBandDials(
          isExploring: widget.isExploring,
          selectedTargetId: widget.selectedTargetId,
        );
    final zodiacDiskVisible = Astara3dSceneFocus.showFlatZodiacDisk(
      planarGuides: visible,
      isExploring: widget.isExploring,
      selectedTargetId: widget.selectedTargetId,
      cameraDistance: _cameraDistanceFromCenter,
    );
    if (graph.planarDialsVisible == visible &&
        graph.planarBandsVisible == bandVisible &&
        graph.zodiacDiskVisible == zodiacDiskVisible) {
      return;
    }
    final bandMask = bandVisible ? 1 << _zodiacLayer.value : 0;
    for (final asset in <ThermionAsset?>[
      graph.nakshatraPlanarDial,
      graph.zodiacHouseGuides,
    ]) {
      if (!isCurrent()) return;
      if (asset == null) continue;
      await _setAssetLayerMask(viewer, asset, bandMask);
    }
    final zodiacMask = (bandVisible || zodiacDiskVisible)
        ? 1 << _zodiacLayer.value
        : 0;
    if (isCurrent() && graph.zodiacPlanarDial != null) {
      await _setAssetLayerMask(viewer, graph.zodiacPlanarDial!, zodiacMask);
    }
    final zodiacDiskMask = widget.isExploring && zodiacDiskVisible
        ? 1 << _zodiacLayer.value
        : 0;
    for (final asset in <ThermionAsset?>[
      graph.zodiacSectorFill,
      ...graph.zodiacFlatSectors,
      ...graph.zodiacFlatSignatures,
    ]) {
      if (!isCurrent()) return;
      if (asset == null) continue;
      await _setAssetLayerMask(viewer, asset, zodiacDiskMask);
    }
    if (isCurrent()) {
      graph.planarDialsVisible = visible;
      graph.planarBandsVisible = bandVisible;
      graph.zodiacDiskVisible = zodiacDiskVisible;
    }
  }

  Future<void> _createZodiacWheel(
    ThermionViewer viewer,
    _SceneGraph graph, {
    required Map<int, ZodiacSign> houseSigns,
  }) async {
    final diskMaterial = await _createZodiacTintMaterial(
      viewer,
      graph,
      color: const Color(0xff08111b),
      opacity: 0.24,
    );
    final disk = await viewer.createGeometry(
      Astara3dZodiacWheelGeometry.createSectorFills(),
      materialInstances: [diskMaterial],
    );
    await _registerAsset(
      viewer,
      graph,
      null,
      disk,
      visibilityLayer: _zodiacLayer,
    );
    graph.zodiacSectorFill = disk;

    for (final sign in ZodiacSign.values.take(12)) {
      final sectorMaterial = await _createZodiacTintMaterial(
        viewer,
        graph,
        color: _zodiacSignColors[sign.index],
        opacity: 0.22,
      );
      final sector = await viewer.createGeometry(
        Astara3dZodiacWheelGeometry.createSignSector(sign.index),
        materialInstances: [sectorMaterial],
      );
      await _registerAsset(
        viewer,
        graph,
        null,
        sector,
        visibilityLayer: _zodiacLayer,
      );
      graph.zodiacFlatSectors.add(sector);

      final haloMaterial = await _createZodiacTintMaterial(
        viewer,
        graph,
        color: _zodiacSignColors[sign.index],
        opacity: 0.18,
      );
      await haloMaterial.setDepthWriteEnabled(false);
      final signatureHalo = await viewer.createGeometry(
        Astara3dZodiacSignatureGeometry.createFlatSign(
          sign.index,
          strokeWidth: 0.012,
        ),
        materialInstances: [haloMaterial],
      );
      await _registerAsset(
        viewer,
        graph,
        null,
        signatureHalo,
        visibilityLayer: _zodiacLayer,
      );
      graph.zodiacFlatSignatures.add(signatureHalo);

      final signatureMaterial = await _createZodiacTintMaterial(
        viewer,
        graph,
        color: _zodiacSignColors[sign.index],
        opacity: 0.55,
      );
      await signatureMaterial.setDepthWriteEnabled(false);
      final signature = await viewer.createGeometry(
        Astara3dZodiacSignatureGeometry.createFlatSign(sign.index),
        materialInstances: [signatureMaterial],
      );
      await _registerAsset(
        viewer,
        graph,
        null,
        signature,
        visibilityLayer: _zodiacLayer,
      );
      graph.zodiacFlatSignatures.add(signature);
    }

    final signatureStarsMaterial = await _createZodiacTintMaterial(
      viewer,
      graph,
      color: Colors.white,
      opacity: 0.9,
      hasVertexColors: true,
    );
    await signatureStarsMaterial.setDepthWriteEnabled(false);
    final starGeometry = Astara3dZodiacSignatureGeometry.createFlatStars();
    final signatureStars = await viewer.createGeometry(
      starGeometry,
      materialInstances: [signatureStarsMaterial],
    );
    await _registerAsset(
      viewer,
      graph,
      null,
      signatureStars,
      visibilityLayer: _zodiacLayer,
    );
    graph.zodiacFlatSignatures.add(signatureStars);
    graph.zodiacSignatureStarBuffer = signatureStars.getVertexBuffer();
    graph.zodiacSignatureStarColors = starGeometry.colors;

    for (final sign in ZodiacSign.values.take(12)) {
      final sectorMaterial = await _createZodiacBandMaterial(
        viewer,
        graph,
        color: _zodiacBandColor(_zodiacSignColors[sign.index]),
        opacity: Astara3dSceneFocus.zodiacSectorBaseOpacity,
      );
      final sector = await viewer.createGeometry(
        Astara3dCelestialBandGeometry.createLatitudeSector(
          index: sign.index,
          sectorCount: Astara3dZodiacWheelGeometry.sectorCount,
          radius: _celestialBandRadius,
          minLatitudeDegrees: 0,
          maxLatitudeDegrees: 15,
          thickness: _celestialBandThickness,
          vertexColorAtLatitude: (latitude) {
            final t = (latitude / 15).clamp(0.0, 1.0);
            final brightness = 0.55 + 0.45 * t;
            return (
              r: brightness,
              g: brightness,
              b: brightness,
              a: 0.55 - 0.2 * t,
            );
          },
        ),
        materialInstances: [sectorMaterial],
      );
      graph.zodiacSignSectorMaterials[sign.index] = sectorMaterial;
      await _registerAsset(
        viewer,
        graph,
        _signTargetId(sign),
        sector,
        visibilityLayer: _zodiacLayer,
      );
    }

    final material = await viewer.app.createUbershaderMaterialInstance(
      doubleSided: true,
      unlit: true,
      alphaMode: AlphaMode.BLEND,
    );
    graph.materials.add(material);
    graph.zodiacWheelMaterial = material;
    await material.setParameterFloat4(
      'baseColorFactor',
      _zodiacWheelColor.r,
      _zodiacWheelColor.g,
      _zodiacWheelColor.b,
      0.62,
    );
    await material.setParameterInt('baseColorIndex', -1);
    final asset = await viewer.createGeometry(
      Astara3dZodiacWheelGeometry.create(houseSigns: houseSigns),
      materialInstances: [material],
    );
    await _registerAsset(
      viewer,
      graph,
      null,
      asset,
      visibilityLayer: _zodiacLayer,
    );
    graph.zodiacPlanarDial = asset;
    final natalTrack = await viewer.createGeometry(
      Astara3dZodiacWheelGeometry.createNatalTrack(),
      materialInstances: [material],
    );
    await _registerAsset(
      viewer,
      graph,
      null,
      natalTrack,
      visibilityLayer: _planetLayer,
    );

    final houseGuideMaterial = await viewer.app
        .createUbershaderMaterialInstance(
          doubleSided: true,
          unlit: true,
          alphaMode: AlphaMode.BLEND,
        );
    graph.materials.add(houseGuideMaterial);
    await houseGuideMaterial.setParameterFloat4(
      'baseColorFactor',
      _zodiacWheelColor.r,
      _zodiacWheelColor.g,
      _zodiacWheelColor.b,
      0.2,
    );
    await houseGuideMaterial.setParameterInt('baseColorIndex', -1);
    final houseGuides = await viewer.createGeometry(
      Astara3dZodiacWheelGeometry.createAmbientHouseGuides(),
      materialInstances: [houseGuideMaterial],
    );
    await _registerAsset(
      viewer,
      graph,
      null,
      houseGuides,
      visibilityLayer: _zodiacLayer,
    );
    await houseGuides.setTransform(_zodiacHouseGuidesTransform());
    graph.zodiacHouseGuides = houseGuides;
  }

  Future<MaterialInstance> _createZodiacTintMaterial(
    ThermionViewer viewer,
    _SceneGraph graph, {
    required Color color,
    required double opacity,
    bool hasVertexColors = false,
  }) async {
    final material = await viewer.app.createUbershaderMaterialInstance(
      doubleSided: true,
      unlit: true,
      hasVertexColors: hasVertexColors,
      alphaMode: AlphaMode.BLEND,
    );
    graph.materials.add(material);
    await material.setParameterFloat4(
      'baseColorFactor',
      color.r,
      color.g,
      color.b,
      opacity,
    );
    await material.setParameterInt('baseColorIndex', -1);
    return material;
  }

  Future<MaterialInstance> _createZodiacGlyphDiagnosticMaterial(
    ThermionViewer viewer,
    _SceneGraph graph,
  ) async {
    final material = await viewer.app.createUbershaderMaterialInstance(
      doubleSided: true,
      alphaMode: AlphaMode.OPAQUE,
    );
    graph.materials.add(material);
    await material.setParameterFloat4('baseColorFactor', 0.78, 0.68, 0.54, 1);
    await material.setParameterInt('baseColorIndex', -1);
    await material.setParameterFloat('metallicFactor', 0);
    await material.setParameterFloat('roughnessFactor', 0.55);
    return material;
  }

  Future<MaterialInstance> _createZodiacGlyphCalibrationMaterial(
    ThermionViewer viewer,
    _SceneGraph graph,
  ) async {
    final material = await viewer.app.createUbershaderMaterialInstance(
      doubleSided: true,
      alphaMode: AlphaMode.OPAQUE,
    );
    graph.materials.add(material);
    await material.setParameterFloat4('baseColorFactor', 0.5, 0.5, 0.5, 1);
    await material.setParameterInt('baseColorIndex', -1);
    await material.setParameterFloat('metallicFactor', 0);
    await material.setParameterFloat('roughnessFactor', 0.8);
    return material;
  }

  Future<MaterialInstance> _createZodiacBandMaterial(
    ThermionViewer viewer,
    _SceneGraph graph, {
    required Color color,
    required double opacity,
  }) async {
    final material = await viewer.app.createUbershaderMaterialInstance(
      doubleSided: false,
      unlit: true,
      hasVertexColors: true,
      alphaMode: AlphaMode.BLEND,
    );
    graph.materials.add(material);
    await material.setParameterFloat4(
      'baseColorFactor',
      color.r,
      color.g,
      color.b,
      opacity,
    );
    await material.setParameterInt('baseColorIndex', -1);
    await material.setDepthWriteEnabled(false);
    return material;
  }

  static Color _zodiacBandColor(Color signColor) =>
      Color.lerp(const Color(0xff5a492b), signColor, 0.28)!;

  Matrix4 _zodiacHouseGuidesTransform() {
    // House guides inherit the chart root yaw so they remain aligned with cusps.
    return Matrix4.identity();
  }

  Future<void> _createNakshatraRing(
    ThermionViewer viewer,
    _SceneGraph graph,
  ) async {
    // The 15–30° band is transparent; selection uses its spherical hit test.
    final dialMarks = await viewer.createGeometry(
      Astara3dNakshatraGeometry.createDial(),
      materialInstances: [
        await _createZodiacTintMaterial(
          viewer,
          graph,
          color: const Color(0xffa8bbdf),
          opacity: 0.72,
        ),
      ],
    );
    await _registerAsset(
      viewer,
      graph,
      null,
      dialMarks,
      visibilityLayer: _zodiacLayer,
    );
    graph.nakshatraPlanarDial = dialMarks;
  }

  Future<void> _createNakshatraTargets(
    ThermionViewer viewer,
    _SceneGraph graph,
    int generation,
  ) async {
    final highlightMaterial = await viewer.app.createUbershaderMaterialInstance(
      doubleSided: true,
      unlit: true,
      alphaMode: AlphaMode.BLEND,
    );
    graph.materials.add(highlightMaterial);
    await highlightMaterial.setParameterFloat4(
      'baseColorFactor',
      0.68,
      0.62,
      0.96,
      Astara3dSceneFocus.nakshatraSelectionOpacity,
    );
    await highlightMaterial.setParameterInt('baseColorIndex', -1);
    await highlightMaterial.setDepthWriteEnabled(false);

    for (var index = 0; index < _nakshatraCount; index++) {
      if (generation != _generation) return;
      final id = _nakshatraTargetId(index);
      final longitude = (index + 0.5) * 360 / _nakshatraCount;
      final point = Astara3dCelestialCamera.pointAtLongitude(
        longitudeDegrees: longitude,
        radius: _nakshatraFocusPatternRadius,
        height: Astara3dDemoLayout.nakshatraArtworkHeight,
      );
      graph.positions[id] = Vector3(point.x, point.y, point.z);

      // Keep the Vedic band transparent, without a bright trim crossing
      // the foreground planet and the illuminated constellation.
      if (widget.chart.mode == AstrologyMode.vedic) continue;

      final highlight = await viewer.createGeometry(
        Astara3dCelestialBandGeometry.createLatitudeSector(
          index: index,
          sectorCount: _nakshatraCount,
          radius: _celestialBandRadius - _celestialBandThickness,
          minLatitudeDegrees: 15,
          maxLatitudeDegrees: 15.2,
          thickness: _celestialBandThickness,
        ),
        materialInstances: [highlightMaterial],
      );
      if (generation != _generation) return;
      await _registerAsset(
        viewer,
        graph,
        null,
        highlight,
        visibilityLayer: _zodiacLayer,
      );
      await _setAssetLayerMask(viewer, highlight, 0);
      graph.nakshatraHighlights[index] = highlight;
    }
  }

  Future<({ThermionAsset asset, _PlanetGlowPulse pulse})?> _createPlanetGlow(
    ThermionViewer viewer,
    _SceneGraph graph,
    AstrologyPlanet planet,
    String targetId,
    Vector3 position, {
    required int generation,
    required VisibilityLayers visibilityLayer,
    bool dasha = false,
  }) async {
    final texture = await _loadSceneTexture(
      viewer,
      graph,
      Astara3dNodeGlowGeometry.planetGlowTextureAsset,
      width: 64,
      height: 64,
      straightAlpha: true,
    );
    if (generation != _generation || graph.isClosing) return null;
    final glowColor = dasha
        ? const Color(0xfffff0bd)
        : _planetGlowColor(planet);
    final baseOpacity = dasha ? 0.46 : _planetGlowBaseOpacity(planet);
    final material = await _createTrackedMaterial(
      graph,
      () => viewer.app.createUbershaderMaterialInstance(
        doubleSided: true,
        unlit: true,
        hasBaseColorTexture: true,
        alphaMode: AlphaMode.BLEND,
      ),
      configure: (material) async {
        await material.setParameterFloat4(
          'baseColorFactor',
          glowColor.r,
          glowColor.g,
          glowColor.b,
          baseOpacity,
        );
        await material.setParameterInt('baseColorIndex', 0);
        await material.setParameterTexture(
          'baseColorMap',
          texture.texture,
          texture.sampler,
        );
        await material.setDepthWriteEnabled(false);
      },
    );
    if (generation != _generation || graph.isClosing) return null;
    final radius = _planetRadius(
      planet,
      transit: targetId.startsWith('transit-'),
    );
    final ThermionAsset asset;
    try {
      asset = await viewer.createGeometry(
        Astara3dNodeGlowGeometry.createBillboard(
          radius: radius * (dasha ? 4.6 : _planetGlowRadiusScale),
        ),
        materialInstances: [material],
      );
    } catch (_) {
      // Geometry creation can fail after native allocation without returning
      // an asset handle. Keep its material out of the later disposal sweep.
      graph.quarantineMaterial(material);
      rethrow;
    }
    if (generation != _generation || graph.isClosing) return null;
    try {
      final camera = _camera;
      if (camera == null) {
        await asset.setTransform(Matrix4.identity()..setTranslation(position));
      } else {
        final cameraModelMatrix = _chartLocalCameraModel(
          await camera.getModelMatrix(),
        );
        await asset.setTransform(
          _planetGlowTransform(
            cameraModelMatrix: cameraModelMatrix,
            position: position,
            planet: planet,
            targetId: targetId,
            dasha: dasha,
          ),
        );
      }
      await _registerAsset(
        viewer,
        graph,
        null,
        asset,
        visibilityLayer: visibilityLayer,
      );
      return (
        asset: asset,
        pulse: _PlanetGlowPulse(
          material: material,
          color: glowColor,
          baseOpacity: baseOpacity,
          phase: _planetGlowPhase(planet, targetId),
        ),
      );
    } catch (_) {
      final assetDestroyed = await _destroyAssetOrQuarantine(
        viewer,
        graph,
        asset,
        material: material,
      );
      if (assetDestroyed && graph.materials.contains(material)) {
        try {
          await material.destroy();
          graph.materials.remove(material);
        } catch (_) {}
      }
      rethrow;
    }
  }

  Future<void> _createNodeAccretionRings(
    ThermionViewer viewer,
    _SceneGraph graph, {
    required String targetId,
    required AstrologyPlanet planet,
    required Vector3 position,
    required double radius,
    required VisibilityLayers visibilityLayer,
    required int generation,
  }) async {
    final isRahu = planet == AstrologyPlanet.rahu;
    final ringSpecs = [
      (
        majorRadius: radius * 1.38,
        tubeRadius: radius * 0.026,
        color: isRahu ? const Color(0xffffe5c7) : const Color(0xfff6e8d4),
        opacity: 0.72,
        rotationZ: 0.14,
      ),
      (
        majorRadius: radius * 1.64,
        tubeRadius: radius * 0.018,
        color: isRahu ? const Color(0xffaa9bc8) : const Color(0xff9fb1c9),
        opacity: 0.32,
        rotationZ: -0.1,
      ),
    ];
    final assets = <ThermionAsset>[];
    final materials = <MaterialInstance>[];
    final pulses = <_NodeAccretionRingPulse>[];
    try {
      for (final spec in ringSpecs) {
        if (generation != _generation || graph.isClosing) return;
        final material = await _createTrackedMaterial(
          graph,
          () => viewer.app.createUbershaderMaterialInstance(
            doubleSided: true,
            unlit: true,
            alphaMode: AlphaMode.BLEND,
          ),
          configure: (material) async {
            await material.setParameterFloat4(
              'baseColorFactor',
              spec.color.r,
              spec.color.g,
              spec.color.b,
              spec.opacity,
            );
            await material.setParameterInt('baseColorIndex', -1);
          },
        );
        materials.add(material);
        if (generation != _generation || graph.isClosing) return;
        final asset = await viewer.createGeometry(
          Astara3dNodeAccretionGeometry.createTorus(
            majorRadius: spec.majorRadius,
            tubeRadius: spec.tubeRadius,
          ),
          materialInstances: [material],
        );
        if (generation != _generation || graph.isClosing) return;
        assets.add(asset);
        await asset.setTransform(
          _nodeAccretionRingTransform(position, spec.rotationZ),
        );
        await _registerAsset(
          viewer,
          graph,
          targetId,
          asset,
          visibilityLayer: visibilityLayer,
        );
        pulses.add(
          _NodeAccretionRingPulse(
            material: material,
            color: spec.color,
            baseOpacity: spec.opacity,
            phase: _planetGlowPhase(planet, targetId) + spec.rotationZ,
          ),
        );
      }
      graph.nodeAccretionRingAssetsByTargetId[targetId] = assets;
      graph.nodeAccretionRingPulsesByTargetId[targetId] = pulses;
    } catch (_) {
      final assetDestructionResults = <bool>[];
      for (var index = 0; index < assets.length; index++) {
        assetDestructionResults.add(
          await _destroyAssetOrQuarantine(
            viewer,
            graph,
            assets[index],
            material: index < materials.length ? materials[index] : null,
          ),
        );
      }
      for (var index = 0; index < materials.length; index++) {
        final material = materials[index];
        if (index >= assetDestructionResults.length) {
          // Geometry creation failed without returning a handle. The material
          // may still be referenced by an incompletely registered asset.
          graph.quarantineMaterial(material);
          continue;
        }
        if (!assetDestructionResults[index]) continue;
        try {
          await material.destroy();
          graph.materials.remove(material);
        } catch (_) {}
      }
      for (final asset in assets) {
        try {
          for (final entity in [
            asset.entity,
            ...await asset.getChildEntities(),
          ]) {
            graph.targets.remove(entity);
          }
        } catch (_) {}
      }
      rethrow;
    }
  }

  Matrix4 _nodeAccretionRingTransform(Vector3 position, double rotationZ) =>
      Matrix4.identity()
        ..setTranslation(position)
        ..rotateX(0.78)
        ..rotateY(0.12)
        ..rotateZ(rotationZ);

  Future<void> _createNakshatraConstellations(
    ThermionViewer viewer,
    _SceneGraph graph,
    int generation,
  ) async {
    for (final pattern in Astara3dNakshatraConstellations.patterns) {
      if (generation != _generation) return;
      final index = pattern.index;
      final longitudeDegrees =
          (index + 0.5) * Astara3dNakshatraConstellations.spanDegrees;
      final center = Astara3dCelestialCamera.pointAtLongitude(
        longitudeDegrees: longitudeDegrees,
        radius: _nakshatraFocusPatternRadius,
        height: Astara3dDemoLayout.nakshatraArtworkHeight,
      );
      final bytes = await rootBundle.load(
        Astara3dNakshatraRelicAssets.assetPathForIndex(index),
      );
      if (generation != _generation || graph.isClosing) return;
      final relic = await viewer.loadGltfFromBuffer(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        releaseSourceData: true,
      );
      if (generation != _generation || graph.isClosing) return;
      await _registerAsset(
        viewer,
        graph,
        _nakshatraTargetId(index),
        relic,
        visibilityLayer: _zodiacLayer,
      );
      if (generation != _generation || graph.isClosing) return;
      await relic.setTransform(
        Astara3dNakshatraRelicAssets.transformFor(
          center: Vector3(center.x, center.y, center.z),
          longitudeDegrees: longitudeDegrees,
          scale: Astara3dNakshatraRelicAssets.overviewScale,
        ),
      );
      graph.nakshatraConstellationMap.add(relic);
    }

    final haloMaterial = await viewer.app.createUbershaderMaterialInstance(
      doubleSided: true,
      unlit: true,
      hasVertexColors: true,
      alphaMode: AlphaMode.BLEND,
    );
    graph.materials.add(haloMaterial);
    await haloMaterial.setParameterFloat4(
      'baseColorFactor',
      1.0,
      1.0,
      1.0,
      _nakshatraOverviewHaloBaseOpacity,
    );
    await haloMaterial.setParameterInt('baseColorIndex', -1);
    await haloMaterial.setDepthWriteEnabled(false);
    graph.nakshatraConstellationHaloMaterial = haloMaterial;
    final halos = await viewer.createGeometry(
      Astara3dNakshatraGeometry.createConstellationHalos(
        natalIndices: graph.natalNakshatraIndices,
      ),
      materialInstances: [haloMaterial],
    );
    if (generation != _generation) return;
    await _registerAsset(
      viewer,
      graph,
      null,
      halos,
      visibilityLayer: _zodiacLayer,
    );
    graph.nakshatraConstellationMap.add(halos);

    final nodeGlowMaterial = await viewer.app.createUbershaderMaterialInstance(
      doubleSided: true,
      unlit: true,
      hasVertexColors: true,
      alphaMode: AlphaMode.BLEND,
    );
    graph.materials.add(nodeGlowMaterial);
    await nodeGlowMaterial.setParameterFloat4(
      'baseColorFactor',
      1.0,
      1.0,
      1.0,
      1.0,
    );
    await nodeGlowMaterial.setParameterInt('baseColorIndex', -1);
    await nodeGlowMaterial.setDepthWriteEnabled(false);
    graph.nakshatraConstellationNodeMaterial = nodeGlowMaterial;
    final nodeGlowGeometry =
        Astara3dNakshatraGeometry.createConstellationNodeGlows(
          natalIndices: graph.natalNakshatraIndices,
        );
    final nodeGlows = await viewer.createGeometry(
      nodeGlowGeometry,
      materialInstances: [nodeGlowMaterial],
    );
    if (generation != _generation) return;
    await _registerAsset(
      viewer,
      graph,
      null,
      nodeGlows,
      visibilityLayer: _zodiacLayer,
    );
    graph.nakshatraOverviewNodeGlowBuffer = nodeGlows.getVertexBuffer();
    graph.nakshatraOverviewNodeGlowColors = nodeGlowGeometry.colors;
    graph.nakshatraConstellationMap.add(nodeGlows);

    final baseMaterial = await viewer.app.createUbershaderMaterialInstance(
      doubleSided: true,
      unlit: true,
      hasVertexColors: true,
      alphaMode: AlphaMode.BLEND,
    );
    graph.materials.add(baseMaterial);
    await baseMaterial.setParameterFloat4(
      'baseColorFactor',
      1.0,
      1.0,
      1.0,
      0.62,
    );
    await baseMaterial.setParameterInt('baseColorIndex', -1);
    await baseMaterial.setDepthWriteEnabled(false);
    graph.nakshatraConstellationLineMaterial = baseMaterial;
    final allConstellations = await viewer.createGeometry(
      Astara3dNakshatraGeometry.createConstellations(
        natalIndices: graph.natalNakshatraIndices,
      ),
      materialInstances: [baseMaterial],
    );
    if (generation != _generation) return;
    await _registerAsset(
      viewer,
      graph,
      null,
      allConstellations,
      visibilityLayer: _zodiacLayer,
    );
    graph.nakshatraConstellationMap.add(allConstellations);

    final pulseHaloMaterial = await viewer.app.createUbershaderMaterialInstance(
      doubleSided: true,
      unlit: true,
      hasVertexColors: true,
      alphaMode: AlphaMode.BLEND,
    );
    graph.materials.add(pulseHaloMaterial);
    await pulseHaloMaterial.setParameterFloat4('baseColorFactor', 1, 1, 1, 1);
    await pulseHaloMaterial.setParameterInt('baseColorIndex', -1);
    await pulseHaloMaterial.setDepthWriteEnabled(false);
    final pulseHaloGeometry =
        Astara3dNakshatraGeometry.createConstellationPulseHalos(
          natalIndices: graph.natalNakshatraIndices,
        );
    final pulseHalos = await viewer.createGeometry(
      pulseHaloGeometry,
      materialInstances: [pulseHaloMaterial],
    );
    if (generation != _generation || graph.isClosing) return;
    await _registerAsset(
      viewer,
      graph,
      null,
      pulseHalos,
      visibilityLayer: _zodiacLayer,
    );
    await _setAssetLayerMask(viewer, pulseHalos, 0);
    graph.nakshatraOverviewPulseHalo = pulseHalos;
    graph.nakshatraOverviewPulseHaloBuffer = pulseHalos.getVertexBuffer();
    graph.nakshatraOverviewPulseHaloColors = pulseHaloGeometry.colors;
  }

  Future<MaterialInstance> _createInvisiblePickMaterial(
    ThermionViewer viewer,
    _SceneGraph graph,
  ) async {
    final material = await viewer.app.createUbershaderMaterialInstance(
      doubleSided: true,
      unlit: true,
      alphaMode: AlphaMode.BLEND,
    );
    graph.materials.add(material);
    await material.setParameterFloat4('baseColorFactor', 0, 0, 0, 0);
    await material.setParameterInt('baseColorIndex', -1);
    return material;
  }

  Future<void> _loadInteriorZodiacGlyphGlb(
    ThermionViewer viewer,
    _SceneGraph graph,
    int generation,
  ) async {
    Astara3dZodiacGlyphAssetSource._clearDiagnostics();
    final bytes = await rootBundle.load(
      Astara3dZodiacGlyphAssetSource.assetPath,
    );
    if (generation != _generation || graph.isClosing) return;
    final asset = await viewer.loadGltfFromBuffer(
      bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      releaseSourceData: true,
    );
    if (generation != _generation || graph.isClosing) return;
    await _registerAsset(
      viewer,
      graph,
      null,
      asset,
      visibilityLayer: _zodiacLayer,
    );

    final entities = await asset.getChildEntities();
    final childNames = await asset.getChildEntityNames();
    if (entities.length != childNames.length) {
      throw StateError(
        'Experimental zodiac glyph GLB returned ${entities.length} child '
        'entities but ${childNames.length} child names.',
      );
    }
    final childIndices = Astara3dZodiacGlyphAssetSource.childIndicesBySign(
      childNames,
    );
    final diagnosticMaterial = await _createZodiacGlyphDiagnosticMaterial(
      viewer,
      graph,
    );
    for (final entry in childIndices.entries) {
      if (generation != _generation || graph.isClosing) return;
      final entity = entities[entry.value];
      final renderableManager = viewer.app.renderableManager;
      if (!renderableManager.isRenderable(entity)) {
        throw StateError(
          'Experimental zodiac glyph node '
          '"${Astara3dZodiacGlyphAssetSource.nodeNames[entry.key]}" '
          'is not renderable.',
        );
      }

      final bounds = renderableManager.getAxisAlignedBoundingBox(entity);
      final localCenter = Vector3.zero();
      final halfExtents = Vector3.zero();
      bounds.copyCenterAndHalfExtents(localCenter, halfExtents);
      final localWidth = halfExtents.x * 2;
      final localHeight = halfExtents.y * 2;
      if (!localWidth.isFinite ||
          localWidth <= 0 ||
          !localHeight.isFinite ||
          localHeight <= 0) {
        throw StateError(
          'Experimental zodiac glyph node '
          '"${Astara3dZodiacGlyphAssetSource.nodeNames[entry.key]}" '
          'has invalid local bounds $localWidth × $localHeight.',
        );
      }

      final primitiveCount = renderableManager.getPrimitiveCount(entity);
      if (primitiveCount < 1) {
        throw StateError(
          'Experimental zodiac glyph node '
          '"${Astara3dZodiacGlyphAssetSource.nodeNames[entry.key]}" '
          'has no renderable primitives.',
        );
      }
      for (
        var primitiveIndex = 0;
        primitiveIndex < primitiveCount;
        primitiveIndex++
      ) {
        final assigned = await renderableManager.setMaterialInstanceAt(
          entity,
          primitiveIndex,
          diagnosticMaterial,
        );
        if (!assigned) {
          throw StateError(
            'Could not apply the diagnostic material to '
            '"${Astara3dZodiacGlyphAssetSource.nodeNames[entry.key]}".',
          );
        }
      }

      final angle = (entry.key * 30 + 15) * math.pi / 180;
      const radius = Astara3dZodiacGlyphGeometry.interiorLabelRadius;
      final centerX = math.sin(angle) * radius;
      final centerZ = -math.cos(angle) * radius;
      final glyphScale = Astara3dZodiacGlyphAssetSource.fitScaleForBounds(
        localWidth: localWidth,
        localHeight: localHeight,
      );
      final transform = Matrix4.identity()
        ..translateByDouble(
          centerX,
          Astara3dZodiacGlyphGeometry.interiorGlyphCenterHeight,
          centerZ,
          1,
        )
        ..rotateY(-angle)
        ..scaleByDouble(glyphScale, glyphScale, glyphScale, 1)
        ..translateByDouble(-localCenter.x, -localCenter.y, -localCenter.z, 1);
      await viewer.app.transformManager.setTransformAsync(entity, transform);
      await renderableManager.setLayerMask(
        entity,
        0xff,
        1 << _zodiacLayer.value,
      );
      graph.importedInteriorZodiacGlyphs[entry.key] = entity;
    }

    if (generation != _generation || graph.isClosing) return;
    ThermionEntity? calibrationEntity;
    if (Astara3dZodiacGlyphAssetSource.diagnosticsEnabled) {
      final signAngle = (1 * 30 + 15) * math.pi / 180;
      const tangentOffset = 0.62;
      final calibrationPosition = Vector3(
        math.sin(signAngle) * Astara3dZodiacGlyphGeometry.interiorLabelRadius +
            math.cos(signAngle) * tangentOffset,
        Astara3dZodiacGlyphGeometry.interiorGlyphCenterHeight,
        -math.cos(signAngle) * Astara3dZodiacGlyphGeometry.interiorLabelRadius +
            math.sin(signAngle) * tangentOffset,
      );
      final calibrationMaterial = await _createZodiacGlyphCalibrationMaterial(
        viewer,
        graph,
      );
      final calibration = await viewer.createGeometry(
        SphereGeometry.sphere(latitudeBands: 16, longitudeBands: 24),
        materialInstances: [calibrationMaterial],
      );
      if (generation != _generation || graph.isClosing) return;
      await calibration.setTransform(
        _planetTransform(calibrationPosition, 0.14),
      );
      await _registerAsset(
        viewer,
        graph,
        null,
        calibration,
        visibilityLayer: _zodiacLayer,
      );
      await viewer.app.renderableManager.setLightChannel(
        calibration.entity,
        0,
        false,
      );
      await viewer.app.renderableManager.setLightChannel(
        calibration.entity,
        Astara3dZodiacGlyphAssetSource.experimentFillLightChannel,
        true,
      );
      calibrationEntity = calibration.entity;
    }

    final fillLight = await viewer.addDirectLight(
      DirectLight.point(
        color: const LinearColor(1.0, 1.0, 1.0),
        intensity: 0,
        position: Vector3(0, -0.05, 0),
        falloffRadius: 5,
        castShadows: false,
      ),
    );
    viewer.app.lightManager.setLightChannel(fillLight, 0, false);
    viewer.app.lightManager.setLightChannel(
      fillLight,
      Astara3dZodiacGlyphAssetSource.experimentFillLightChannel,
      Astara3dZodiacGlyphAssetSource.fillLightChannelEnabled,
    );
    for (final entity in graph.importedInteriorZodiacGlyphs.values) {
      await viewer.app.renderableManager.setLightChannel(
        entity,
        Astara3dZodiacGlyphAssetSource.experimentFillLightChannel,
        true,
      );
    }
    viewer.app.lightManager.setIntensity(
      fillLight,
      Astara3dZodiacGlyphAssetSource.experimentFillLightIntensity,
    );

    if (Astara3dZodiacGlyphAssetSource.diagnosticsEnabled) {
      final lightManager = viewer.app.lightManager;
      final renderableManager = viewer.app.renderableManager;
      final transformManager = viewer.app.transformManager;
      List<double> rounded(Iterable<double> values) =>
          List<double>.unmodifiable(
            values.map((value) => double.parse(value.toStringAsFixed(4))),
          );

      final glyphs = <Map<String, Object?>>[];
      for (
        var signIndex = 0;
        signIndex < Astara3dZodiacGlyphAssetSource.nodeNames.length;
        signIndex++
      ) {
        final entity = graph.importedInteriorZodiacGlyphs[signIndex];
        if (entity == null) {
          throw StateError(
            'Missing imported glyph entity for '
            '"${Astara3dZodiacGlyphAssetSource.nodeNames[signIndex]}".',
          );
        }
        final transform = transformManager.getWorldTransform(entity);
        final values = transform.storage;
        glyphs.add(
          Map<String, Object?>.unmodifiable({
            'name': Astara3dZodiacGlyphAssetSource.nodeNames[signIndex],
            'renderable': renderableManager.isRenderable(entity),
            'primitiveCount': renderableManager.getPrimitiveCount(entity),
            'channel0': renderableManager.getLightChannel(entity, 0),
            'channel1': renderableManager.getLightChannel(
              entity,
              Astara3dZodiacGlyphAssetSource.experimentFillLightChannel,
            ),
            'visibilityMask': renderableManager.getLayerMask(entity),
            'position': rounded(values.skip(12).take(3)),
            'transform': rounded(values),
          }),
        );
      }

      final lightPosition = lightManager.getPosition(fillLight);
      final activeCamera = await viewer.getActiveCamera();
      final cameraPosition = await activeCamera.getPosition();
      if (generation != _generation || graph.isClosing) return;
      final calibrationReadbackEntity = calibrationEntity;
      if (calibrationReadbackEntity == null) {
        throw StateError('The opt-in GLB calibration object was not created.');
      }
      final calibrationTransform = transformManager.getWorldTransform(
        calibrationReadbackEntity,
      );
      final calibrationValues = calibrationTransform.storage;
      final calibrationReadback = Map<String, Object?>.unmodifiable({
        'renderable': renderableManager.isRenderable(calibrationReadbackEntity),
        'primitiveCount': renderableManager.getPrimitiveCount(
          calibrationReadbackEntity,
        ),
        'channel0': renderableManager.getLightChannel(
          calibrationReadbackEntity,
          0,
        ),
        'channel1': renderableManager.getLightChannel(
          calibrationReadbackEntity,
          Astara3dZodiacGlyphAssetSource.experimentFillLightChannel,
        ),
        'visibilityMask': renderableManager.getLayerMask(
          calibrationReadbackEntity,
        ),
        'position': rounded(calibrationValues.skip(12).take(3)),
        'transform': rounded(calibrationValues),
        'radius': 0.14,
        'baseColor': const [0.5, 0.5, 0.5],
        'metallic': 0.0,
        'roughness': 0.8,
      });
      Astara3dZodiacGlyphAssetSource._publishDiagnostics({
        'cameraPosition': rounded([
          cameraPosition.x,
          cameraPosition.y,
          cameraPosition.z,
        ]),
        'fillLight': Map<String, Object?>.unmodifiable({
          'position': rounded(lightPosition),
          'falloffRadius': lightManager.getFalloff(fillLight),
          'intensity': lightManager.getIntensity(fillLight),
          'channel0': lightManager.getLightChannel(fillLight, 0),
          'channel1': lightManager.getLightChannel(
            fillLight,
            Astara3dZodiacGlyphAssetSource.experimentFillLightChannel,
          ),
        }),
        'glyphs': List<Map<String, Object?>>.unmodifiable(glyphs),
        'calibration': calibrationReadback,
      });
    }
  }

  Future<ThermionAsset> _loadSun(
    ThermionViewer viewer,
    Vector3 position, {
    required double radius,
  }) async {
    final sunBytes = await rootBundle.load('assets/astara_3d/sun-hero.glb');
    final sun = await viewer.loadGltfFromBuffer(
      sunBytes.buffer.asUint8List(
        sunBytes.offsetInBytes,
        sunBytes.lengthInBytes,
      ),
      releaseSourceData: true,
    );
    await sun.setTransform(
      Astara3dAssetFit.transformForGltf(
        filename: 'sun-hero.glb',
        position: position,
        radius: radius,
      ),
    );
    await sun.playGltfAnimation(0, loop: true);
    return sun;
  }

  Future<ThermionAsset> _loadPlanetModel(
    ThermionViewer viewer,
    AstrologyPlanet planet,
    String path,
    Vector3 position, {
    double? radius,
  }) async {
    final bytes = await rootBundle.load(path);
    final asset = await viewer.loadGltfFromBuffer(
      bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      releaseSourceData: true,
    );
    await asset.setTransform(
      Astara3dAssetFit.transformForGltf(
        filename: path.split('/').last,
        position: position,
        radius: radius ?? _planetRadius(planet),
      ),
    );
    return asset;
  }

  Future<List<MaterialInstance>> _assetMaterials(ThermionAsset asset) async {
    final byEntity = await asset.getMaterialInstancesAsMap();
    return [for (final instances in byEntity.values) ...instances];
  }

  Future<MaterialInstance?> _applySaturnTextures(
    ThermionViewer viewer,
    _SceneGraph graph,
    ThermionAsset asset, {
    required String targetId,
  }) async {
    final rings = await _loadSceneTexture(
      viewer,
      graph,
      'assets/astara_3d/saturn-rings.jpg',
      width: 1024,
      height: 32,
    );
    final surface = await _loadSceneTexture(
      viewer,
      graph,
      'assets/astara_3d/saturn-surface.jpg',
      width: 1024,
      height: 512,
    );
    final ringMaterial = await _createTexturedMaterial(viewer, graph, rings);
    final surfaceMaterial = await _createTexturedMaterial(
      viewer,
      graph,
      surface,
    );
    if (graph.isClosing) return null;

    final ringEntities = <ThermionEntity>[];
    for (final name in const [
      'Object_5',
      'Object_8',
      'Object_11',
      'Object_14',
      'Object_16',
    ]) {
      final entity = await asset.getChildEntity(name);
      if (entity != null) {
        await asset.setMaterialInstanceAt(ringMaterial, entity: entity);
        ringEntities.add(entity);
      }
    }
    if (ringEntities.isNotEmpty) {
      graph.saturnRingEntitiesByTargetId[targetId] = ringEntities;
    }
    var appliedSurface = false;
    for (final name in const ['Object_20', 'Object_23', 'Object_25']) {
      final entity = await asset.getChildEntity(name);
      if (entity == null) continue;
      await asset.setMaterialInstanceAt(surfaceMaterial, entity: entity);
      appliedSurface = true;
    }
    return appliedSurface ? surfaceMaterial : null;
  }

  Future<({Texture texture, TextureSampler sampler})> _loadSceneTexture(
    ThermionViewer viewer,
    _SceneGraph graph,
    String path, {
    required int width,
    required int height,
    bool straightAlpha = false,
  }) => graph.trackResourceOperation(() async {
    final cached = graph.sceneTextures[path];
    if (cached != null) return cached;

    final source = await rootBundle.load(path);
    final buffer = await ui.ImmutableBuffer.fromUint8List(
      source.buffer.asUint8List(source.offsetInBytes, source.lengthInBytes),
    );
    ui.ImageDescriptor? descriptor;
    ui.Codec? codec;
    ui.Image? image;
    try {
      descriptor = await ui.ImageDescriptor.encoded(buffer);
      codec = await descriptor.instantiateCodec(
        targetWidth: width,
        targetHeight: height,
      );
      final frame = await codec.getNextFrame();
      image = frame.image;
      final data = await image.toByteData(
        format: straightAlpha
            ? ui.ImageByteFormat.rawStraightRgba
            : ui.ImageByteFormat.rawRgba,
      );
      if (data == null) throw StateError('Could not decode scene texture.');
      graph.ensureResourceOperationsOpen();
      final mipLevels = math.log(math.max(width, height)) ~/ math.ln2 + 1;
      final texture = await viewer.app.createTexture(
        width,
        height,
        flags: const {
          TextureUsage.TEXTURE_USAGE_SAMPLEABLE,
          TextureUsage.TEXTURE_USAGE_UPLOADABLE,
          TextureUsage.TEXTURE_USAGE_GEN_MIPMAPPABLE,
        },
        levels: mipLevels,
        textureFormat: TextureFormat.SRGB8_A8,
      );
      graph.textures.add(texture);
      graph.ensureResourceOperationsOpen();
      await texture.setImage(
        0,
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        width,
        height,
        PixelDataFormat.RGBA,
        PixelDataType.UBYTE,
      );
      await texture.generateMipmaps();
      graph.ensureResourceOperationsOpen();
      final sampler = await viewer.app.createTextureSampler(
        minFilter: TextureMinFilter.LINEAR_MIPMAP_LINEAR,
        wrapS: TextureWrapMode.REPEAT,
        anisotropy: 4,
      );
      graph.samplers.add(sampler);
      graph.ensureResourceOperationsOpen();
      final loaded = (texture: texture, sampler: sampler);
      graph.sceneTextures[path] = loaded;
      return loaded;
    } finally {
      image?.dispose();
      codec?.dispose();
      descriptor?.dispose();
      buffer.dispose();
    }
  });

  Future<MaterialInstance> _createTrackedMaterial(
    _SceneGraph graph,
    Future<MaterialInstance> Function() create, {
    required Future<void> Function(MaterialInstance) configure,
  }) => graph.trackResourceOperation(() async {
    final material = await create();
    graph.materials.add(material);
    await configure(material);
    return material;
  });

  Future<({Texture texture, TextureSampler sampler})?> _planetSurfaceTexture(
    ThermionViewer viewer,
    _SceneGraph graph,
    AstrologyPlanet planet,
  ) {
    final surface = switch (planet) {
      AstrologyPlanet.rahu || AstrologyPlanet.ketu => (
        path: Astara3dNodeGlowGeometry.surfaceTextureAsset,
        width: 512,
        height: 256,
      ),
      _ => null,
    };
    if (surface == null) return Future.value(null);
    return _loadSceneTexture(
      viewer,
      graph,
      surface.path,
      width: surface.width,
      height: surface.height,
    );
  }

  Future<MaterialInstance> _createTexturedMaterial(
    ThermionViewer viewer,
    _SceneGraph graph,
    ({Texture texture, TextureSampler sampler}) texture,
  ) async {
    return _createTrackedMaterial(
      graph,
      viewer.app.createUnlitMaterialInstance,
      configure: (material) async {
        await material.setParameterFloat4('baseColorFactor', 1, 1, 1, 1);
        await material.setParameterInt('baseColorIndex', 0);
        await material.setParameterTexture(
          'baseColorMap',
          texture.texture,
          texture.sampler,
        );
      },
    );
  }

  Future<MaterialInstance?> _createAspectLine(
    ThermionViewer viewer,
    _SceneGraph graph,
    String targetId,
    Vector3 start,
    Vector3 control,
    Vector3 end, {
    required VisibilityLayers visibilityLayer,
  }) async {
    graph.aspectLineEndpoints[targetId] = (
      start: Vector3(start.x, start.y, start.z),
      control: Vector3(control.x, control.y, control.z),
      end: Vector3(end.x, end.y, end.z),
    );
    final rainbowOffset = _aspectRainbowPhase(targetId);
    final haloColors = _aspectLineVertexColors(
      0,
      spectrumOffset: rainbowOffset,
    );
    final haloMaterial = await _createTrackedMaterial(
      graph,
      () => viewer.app.createUbershaderMaterialInstance(
        doubleSided: true,
        unlit: true,
        hasVertexColors: true,
        alphaMode: AlphaMode.BLEND,
      ),
      configure: (material) async {
        await material.setParameterFloat4('baseColorFactor', 1, 1, 1, 0.3);
        await material.setParameterInt('baseColorIndex', -1);
        await material.setDepthWriteEnabled(false);
      },
    );
    if (graph.isClosing) return null;
    graph.targetHaloMaterials[targetId] = haloMaterial;
    final halo = await viewer.createGeometry(
      _lineRibbonGeometry(
        start,
        control,
        end,
        _aspectLinkHaloWidth,
        colors: haloColors,
      ),
      materialInstances: [haloMaterial],
    );
    if (graph.isClosing) return null;
    final haloBuffer = halo.getVertexBuffer();
    if (haloBuffer != null) graph.aspectHaloBuffers[targetId] = haloBuffer;
    graph.aspectHaloColorBuffers[targetId] = haloColors;
    await _registerAsset(
      viewer,
      graph,
      targetId,
      halo,
      visibilityLayer: visibilityLayer,
    );

    if (graph.isClosing) return null;
    final coreColors = _aspectLineVertexColors(
      0,
      spectrumOffset: rainbowOffset,
    );
    final material = await _createTrackedMaterial(
      graph,
      () => viewer.app.createUbershaderMaterialInstance(
        doubleSided: true,
        unlit: true,
        hasVertexColors: true,
        alphaMode: AlphaMode.BLEND,
      ),
      configure: (material) async {
        await material.setParameterFloat4('baseColorFactor', 1, 1, 1, 0.98);
        await material.setParameterInt('baseColorIndex', -1);
        await material.setDepthWriteEnabled(false);
      },
    );
    if (graph.isClosing) return null;
    final asset = await viewer.createGeometry(
      _lineRibbonGeometry(
        start,
        control,
        end,
        _aspectLinkCoreWidth,
        colors: coreColors,
      ),
      materialInstances: [material],
    );
    if (graph.isClosing) return null;
    final coreBuffer = asset.getVertexBuffer();
    if (coreBuffer != null) graph.aspectCoreBuffers[targetId] = coreBuffer;
    graph.aspectCoreColorBuffers[targetId] = coreColors;
    graph.aspectRainbowOffsets[targetId] = rainbowOffset;
    await _registerAsset(
      viewer,
      graph,
      targetId,
      asset,
      visibilityLayer: visibilityLayer,
    );
    return material;
  }

  Future<void> _createAspectPulseBead(
    ThermionViewer viewer,
    _SceneGraph graph,
    int generation,
  ) async {
    final texture = await _loadSceneTexture(
      viewer,
      graph,
      Astara3dNakshatraGeometry.focusPointGlowTextureAsset,
      width: 64,
      height: 64,
    );
    if (generation != _generation) return;

    final material = await _createTrackedMaterial(
      graph,
      () => viewer.app.createUbershaderMaterialInstance(
        doubleSided: true,
        unlit: true,
        hasBaseColorTexture: true,
        alphaMode: AlphaMode.BLEND,
      ),
      configure: (material) async {
        await material.setParameterFloat4('baseColorFactor', 1, 1, 1, 0);
        await material.setParameterInt('baseColorIndex', 0);
        await material.setParameterTexture(
          'baseColorMap',
          texture.texture,
          texture.sampler,
        );
        await material.setDepthCullingEnabled(true);
        await material.setDepthWriteEnabled(false);
      },
    );
    if (generation != _generation || graph.isClosing) return;

    final bead = await viewer.createGeometry(
      Astara3dNodeGlowGeometry.createBillboard(radius: _aspectLinkBeadRadius),
      materialInstances: [material],
    );
    if (generation != _generation || graph.isClosing) return;
    await _registerAsset(
      viewer,
      graph,
      null,
      bead,
      visibilityLayer: _aspectFocusLayer,
    );
    graph.aspectPulseBead = bead;
    graph.aspectPulseBeadMaterial = material;
  }

  Future<(ThermionAsset, MaterialInstance)> _createMarker(
    ThermionViewer viewer, {
    required _SceneGraph graph,
    required String? targetId,
    required Vector3 position,
    required double radius,
    required Color color,
    Texture? baseColorTexture,
    TextureSampler? textureSampler,
    VisibilityLayers? visibilityLayer,
    bool lit = false,
    bool chartPoint = false,
    bool chartSpace = true,
    int latitudeBands = 12,
    int longitudeBands = 16,
  }) async {
    final material = await _createTrackedMaterial(
      graph,
      () => lit || baseColorTexture != null || chartPoint
          ? viewer.app.createUbershaderMaterialInstance(
              doubleSided: true,
              unlit: !lit,
              hasBaseColorTexture: baseColorTexture != null,
            )
          : viewer.app.createUnlitMaterialInstance(),
      configure: (material) async {
        await material.setParameterFloat4(
          'baseColorFactor',
          color.r,
          color.g,
          color.b,
          1,
        );
        if (lit) {
          await material.setParameterFloat('metallicFactor', 0);
          await material.setParameterFloat('roughnessFactor', 0.9);
        }
        if (baseColorTexture != null && textureSampler != null) {
          await material.setParameterInt('baseColorIndex', 0);
          await material.setParameterTexture(
            'baseColorMap',
            baseColorTexture,
            textureSampler,
          );
        }
      },
    );
    graph.ensureResourceOperationsOpen();
    final geometry = chartPoint
        ? _chartStarpointGeometry()
        : SphereGeometry.sphere(
            latitudeBands: latitudeBands,
            longitudeBands: longitudeBands,
          );
    // Native marker dimensions use shared Filament world units. Applying
    // ScreenUtil would distort chart spacing and camera flight distances.
    final asset = await viewer.createGeometry(
      geometry,
      materialInstances: [material],
    );
    if (graph.isClosing) return (asset, material);
    await asset.setTransform(_planetTransform(position, radius));
    if (targetId != null || visibilityLayer != null) {
      await _registerAsset(
        viewer,
        graph,
        targetId,
        asset,
        visibilityLayer: visibilityLayer ?? _planetLayer,
        chartSpace: chartSpace,
      );
    }
    return (asset, material);
  }

  Future<void> _registerAsset(
    ThermionViewer viewer,
    _SceneGraph graph,
    String? targetId,
    ThermionAsset asset, {
    required VisibilityLayers visibilityLayer,
    bool chartSpace = true,
  }) async {
    final chartRoot = graph.chartRoot;
    if (chartSpace && chartRoot != null) {
      await viewer.app.transformManager.setParent(asset.entity, chartRoot);
    }
    final entities = [asset.entity, ...await asset.getChildEntities()];
    for (final entity in entities) {
      if (targetId != null) graph.targets[entity] = targetId;
      if (viewer.app.renderableManager.isRenderable(entity)) {
        await asset.setVisibilityLayer(entity, visibilityLayer);
      }
    }
  }

  Future<Camera> _configureCamera(ThermionViewer viewer) async {
    final camera = await viewer.view.getCamera();
    final lensValues = await Future.wait<double>([
      camera.getNear(),
      camera.getCullingFar(),
      camera.getFocalLength(),
    ]);
    await camera.setLensProjection(
      near: lensValues[0],
      far: math.max(lensValues[1], Astara3dCameraFraming.minimumCullingFar),
      focalLength: lensValues[2],
    );
    final fieldOfViews = await Future.wait<double>([
      camera.getHorizontalFieldOfView(),
      camera.getVerticalFieldOfView(),
    ]);
    final fittedDistance = Astara3dCameraFraming.overviewDistance(
      sceneRadius: 7.6,
      horizontalFieldOfViewDegrees: fieldOfViews[0],
    );
    final horizontalDistance = math.max(
      Astara3dCelestialCamera.nakshatraOuterRadius + 0.5,
      fittedDistance / math.sqrt(1 + 0.86 * 0.86),
    );
    final initialPose = Astara3dCelestialCamera.overviewPose(
      horizontalDistance: horizontalDistance,
    );
    final initialPosition = Vector3(
      initialPose.position.x,
      initialPose.position.y,
      initialPose.position.z,
    );
    final initialFocus = Vector3.zero();
    await camera.lookAt(
      initialPosition,
      focus: initialFocus,
      up: Vector3(0, 0, 1),
    );
    _visibleCameraPose = Astara3dCameraPose(
      position: _cameraPoint(initialPosition),
      focus: _cameraPoint(initialFocus),
    );
    if (fieldOfViews[0] > 0 && fieldOfViews[0] < 180) {
      _cameraHorizontalFieldOfView = fieldOfViews[0];
    }
    if (fieldOfViews[1] > 0 && fieldOfViews[1] < 180) {
      _cameraVerticalFieldOfView = fieldOfViews[1];
    }
    return camera;
  }

  Future<void> _refreshCameraFieldOfView(ThermionViewer emitter) async {
    if (!mounted || !identical(emitter, _viewer)) return;
    final camera = _camera;
    if (camera == null) return;
    final generation = _generation;
    late final List<Object> viewportData;
    try {
      viewportData = await Future.wait<Object>([
        camera.getHorizontalFieldOfView(),
        camera.getVerticalFieldOfView(),
        camera.getProjectionMatrix(),
        emitter.view.getViewport(),
      ]);
    } catch (error, stackTrace) {
      if (!mounted ||
          generation != _generation ||
          !identical(emitter, _viewer) ||
          !identical(camera, _camera)) {
        return;
      }
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'astara_3d',
          context: ErrorDescription(
            'while refreshing camera framing for the viewport',
          ),
        ),
      );
      return;
    }
    if (!mounted ||
        generation != _generation ||
        !identical(emitter, _viewer) ||
        !identical(camera, _camera)) {
      return;
    }
    final horizontalFieldOfView = viewportData[0] as double;
    final verticalFieldOfView = viewportData[1] as double;
    if (horizontalFieldOfView <= 0 ||
        horizontalFieldOfView >= 180 ||
        verticalFieldOfView <= 0 ||
        verticalFieldOfView >= 180) {
      return;
    }
    _cameraHorizontalFieldOfView = horizontalFieldOfView;
    _cameraVerticalFieldOfView = verticalFieldOfView;
    final viewport = viewportData[3] as Viewport;
    if (viewport.width <= 0 || viewport.height <= 0) return;
    _cameraProjectionMatrix = viewportData[2] as Matrix4;
    _sceneViewport = viewport;
    if (!_ready || !widget.isActive) return;

    _stopCameraTimer();
    _clearCameraShot();
    _clearCameraShotSeeds();
    _lastFocusKey = null;
    _syncFocus();
    if (_hasNatalNakshatraFocus) {
      unawaited(_syncSceneVisibility(force: true));
    }
  }

  Future<void> _setRendering(bool enabled) async {
    final viewer = _viewer;
    if (viewer == null) return;
    final generation = _generation;
    try {
      await viewer.setRendering(enabled);
      if (generation == _generation && identical(viewer, _viewer) && enabled) {
        _syncFocus();
      }
    } catch (error) {
      _reportError(error);
    }
  }

  void _syncFocus() {
    final selected = widget.selectedTargetId;
    final cue = widget.isExploring ? null : _currentCue();
    if (!widget.isExploring) {
      _stopChartRotation(applySavedAngle: false);
    } else if (!widget.isActive || selected != null) {
      _stopChartRotation();
    }
    final cameraShot = selected == null ? _cameraShotForCue(cue) : null;
    final positionChanged =
        _lastFocusPositionMilliseconds != widget.positionMilliseconds;
    _lastFocusPositionMilliseconds = widget.positionMilliseconds;
    final conjunctionIds = _visibleConjunctions()
        .map((event) => event.id)
        .join(',');
    final key = selected != null
        ? 'selected:$selected:conjunctions:$conjunctionIds'
        : cameraShot != null
        ? 'shot:${cue!.id}'
        : 'cue:${cue?.id ?? 'overview'}';
    if (key == _lastFocusKey) {
      if (cameraShot != null) {
        _syncCameraShot(cue!, cameraShot);
      } else if (positionChanged && !widget.isPlaying && !widget.isExploring) {
        _syncPausedCueFocus(selected, cue);
      }
      return;
    }
    _lastFocusKey = key;
    if (cameraShot != null) {
      _syncCameraShot(cue!, cameraShot);
      return;
    }
    final targetId = selected ?? cue?.targetId;
    if (targetId == null || !_graph.positions.containsKey(targetId)) {
      unawaited(_flyToOverview());
      return;
    }
    unawaited(_flyToTarget(targetId, selected: selected != null));
  }

  Astara3dTimelineCue? _currentCue() {
    for (final cue in widget.timeline.cues) {
      final end = cue.startMilliseconds + cue.durationMilliseconds;
      if (widget.positionMilliseconds >= cue.startMilliseconds &&
          widget.positionMilliseconds < end) {
        return cue;
      }
    }
    return widget.timeline.cues.isEmpty ? null : widget.timeline.cues.last;
  }

  Astara3dCameraShot? _cameraShotForCue(Astara3dTimelineCue? cue) {
    if (cue == null) return null;
    final authoredShot = cue.cameraShot;
    if (authoredShot != null) {
      return Astara3dCameraShot(
        cameraPosition: authoredShot.cameraPosition,
        controlPoint: authoredShot.controlPoint,
        focus: authoredShot.focus,
        durationMilliseconds: _cameraDurationForCue(
          cue,
          _cameraMotionForCue(cue),
        ),
      );
    }

    final motion = _cameraMotionForCue(cue);
    final targetId = cue.targetId;
    final targetPosition = targetId == null ? null : _graph.positions[targetId];
    final hasTarget = targetPosition != null;
    final focus = targetPosition?.clone() ?? Vector3.zero();
    if (cue.kind == Astara3dCueKind.lifePeriod && hasTarget) {
      focus.scale(_lifePeriodCameraFocusBlend);
    }
    final duration = _cameraDurationForCue(cue, motion);
    if (!hasTarget ||
        cue.kind == Astara3dCueKind.overview ||
        cue.kind == Astara3dCueKind.closing) {
      final distance = Astara3dCameraFraming.overviewDistance(
        sceneRadius: Astara3dCameraFraming.chartSceneRadius,
        horizontalFieldOfViewDegrees: _cameraHorizontalFieldOfView ?? 48,
      );
      const elevation = _portraitCameraPitch;
      return Astara3dCameraShot(
        cameraPosition: Astara3dScenePoint(
          distance * math.sin(_portraitCameraYaw) * math.cos(elevation),
          distance * math.sin(elevation),
          distance * math.cos(_portraitCameraYaw) * math.cos(elevation),
        ),
        focus: const Astara3dScenePoint(0, 0, 0),
        durationMilliseconds: duration,
      );
    }

    final distance = cue.kind == Astara3dCueKind.lifePeriod
        ? _lifePeriodCameraDistance(focus)
        : _cameraShotDistance(cue, motion, targetId);
    final outward = Vector3(focus.x, 0, focus.z);
    if (outward.length2 < 0.01) outward.setValues(0, 0, 1);
    outward.normalize();
    final tangent = Vector3(outward.z, 0, -outward.x);
    final ordinal = _cameraCueOrdinal(cue);
    final side = cue.kind == Astara3dCueKind.lifePeriod
        ? motion == Astara3dCameraMotion.orbitLeft
              ? -_lifePeriodCameraSideRatio
              : _lifePeriodCameraSideRatio
        : switch (motion) {
            Astara3dCameraMotion.orbitLeft => -0.38,
            Astara3dCameraMotion.orbitRight => 0.38,
            Astara3dCameraMotion.slide => ordinal.isEven ? -0.55 : 0.55,
            Astara3dCameraMotion.crane => 0.18,
            Astara3dCameraMotion.rise => -0.2,
            Astara3dCameraMotion.push => 0.08,
            Astara3dCameraMotion.arc => 0.28,
            Astara3dCameraMotion.quadratic => 0.15,
          };
    final elevationRatio = cue.kind == Astara3dCueKind.house
        ? 1.15
        : cue.kind == Astara3dCueKind.lifePeriod
        ? _lifePeriodCameraElevationRatio
        : switch (motion) {
            Astara3dCameraMotion.orbitLeft ||
            Astara3dCameraMotion.orbitRight => 0.3,
            Astara3dCameraMotion.push => 0.24,
            Astara3dCameraMotion.crane => 0.76,
            Astara3dCameraMotion.rise => 0.52,
            Astara3dCameraMotion.slide => 0.2,
            Astara3dCameraMotion.arc => 0.44,
            Astara3dCameraMotion.quadratic => 0.3,
          };

    // Camera offsets are Filament scene-world units, not Flutter layout pixels.
    final cameraDirection =
        outward + tangent * side + Vector3(0, elevationRatio, 0);
    cameraDirection.normalize();
    final cameraPosition = cue.kind == Astara3dCueKind.lifePeriod
        ? focus + cameraDirection * distance
        : focus +
              outward * distance +
              tangent * (distance * side) +
              Vector3(0, distance * elevationRatio, 0);
    return Astara3dCameraShot(
      cameraPosition: _cameraPoint(cameraPosition),
      focus: _cameraPoint(focus),
      durationMilliseconds: duration,
    );
  }

  Astara3dCameraMotion _cameraMotionForCue(Astara3dTimelineCue cue) {
    final ordinal = _cameraCueOrdinal(cue);
    return switch (cue.kind) {
      Astara3dCueKind.opening => Astara3dCameraMotion.quadratic,
      Astara3dCueKind.overview ||
      Astara3dCueKind.closing => Astara3dCameraMotion.arc,
      Astara3dCueKind.body => switch (ordinal % 4) {
        0 => Astara3dCameraMotion.push,
        1 => Astara3dCameraMotion.orbitLeft,
        2 => Astara3dCameraMotion.orbitRight,
        _ => Astara3dCameraMotion.slide,
      },
      Astara3dCueKind.ascendant => Astara3dCameraMotion.rise,
      Astara3dCueKind.house =>
        ordinal.isEven
            ? Astara3dCameraMotion.crane
            : Astara3dCameraMotion.slide,
      Astara3dCueKind.aspect => Astara3dCameraMotion.arc,
      Astara3dCueKind.lifePeriod =>
        ordinal.isEven
            ? Astara3dCameraMotion.orbitLeft
            : Astara3dCameraMotion.orbitRight,
    };
  }

  int _cameraCueOrdinal(Astara3dTimelineCue cue) {
    var ordinal = 0;
    for (final candidate in widget.timeline.cues) {
      if (candidate.id == cue.id) return ordinal;
      if (candidate.kind == cue.kind) ordinal++;
    }
    return ordinal;
  }

  int _cameraDurationForCue(
    Astara3dTimelineCue cue,
    Astara3dCameraMotion motion,
  ) {
    final preferred = switch (cue.kind) {
      Astara3dCueKind.opening => math.min(
        1800,
        (cue.durationMilliseconds * 0.56).round(),
      ),
      Astara3dCueKind.overview => 1050,
      Astara3dCueKind.body => motion == Astara3dCameraMotion.push ? 700 : 750,
      Astara3dCueKind.ascendant => 750,
      Astara3dCueKind.house => motion == Astara3dCameraMotion.crane ? 800 : 700,
      Astara3dCueKind.aspect => math.max(
        1,
        (cue.durationMilliseconds * 0.9).round(),
      ),
      Astara3dCueKind.lifePeriod => 800,
      Astara3dCueKind.closing => 1050,
    };
    final available = math.max(1, cue.durationMilliseconds - 80);
    return math.min(preferred, available);
  }

  double _cameraShotDistance(
    Astara3dTimelineCue cue,
    Astara3dCameraMotion motion,
    String? targetId,
  ) {
    if (targetId != null) {
      final fitRadius = _focusRadiusForTarget(targetId);
      if (fitRadius != null) {
        final fitDistance = Astara3dCameraFraming.fitSphereDistance(
          radius: fitRadius,
          horizontalFieldOfViewDegrees: _cameraHorizontalFieldOfView ?? 48,
          verticalFieldOfViewDegrees: _cameraVerticalFieldOfView ?? 48,
        );
        return cue.kind == Astara3dCueKind.aspect
            ? math.max(fitDistance, _aspectMinimumShotDistance)
            : fitDistance;
      }
    }
    if (cue.kind == Astara3dCueKind.body) {
      final planet = _planetForTarget(targetId);
      if (planet != null) {
        final framingRadii = switch (planet) {
          AstrologyPlanet.sun => 8.5,
          AstrologyPlanet.jupiter || AstrologyPlanet.saturn => 9.0,
          _ => 10.0,
        };
        final pushScale = motion == Astara3dCameraMotion.push ? 0.9 : 1.0;
        return _planetRadius(planet) * framingRadii * pushScale;
      }
    }
    return switch (cue.kind) {
      Astara3dCueKind.body => motion == Astara3dCameraMotion.push ? 2.8 : 5.2,
      Astara3dCueKind.ascendant => 5.0,
      Astara3dCueKind.house => 9.2,
      Astara3dCueKind.aspect => 6.2,
      Astara3dCueKind.lifePeriod => 3.8,
      Astara3dCueKind.opening ||
      Astara3dCueKind.overview ||
      Astara3dCueKind.closing => 6.0,
    };
  }

  double _lifePeriodCameraDistance(Vector3 focus) {
    final horizontalFieldOfView = _cameraHorizontalFieldOfView ?? 48;
    final radius =
        _filmZodiacGlyphRadius +
        _filmZodiacGlyphBoundsRadius +
        focus.length +
        _lifePeriodShotDecorationMargin;
    return radius /
        (math.tan(horizontalFieldOfView * math.pi / 360) *
            _lifePeriodShotWidthFill);
  }

  void _syncPausedCueFocus(String? selected, Astara3dTimelineCue? cue) {
    final targetId = selected ?? cue?.targetId;
    if (targetId == null || !_graph.positions.containsKey(targetId)) {
      unawaited(_flyToOverview());
      return;
    }
    unawaited(_flyToTarget(targetId, selected: selected != null));
  }

  Future<void> _flyToTarget(String targetId, {required bool selected}) async {
    if (selected && widget.isExploring) {
      final subjects = _mapFrameSubjects(targetId);
      if (subjects.isNotEmpty) {
        final requestedSafeRect = widget.focusSafeRectNormalized;
        final safeRect =
            requestedSafeRect != null &&
                requestedSafeRect.left >= 0 &&
                requestedSafeRect.top >= 0 &&
                requestedSafeRect.right <= 1 &&
                requestedSafeRect.bottom <= 1 &&
                !requestedSafeRect.isEmpty
            ? requestedSafeRect
            : const Rect.fromLTRB(0.08, 0.215, 0.92, 0.74);
        final selectedPosition = _graph.positions[targetId];
        final nakshatraIndex =
            _nakshatraIndexForTarget(targetId) ??
            _planetNakshatraIndexForTarget(targetId);
        final signIndex =
            _signIndexForTarget(targetId) ??
            (nakshatraIndex == null && selectedPosition != null
                ? (((math.atan2(selectedPosition.x, -selectedPosition.z) *
                                      180 /
                                      math.pi +
                                  360) %
                              360) /
                          30)
                      .floor()
                : null);
        var viewDirection = signIndex != null
            ? Astara3dDemoCamera.signViewDirection(signIndex)
            : nakshatraIndex != null
            ? Astara3dDemoCamera.nakshatraViewDirection(nakshatraIndex)
            : Vector3(0, 1, -0.00873);
        var cameraUp = Vector3(0, 0, 1);
        final camera = _camera;
        if (_userOrientedCamera && camera != null && _cameraFocus != null) {
          final currentPosition = await camera.getPosition();
          if (!mounted || !identical(camera, _camera)) return;
          viewDirection = _chartDirectionToLocal(
            currentPosition - _cameraFocus!,
          );
          cameraUp = _chartDirectionToLocal(_cameraPreferredUp);
        }
        final pose = Astara3dDemoCamera.frame(
          subjects: subjects,
          horizontalFovDegrees: _cameraHorizontalFieldOfView ?? 48,
          verticalFovDegrees: _cameraVerticalFieldOfView ?? 48,
          safeRect: safeRect,
          viewDirection: viewDirection,
          cameraUp: cameraUp,
          focusPoint: _planetForTarget(targetId) == null
              ? null
              : _graph.positions[targetId],
        );
        final direction = pose.position - pose.focus;
        await _flyTo(
          pose.focus,
          distance: direction.length,
          viewDirection: direction,
          up: pose.up,
        );
        return;
      }
    }
    final celestialPose = _celestialPoseForTarget(targetId);
    if (celestialPose != null) {
      final focus = Vector3(
        celestialPose.focus.x,
        celestialPose.focus.y,
        celestialPose.focus.z,
      );
      final cameraPosition = Vector3(
        celestialPose.position.x,
        celestialPose.position.y,
        celestialPose.position.z,
      );
      final direction = cameraPosition - focus;
      await _flyTo(focus, distance: direction.length, viewDirection: direction);
      return;
    }
    final position = _focusPositionForTarget(targetId);
    final distance = _cameraDistanceForTarget(targetId, selected: selected);
    await _flyTo(
      position,
      distance: distance,
      viewDirection: _focusViewDirectionForTarget(targetId, position),
      fitRadius: _nakshatraIndexForTarget(targetId) == null
          ? _focusRadiusForTarget(targetId)
          : null,
    );
  }

  List<({Vector3 position, double radius})> _mapFrameSubjects(String targetId) {
    final signIndex = _signIndexForTarget(targetId);
    final planet = _planetForTarget(targetId);
    final selectedPosition = planet == null ? null : _graph.positions[targetId];
    final nakshatraIndex =
        _nakshatraIndexForTarget(targetId) ??
        (planet == null ? null : _planetNakshatraIndexForTarget(targetId));
    if (signIndex == null &&
        nakshatraIndex == null &&
        selectedPosition == null) {
      return const [];
    }
    final fallbackSign = selectedPosition == null
        ? null
        : ((math.atan2(selectedPosition.x, -selectedPosition.z) *
                          180 /
                          math.pi +
                      360) %
                  360 /
                  30)
              .floor();
    final isSign = signIndex != null || nakshatraIndex == null;
    final index = isSign ? signIndex ?? fallbackSign! : nakshatraIndex;
    final span = isSign ? 30.0 : 360 / _nakshatraCount;
    final start = index * span;
    final radii = isSign
        ? [
            Astara3dDemoLayout.zodiacInnerRadius,
            Astara3dDemoLayout.zodiacOuterRadius,
            Astara3dDemoLayout.nakshatraOuterRadius,
          ]
        : [
            Astara3dDemoLayout.nakshatraInnerRadius,
            Astara3dDemoLayout.nakshatraOuterRadius,
          ];
    final subjects = <({Vector3 position, double radius})>[];
    for (var step = 0; step <= 12; step++) {
      final longitude = start + span * step / 12;
      for (final radius in radii) {
        final angle = longitude * math.pi / 180;
        subjects.add((
          position: Vector3(
            math.sin(angle) * radius,
            Astara3dDemoLayout.nakshatraHeight,
            -math.cos(angle) * radius,
          ),
          radius: 0.06,
        ));
      }
    }
    final constellationIndices = isSign
        ? Astara3dNakshatraGeometry.nakshatraIndicesForSign(index)
        : <int>[index];
    for (final constellationIndex in constellationIndices) {
      final pattern = Astara3dNakshatraGeometry.patternForIndex(
        constellationIndex,
      );
      for (
        var pointIndex = 0;
        pointIndex < pattern.points.length;
        pointIndex++
      ) {
        final star = Astara3dNakshatraGeometry.overviewStarPosition(
          constellationIndex,
          pointIndex,
        );
        subjects.add((
          position: Vector3(star.$1, star.$2, star.$3),
          radius: 0.04,
        ));
      }
    }
    for (final entry in _graph.positions.entries) {
      final body = _planetForTarget(entry.key);
      if (body == null ||
          (entry.key.startsWith('transit-') && !widget.showTransits)) {
        continue;
      }
      final point = entry.value;
      final longitude =
          (math.atan2(point.x, -point.z) * 180 / math.pi + 360) % 360;
      if (entry.key != targetId &&
          (longitude < start || longitude >= start + span)) {
        continue;
      }
      subjects.add((
        position: point,
        radius:
            _planetRadius(body, transit: entry.key.startsWith('transit-')) *
            (entry.key == targetId
                ? Astara3dDemoLayout.selectedPlanetScale
                : 1.4),
      ));
    }
    return subjects;
  }

  double _cameraDistanceForTarget(String targetId, {required bool selected}) {
    if (!selected) return 6.0;
    final planet = _planetForTarget(targetId);
    if (planet != null) {
      return Astara3dCameraFraming.fitSphereDistance(
            radius: _planetRadius(planet),
            horizontalFieldOfViewDegrees: _cameraHorizontalFieldOfView ?? 48,
            verticalFieldOfViewDegrees: _cameraVerticalFieldOfView ?? 48,
          ) *
          1.35;
    }
    if (targetId.startsWith('nakshatra-')) {
      return 7.0;
    }
    return targetId.startsWith('sign-') ? 4.0 : 2.4;
  }

  double? _focusRadiusForTarget(String targetId) {
    final nakshatraIndex = _nakshatraIndexForTarget(targetId);
    if (nakshatraIndex != null) {
      return Astara3dNakshatraGeometry.constellationHighlightRadiusForIndex(
        nakshatraIndex,
      );
    }
    if (_signIndexForTarget(targetId) != null) {
      return _signSectorFocusFitRadius;
    }
    return _aspectFocusRadiusForTarget(targetId);
  }

  Vector3 _focusPositionForTarget(String targetId) {
    final signIndex = _signIndexForTarget(targetId);
    if (signIndex == null) {
      return Astara3dSceneFocus.positionForTarget(targetId, _graph.positions);
    }
    final angle = (signIndex * 30 + 15) * math.pi / 180;
    return Vector3(
      math.sin(angle) * _signSectorFocusRadius,
      0.06,
      -math.cos(angle) * _signSectorFocusRadius,
    );
  }

  Astara3dCameraPose? _celestialPoseForTarget(String targetId) {
    final signIndex = _signIndexForTarget(targetId);
    if (signIndex != null) {
      return Astara3dCelestialCamera.zodiacSignFocusPose(signIndex);
    }
    final nakshatraIndex = _nakshatraIndexForTarget(targetId);
    if (nakshatraIndex != null) {
      return Astara3dCelestialCamera.nakshatraFocusPose(nakshatraIndex);
    }
    if (_planetForTarget(targetId) == null) return null;
    final position = _graph.positions[targetId];
    if (position == null) return null;
    final longitude = math.atan2(position.x, -position.z) * 180 / math.pi;
    final radius = math.sqrt(position.x * position.x + position.z * position.z);
    if (targetId.startsWith('planet-') &&
        Astara3dNatalOrbitGeometry.orbitFor(_planetForTarget(targetId)!) !=
            null) {
      return Astara3dCelestialCamera.planetForegroundPose(
        longitudeDegrees: longitude,
        planetRadius: radius,
        planetHeight: position.y,
        lookLongitudeDegrees:
            _natalNakshatraFramingForTarget(targetId)?.lookLongitudeDegrees ??
            Astara3dSceneFocus.planetSignLookLongitude(longitude),
      );
    }
    return Astara3dSceneFocus.planetForegroundCameraPose(
      longitudeDegrees: longitude,
      planetRadius: radius,
      planetHeight: position.y,
    );
  }

  bool get _hasNatalNakshatraFocus =>
      widget.isExploring &&
      widget.selectedTargetId?.startsWith('planet-') == true &&
      _planetNakshatraIndexForTarget(widget.selectedTargetId) != null;

  Astara3dNatalNakshatraFramingResult? _natalNakshatraFramingForTarget(
    String? targetId,
  ) {
    if (!widget.isExploring ||
        targetId == null ||
        !targetId.startsWith('planet-')) {
      return null;
    }
    final index = _planetNakshatraIndexForTarget(targetId);
    final planet = _planetForTarget(targetId);
    final position = _graph.positions[targetId];
    if (index == null || planet == null || position == null) return null;
    final radius = math.sqrt(position.x * position.x + position.z * position.z);
    final longitude = math.atan2(position.x, -position.z) * 180 / math.pi;
    final visualRadius = _planetRadius(planet);
    final horizontalFov = _cameraHorizontalFieldOfView ?? 48;
    final verticalFov = _cameraVerticalFieldOfView ?? 48;
    final proposedRect = widget.focusSafeRectNormalized;
    final safeRect =
        proposedRect != null &&
            proposedRect.left >= 0 &&
            proposedRect.top >= 0 &&
            proposedRect.right <= 1 &&
            proposedRect.bottom <= 1 &&
            !proposedRect.isEmpty
        ? proposedRect
        : const Rect.fromLTRB(0, 0, 1, 1);
    final key = (
      longitude,
      radius,
      position.y,
      visualRadius,
      index,
      horizontalFov,
      verticalFov,
      safeRect,
    );
    if (key == _natalFramingKey) return _natalFramingResult;
    final result = Astara3dNatalNakshatraFraming.frame(
      planetLongitudeDegrees: longitude,
      planetOrbitRadius: radius,
      planetHeight: position.y,
      planetVisualRadius: visualRadius,
      nakshatraIndex: index,
      horizontalFieldOfViewDegrees: horizontalFov,
      verticalFieldOfViewDegrees: verticalFov,
      safeRectNormalized: safeRect,
    );
    _natalFramingKey = key;
    _natalFramingResult = result;
    return result;
  }

  static int? _signIndexForTarget(String targetId) {
    return Astara3dSceneFocus.signIndexForTarget(targetId);
  }

  Vector3? _focusViewDirectionForTarget(String targetId, Vector3 focus) {
    if (_nakshatraIndexForTarget(targetId) == null &&
        _signIndexForTarget(targetId) == null) {
      return null;
    }
    // Follow the zodiac ring's local normal so adjacent sign Nakshatras retain
    // their screen-space arc spacing on portrait views.
    final outward = Vector3(focus.x, 0, focus.z);
    if (outward.length2 < 0.01) outward.setValues(0, 0, 1);
    outward.normalize();
    final horizontalScale = math.cos(_nakshatraFocusElevation);
    return Vector3(
      outward.x * horizontalScale,
      math.sin(_nakshatraFocusElevation),
      outward.z * horizontalScale,
    );
  }

  double? _aspectFocusRadiusForTarget(String targetId) {
    for (final aspect in widget.chart.aspects) {
      if (aspect.id != targetId) continue;
      final focus = _graph.positions[targetId];
      final endpoints = _graph.aspectLineEndpoints[targetId];
      if (focus == null || endpoints == null) return null;
      final sourceRadius = _planetRadius(aspect.sourcePlanet);
      final endpointRadius = math.max(sourceRadius, 0.11);
      final extent = math.max(
        math.max(
              (endpoints.start - focus).length,
              (endpoints.end - focus).length,
            ) +
            endpointRadius,
        (endpoints.control - focus).length,
      );
      return extent + _aspectLinkHaloWidth / 2;
    }
    return null;
  }

  Astara3dCameraFlight _cameraFlightForCue(
    Astara3dTimelineCue cue,
    Astara3dCameraShot shot,
    Astara3dCameraPose startPose,
  ) {
    return Astara3dCameraFlight(
      from: startPose.position,
      controlPoint: shot.controlPoint,
      to: shot.cameraPosition,
      focusFrom: startPose.focus,
      focusTo: shot.focus,
      durationMilliseconds: shot.durationMilliseconds,
      motion: _cameraMotionForCue(cue),
      easing: Astara3dCameraEasing.cinematic,
      preserveFraming: cue.kind == Astara3dCueKind.aspect,
    );
  }

  void _onCameraOrbit() {
    _userOrientedCamera = true;
    _stopChartRotation();
    _stopCameraTimer();
    _clearCameraShot();
    _clearCameraShotSeeds();
    _cameraStopwatch = null;
    _cameraFlightDuration = null;
    _scheduleChartRotationResume();
  }

  Future<void> _onChartInteraction() async {
    if (!widget.isExploring) return;
    _stopChartRotation();
    _scheduleChartRotationResume();
    await _chartRootTransformQueue;
  }

  void _syncChartRotationMode(Astara3dScene oldWidget) {
    if (!widget.isExploring) {
      _stopChartRotation(applySavedAngle: false);
      unawaited(_setChartRootRotation(0));
      return;
    }
    if (!oldWidget.isExploring) {
      unawaited(_setChartRootRotation(_chartRotationRadians));
    }
    if (!widget.isActive || widget.selectedTargetId != null) {
      _stopChartRotation();
      return;
    }
    _scheduleChartRotationResume();
  }

  bool _canResumeChartRotation() =>
      mounted &&
      !_reduceMotion &&
      _ready &&
      widget.isActive &&
      widget.isExploring &&
      widget.selectedTargetId == null &&
      _lastFocusKey == 'cue:overview' &&
      _graph.chartRoot != null &&
      _camera != null &&
      _cameraTimer == null &&
      _activeCameraShotCue == null &&
      (_cameraFocus?.length2 ?? 0) < 0.0001;

  void _scheduleChartRotationResume() {
    _chartRotationResumeTimer?.cancel();
    _chartRotationResumeTimer = null;
    if (!_canResumeChartRotation()) return;
    final generation = _generation;
    _chartRotationResumeTimer = Timer(_chartRotationResumeDelay, () {
      _chartRotationResumeTimer = null;
      if (generation == _generation && _canResumeChartRotation()) {
        unawaited(_startChartRotation());
      }
    });
  }

  Future<void> _startChartRotation() async {
    if (!_canResumeChartRotation() || _chartRotationTimer != null) return;
    final viewer = _viewer;
    final graph = _graph;
    if (viewer == null || graph.chartRoot == null) return;
    _chartRotationResumeTimer?.cancel();
    _chartRotationResumeTimer = null;
    final generation = _generation;
    final rotationGeneration = ++_chartRotationGeneration;
    _chartRotationStartRadians = _chartRotationRadians;
    final stopwatch = Stopwatch()..start();
    _chartRotationStopwatch = stopwatch;
    await _setChartRootRotation(_chartRotationRadians);
    if (rotationGeneration != _chartRotationGeneration ||
        generation != _generation ||
        !_canResumeChartRotation() ||
        !identical(graph, _graph)) {
      stopwatch.stop();
      if (identical(stopwatch, _chartRotationStopwatch)) {
        _chartRotationStopwatch = null;
      }
      return;
    }
    _chartRotationTimer = Timer.periodic(_chartRotationInterval, (timer) {
      if (rotationGeneration != _chartRotationGeneration ||
          generation != _generation ||
          !_canResumeChartRotation() ||
          !identical(viewer, _viewer) ||
          !identical(graph, _graph)) {
        if (identical(_chartRotationTimer, timer)) _stopChartRotation();
        timer.cancel();
        return;
      }
      final elapsedSeconds =
          stopwatch.elapsedMicroseconds / Duration.microsecondsPerSecond;
      final angle =
          _chartRotationStartRadians +
          elapsedSeconds * _chartRotationAngularVelocity;
      _chartRotationRadians = angle;
      unawaited(_setChartRootRotation(angle));
    });
  }

  void _stopChartRotation({bool applySavedAngle = true}) {
    _chartRotationGeneration++;
    _chartRotationResumeTimer?.cancel();
    _chartRotationResumeTimer = null;
    _chartRotationTimer?.cancel();
    _chartRotationTimer = null;
    final stopwatch = _chartRotationStopwatch;
    if (stopwatch != null) {
      _chartRotationRadians =
          _chartRotationStartRadians +
          stopwatch.elapsedMicroseconds /
              Duration.microsecondsPerSecond *
              _chartRotationAngularVelocity;
      stopwatch.stop();
      _chartRotationStopwatch = null;
    }
    if (applySavedAngle) {
      unawaited(_setChartRootRotation(_chartRotationRadians));
    }
  }

  Future<void> _setChartRootRotation(double radians) {
    _chartRootRotationRadians = radians;
    final viewer = _viewer;
    final chartRoot = _graph.chartRoot;
    if (viewer == null || chartRoot == null) return Future<void>.value();
    final generation = _generation;
    final revision = ++_chartRootTransformRevision;
    return _chartRootTransformQueue = _chartRootTransformQueue
        .then((_) async {
          if (!mounted ||
              generation != _generation ||
              revision != _chartRootTransformRevision ||
              !identical(chartRoot, _graph.chartRoot) ||
              !identical(viewer, _viewer)) {
            return;
          }
          final transform = Matrix4.identity()..rotateY(radians);
          await viewer.app.transformManager.setTransformAsync(
            chartRoot,
            transform,
          );
        })
        .catchError((Object error) {
          if (mounted && generation == _generation) _reportError(error);
        });
  }

  Vector3 _chartPointToWorld(Vector3 point) {
    final cosine = math.cos(_chartRootRotationRadians);
    final sine = math.sin(_chartRootRotationRadians);
    return Vector3(
      point.x * cosine + point.z * sine,
      point.y,
      -point.x * sine + point.z * cosine,
    );
  }

  Vector3 _chartPointToLocal(Vector3 point) {
    final cosine = math.cos(_chartRootRotationRadians);
    final sine = math.sin(_chartRootRotationRadians);
    return Vector3(
      point.x * cosine - point.z * sine,
      point.y,
      point.x * sine + point.z * cosine,
    );
  }

  Vector3 _chartDirectionToWorld(Vector3 direction) {
    final cosine = math.cos(_chartRootRotationRadians);
    final sine = math.sin(_chartRootRotationRadians);
    return Vector3(
      direction.x * cosine + direction.z * sine,
      direction.y,
      -direction.x * sine + direction.z * cosine,
    );
  }

  Vector3 _chartDirectionToLocal(Vector3 direction) {
    final cosine = math.cos(_chartRootRotationRadians);
    final sine = math.sin(_chartRootRotationRadians);
    return Vector3(
      direction.x * cosine - direction.z * sine,
      direction.y,
      direction.x * sine + direction.z * cosine,
    );
  }

  Matrix4 _chartLocalCameraModel(Matrix4 worldCameraModel) {
    final inverseRootRotation = Matrix4.identity()
      ..rotateY(-_chartRootRotationRadians);
    return inverseRootRotation * worldCameraModel;
  }

  Future<String?> _resolveTapTarget(
    ThermionViewer viewer,
    Vector2 screenPosition,
  ) async {
    final camera = _camera;
    final generation = _generation;
    if (!mounted || !identical(viewer, _viewer) || camera == null) return null;

    final viewport = viewer.view.getViewport();
    final cameraData = await Future.wait<Object>([
      viewport,
      camera.getModelMatrix(),
      camera.getProjectionMatrix(),
      camera.getHorizontalFieldOfView(),
      camera.getVerticalFieldOfView(),
    ]);
    if (!mounted ||
        generation != _generation ||
        !identical(viewer, _viewer) ||
        !identical(camera, _camera)) {
      return null;
    }

    final viewportSize = cameraData[0] as Viewport;
    if (viewportSize.width <= 0 ||
        viewportSize.height <= 0 ||
        screenPosition.x < 0 ||
        screenPosition.x >= viewportSize.width ||
        screenPosition.y < 0 ||
        screenPosition.y >= viewportSize.height) {
      return null;
    }

    final cameraModel = cameraData[1] as Matrix4;
    final projectionMatrix = cameraData[2] as Matrix4;
    final horizontalFov = (cameraData[3] as double) * math.pi / 360;
    final verticalFov = (cameraData[4] as double) * math.pi / 360;
    if (!horizontalFov.isFinite ||
        !verticalFov.isFinite ||
        horizontalFov <= 0 ||
        verticalFov <= 0) {
      return null;
    }

    final ndcX = screenPosition.x * 2 / viewportSize.width - 1;
    final ndcY = 1 - screenPosition.y * 2 / viewportSize.height;
    final localRay = Vector3(
      ndcX * math.tan(horizontalFov),
      ndcY * math.tan(verticalFov),
      -1,
    )..normalize();
    final matrix = cameraModel.storage;
    final worldRayDirection = Vector3(
      matrix[0] * localRay.x + matrix[4] * localRay.y + matrix[8] * localRay.z,
      matrix[1] * localRay.x + matrix[5] * localRay.y + matrix[9] * localRay.z,
      matrix[2] * localRay.x + matrix[6] * localRay.y + matrix[10] * localRay.z,
    )..normalize();
    final worldRayOrigin = cameraModel.getTranslation();
    final rayDirection = _chartDirectionToLocal(worldRayDirection);
    final rayOrigin = _chartPointToLocal(worldRayOrigin);
    final planetTouchCandidates = <({String targetId, Vector2 screenCenter})>[];

    Vector2? projectPlanetCenter(Vector3 chartLocalCenter) {
      final worldCenter = _chartPointToWorld(chartLocalCenter);
      final cameraOffset = worldCenter - worldRayOrigin;
      final cameraRight = Vector3(matrix[0], matrix[1], matrix[2]);
      final cameraUp = Vector3(matrix[4], matrix[5], matrix[6]);
      final cameraBack = Vector3(matrix[8], matrix[9], matrix[10]);
      final cameraX = cameraOffset.dot(cameraRight);
      final cameraY = cameraOffset.dot(cameraUp);
      final cameraDepth = -cameraOffset.dot(cameraBack);
      if (!cameraDepth.isFinite || cameraDepth <= 0) return null;

      final ndcX = cameraX / (cameraDepth * math.tan(horizontalFov));
      final ndcY = cameraY / (cameraDepth * math.tan(verticalFov));
      final x = (ndcX + 1) * viewportSize.width / 2;
      final y = (1 - ndcY) * viewportSize.height / 2;
      if (!x.isFinite ||
          !y.isFinite ||
          x < 0 ||
          x >= viewportSize.width ||
          y < 0 ||
          y >= viewportSize.height) {
        return null;
      }
      return Vector2(x, y);
    }

    final cue = widget.isExploring ? null : _currentCue();
    final aspectFocusTargets = _aspectFocusTargetsForCue(cue);
    final transitPositions = _validTransitPositions(widget.transitResult);
    final transitsVisible =
        widget.isExploring &&
        widget.showTransits &&
        transitPositions.isNotEmpty;
    final selectedTransitPlanet = widget.isExploring
        ? _transitPlanetForTarget(widget.selectedTargetId)
        : null;
    final selectedTargetId = widget.selectedTargetId;
    final signFocusIndex = widget.isExploring && selectedTargetId != null
        ? _signIndexForTarget(selectedTargetId)
        : null;
    final selectedSignIndex = widget.chart.mode == AstrologyMode.vedic
        ? signFocusIndex
        : null;
    final selectedNatalPlanet =
        widget.isExploring &&
            selectedTargetId != null &&
            _graph.positions.containsKey(selectedTargetId) &&
            widget.chart.bodies.any((body) => body.id == selectedTargetId)
        ? selectedTargetId
        : null;
    final isTransitFocus =
        selectedTransitPlanet != null &&
        transitsVisible &&
        transitPositions.containsKey(selectedTransitPlanet);
    final isNatalFocus = selectedNatalPlanet != null;
    final isPlanetFocus = isTransitFocus || isNatalFocus;
    final linkedConjunctions = _visibleConjunctions();
    final linkedNatalTargets = {
      for (final event in linkedConjunctions)
        'planet-${event.natalPlanet.wireValue.toLowerCase()}',
    };
    final linkedTransitPlanets = {
      for (final event in linkedConjunctions) event.transitPlanet,
    };
    final hasInteriorFocus =
        widget.isExploring &&
        (isPlanetFocus ||
            (selectedTargetId != null &&
                (signFocusIndex != null ||
                    _nakshatraIndexForTarget(selectedTargetId) != null)));
    final visibility = Astara3dSceneVisibility.forCue(
      cue,
      hasAspectFocusTargets: aspectFocusTargets != null,
      isSelectedExploreAspect: widget.isExploring && aspectFocusTargets != null,
      hasInteriorFocus: hasInteriorFocus,
      signFocusIndex: signFocusIndex,
    );

    bool targetIsVisible(String targetId) {
      if (aspectFocusTargets?.contains(targetId) == true) {
        return visibility.aspectFocus;
      }
      if (targetId.startsWith('planet-')) {
        return visibility.planets &&
            (!isTransitFocus || linkedNatalTargets.contains(targetId)) &&
            (!isNatalFocus || targetId == selectedNatalPlanet);
      }
      if (targetId.startsWith('transit-')) {
        final planet = _transitPlanetForTarget(targetId);
        return transitsVisible &&
            (!isNatalFocus || linkedTransitPlanets.contains(planet)) &&
            planet != null &&
            transitPositions.containsKey(planet) &&
            _graph.transitAssets.containsKey(planet) &&
            _graph.transitIndicators.containsKey(planet) &&
            (!isTransitFocus || planet == selectedTransitPlanet);
      }
      if (targetId.startsWith('sign-') || targetId.startsWith('nakshatra-')) {
        return visibility.zodiac;
      }
      if (targetId.startsWith('aspect-')) {
        return visibility.aspectFocus &&
            aspectFocusTargets?.contains(targetId) == true;
      }
      return visibility.chartDetails && !isNatalFocus && !hasInteriorFocus;
    }

    void addPlanetTouchCandidate(String targetId, Vector3 center) {
      if (!targetIsVisible(targetId)) return;
      final screenCenter = projectPlanetCenter(center);
      if (screenCenter != null) {
        planetTouchCandidates.add((
          targetId: targetId,
          screenCenter: screenCenter,
        ));
      }
    }

    var nearestDistance = double.infinity;
    String? nearestTarget;
    var nearestPlanetDistance = double.infinity;
    String? nearestPlanetTarget;
    void addHit(String targetId, double? distance) {
      if (distance == null ||
          !distance.isFinite ||
          distance <= 0 ||
          distance >= nearestDistance ||
          !targetIsVisible(targetId)) {
        return;
      }
      nearestDistance = distance;
      nearestTarget = targetId;
    }

    void addPlanetHit(String targetId, double? distance) {
      addHit(targetId, distance);
      if (distance == null ||
          !distance.isFinite ||
          distance <= 0 ||
          distance >= nearestPlanetDistance ||
          !targetIsVisible(targetId)) {
        return;
      }
      nearestPlanetDistance = distance;
      nearestPlanetTarget = targetId;
    }

    for (final body in widget.chart.bodies) {
      final position = _graph.positions[body.id];
      if (position == null || !targetIsVisible(body.id)) continue;
      addPlanetTouchCandidate(body.id, position);
      addPlanetHit(
        body.id,
        Astara3dSceneFocus._raySphereDistance(
          rayOrigin,
          rayDirection,
          position,
          _planetRadius(body.planet) * _planetFocusScale(body.id),
        ),
      );
    }

    for (final planet in _transitPlanets) {
      final id = _transitTargetId(planet);
      final position = _graph.positions[id];
      if (position == null || !targetIsVisible(id)) continue;
      addPlanetTouchCandidate(id, position);
      addPlanetHit(
        id,
        Astara3dSceneFocus._raySphereDistance(
          rayOrigin,
          rayDirection,
          position,
          _planetRadius(planet, transit: true) * _planetFocusScale(id),
        ),
      );
      final ringPlaneDistance = _rayHorizontalPlaneDistance(
        rayOrigin,
        rayDirection,
        position.y + 0.015,
      );
      if (ringPlaneDistance != null) {
        final hit = rayOrigin + rayDirection * ringPlaneDistance;
        final hitX = hit.x - position.x;
        final hitZ = hit.z - position.z;
        final hitRadius = math.sqrt(hitX * hitX + hitZ * hitZ);
        final ringCenterRadius =
            _planetRadius(planet, transit: true) * 1.38 + _transitOrbitWidth;
        if ((hitRadius - ringCenterRadius).abs() <=
            _transitOrbitWidth + _transitIndicatorPickTolerance) {
          addPlanetHit(id, ringPlaneDistance);
        }
      }
    }

    var hasExactZodiacMarkerHit = false;
    for (final sign in ZodiacSign.values.take(12)) {
      final id = _signTargetId(sign);
      final center = _graph.positions[id];
      if (center == null || !targetIsVisible(id)) continue;
      final distance = _rayHorizontalPlaneDistance(
        rayOrigin,
        rayDirection,
        _signPickPlaneHeight,
      );
      if (distance == null) continue;
      final hit = rayOrigin + rayDirection * distance;
      final dx = hit.x - center.x;
      final dz = hit.z - center.z;
      final angle = (sign.index * 30 + 15) * math.pi / 180;
      final localX = math.cos(angle) * dx + math.sin(angle) * dz;
      final localY = math.sin(angle) * dx - math.cos(angle) * dz;
      final radius = math.sqrt(hit.x * hit.x + hit.z * hit.z);
      if (localX.abs() <= _signPickHalfWidth &&
          localY.abs() <= _signPickHalfHeight &&
          radius < Astara3dCelestialCamera.zodiacInnerRadius) {
        hasExactZodiacMarkerHit = true;
        addHit(id, distance);
      }
    }

    String? signSectorTarget;
    final signDistance = _rayHorizontalPlaneDistance(
      rayOrigin,
      rayDirection,
      Astara3dDemoLayout.zodiacHeight,
    );
    final signPoint = signDistance == null
        ? null
        : rayOrigin + rayDirection * signDistance;
    final signIndex = signPoint == null
        ? null
        : Astara3dDemoLayout.zodiacIndexAt(signPoint.x, signPoint.z);
    if (signIndex != null && signDistance != null) {
      final targetId = _signTargetId(ZodiacSign.values[signIndex]);
      if (targetIsVisible(targetId)) {
        hasExactZodiacMarkerHit = true;
        signSectorTarget = targetId;
        addHit(targetId, signDistance);
      }
    }

    final constellationHit = _nakshatraOverviewMapVisible
        ? Astara3dSceneFocus.hitTestNakshatraConstellations(
            rayOrigin: rayOrigin,
            rayDirection: rayDirection,
          )
        : null;
    if (constellationHit != null) {
      final targetId = _nakshatraTargetId(constellationHit.index);
      if (targetIsVisible(targetId)) {
        hasExactZodiacMarkerHit = true;
        addHit(targetId, constellationHit.distance);
      }
    }

    final nakshatraDistance = _rayHorizontalPlaneDistance(
      rayOrigin,
      rayDirection,
      Astara3dDemoLayout.nakshatraHeight,
    );
    final nakshatraPoint = nakshatraDistance == null
        ? null
        : rayOrigin + rayDirection * nakshatraDistance;
    final nakshatraIndex = nakshatraPoint == null
        ? null
        : Astara3dDemoLayout.nakshatraIndexAt(
            nakshatraPoint.x,
            nakshatraPoint.z,
          );
    if (nakshatraIndex != null && nakshatraDistance != null) {
      final targetId = _nakshatraTargetId(nakshatraIndex);
      if (targetIsVisible(targetId)) {
        hasExactZodiacMarkerHit = true;
        addHit(targetId, nakshatraDistance);
      }
    }
    for (final entry in _graph.positions.entries) {
      final id = entry.key;
      final center = entry.value;
      final isHouse = id.startsWith('house-');
      final isAscendant = id == 'ascendant';
      if ((!isHouse && !isAscendant) || !targetIsVisible(id)) continue;
      final distance = _rayHorizontalPlaneDistance(
        rayOrigin,
        rayDirection,
        isAscendant ? 0.104 : center.y - 0.006,
      );
      if (distance == null) continue;
      final hit = rayOrigin + rayDirection * distance;
      final dx = hit.x - center.x;
      final dz = hit.z - center.z;
      final angle = math.atan2(center.x, -center.z);
      final radial = math.sin(angle) * dx - math.cos(angle) * dz;
      final tangential = math.cos(angle) * dx + math.sin(angle) * dz;
      final radialHalfWidth = isAscendant
          ? _ascendantPickRadialHalfWidth
          : _housePickRadialHalfWidth;
      final tangentialHalfWidth = isAscendant
          ? _ascendantPickTangentialHalfWidth
          : _housePickTangentialHalfWidth;
      if (radial.abs() <= radialHalfWidth &&
          tangential.abs() <= tangentialHalfWidth) {
        addHit(id, distance);
      }
    }

    for (final aspect in widget.chart.aspects) {
      if (!targetIsVisible(aspect.id)) continue;
      addHit(
        aspect.id,
        Astara3dSceneFocus._raySphereDistance(
          rayOrigin,
          rayDirection,
          _graph.positions[aspect.id],
          _aspectPickRadius,
        ),
      );
      final source = _graph
          .positions['planet-${aspect.sourcePlanet.wireValue.toLowerCase()}'];
      final house = _graph.positions['house-${aspect.targetHouseNumber}'];
      if (source != null && house != null) {
        addHit(
          aspect.id,
          Astara3dSceneFocus._raySegmentDistance(
            rayOrigin,
            rayDirection,
            source,
            house,
            _aspectPickRadius,
          ),
        );
      }
    }

    final signFocusPattern = selectedSignIndex == null
        ? null
        : _graph.signFocusNakshatraPatterns[selectedSignIndex];
    if (selectedSignIndex != null &&
        signFocusPattern != null &&
        _graph.signFocusBillboardLayerMasks[signFocusPattern] ==
            1 << _zodiacLayer.value) {
      final signFocus = _chartPointToWorld(
        _focusPositionForTarget(
          _signTargetId(ZodiacSign.values[selectedSignIndex]),
        ),
      );
      final placement = _cameraComposedSignPlacement(
        signIndex: selectedSignIndex,
        focus: signFocus,
        cameraModelMatrix: cameraModel,
        projectionMatrix: projectionMatrix,
        viewport: viewportSize,
        safeRectNormalized: widget.focusSafeRectNormalized,
      );
      if (placement != null) {
        final cameraRight = Vector3(
          cameraModel[0],
          cameraModel[1],
          cameraModel[2],
        )..normalize();
        final cameraUp = Vector3(cameraModel[4], cameraModel[5], cameraModel[6])
          ..normalize();
        final cameraNormal = Vector3(
          cameraModel[8],
          cameraModel[9],
          cameraModel[10],
        )..normalize();
        final overlayDistance = _rayPlaneDistance(
          worldRayOrigin,
          worldRayDirection,
          placement.position,
          cameraNormal,
        );
        if (overlayDistance != null) {
          final overlayHit =
              worldRayOrigin + worldRayDirection * overlayDistance;
          final offset = overlayHit - placement.position;
          final localX = offset.dot(cameraRight) / placement.diagramSize;
          final localY = offset.dot(cameraUp) / placement.diagramSize;
          final nearest = <({int index, double distanceSquared})>[];
          for (final index in Astara3dNakshatraGeometry.nakshatraIndicesForSign(
            selectedSignIndex,
          )) {
            final centerX =
                Astara3dNakshatraGeometry.signFocusMiniDiagramCenterX(
                  selectedSignIndex,
                  index,
                );
            final halfExtents =
                Astara3dNakshatraGeometry.signFocusMiniDiagramHitHalfExtents(
                  index,
                );
            final dx = localX - centerX;
            if (dx.abs() <= halfExtents.$1 && localY.abs() <= halfExtents.$2) {
              nearest.add((
                index: index,
                distanceSquared: dx * dx + localY * localY,
              ));
            }
          }
          if (nearest.isNotEmpty) {
            nearest.sort(
              (first, second) =>
                  first.distanceSquared.compareTo(second.distanceSquared),
            );
            addHit(_nakshatraTargetId(nearest.first.index), overlayDistance);
          }
        }
      }
    }

    final isUnclaimedSignSector =
        nearestTarget == signSectorTarget && !hasExactZodiacMarkerHit;
    if (isUnclaimedSignSector && nearestPlanetTarget != null) {
      return nearestPlanetTarget;
    }

    // Touch tolerance is an input target in logical pixels, converted to the
    // physical viewport units used by Thermion. It never changes scene size.
    const planetTouchSlopLogicalPixels = 24.0;
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    final maximumTouchSlop = planetTouchSlopLogicalPixels * pixelRatio;
    final mayUseTouchSlop = nearestTarget == null || isUnclaimedSignSector;
    if (mayUseTouchSlop && planetTouchCandidates.isNotEmpty) {
      final candidates = [
        for (final candidate in planetTouchCandidates)
          (
            targetId: candidate.targetId,
            screenCenter: candidate.screenCenter,
            distance: (candidate.screenCenter - screenPosition).length,
          ),
      ]..sort((first, second) => first.distance.compareTo(second.distance));
      final closest = candidates.first;
      final runnerUp = candidates.length > 1 ? candidates[1] : null;
      final ambiguitySlop = pixelRatio;
      if (runnerUp != null &&
          (runnerUp.distance - closest.distance).abs() <= ambiguitySlop) {
        return nearestTarget;
      }

      var safeTouchSlop = maximumTouchSlop;
      for (final candidate in candidates.skip(1)) {
        final centerDistance =
            (candidate.screenCenter - closest.screenCenter).length;
        if (centerDistance <= ambiguitySlop) return nearestTarget;
        safeTouchSlop = math.min(safeTouchSlop, centerDistance / 2);
      }
      if (closest.distance <= safeTouchSlop) return closest.targetId;
    }

    return nearestTarget;
  }

  static double? _rayHorizontalPlaneDistance(
    Vector3 origin,
    Vector3 direction,
    double height,
  ) {
    if (direction.y.abs() < 0.000001) return null;
    final distance = (height - origin.y) / direction.y;
    return distance > 0 ? distance : null;
  }

  static double? _rayPlaneDistance(
    Vector3 origin,
    Vector3 direction,
    Vector3 center,
    Vector3 normal,
  ) {
    final denominator = direction.dot(normal);
    if (denominator.abs() < 0.000001) return null;
    final distance = (center - origin).dot(normal) / denominator;
    return distance > 0 ? distance : null;
  }

  Future<void> _syncSceneVisibility({
    bool force = false,
    bool updateTransitPositions = false,
  }) {
    final viewer = _viewer;
    if (viewer == null) return Future<void>.value();
    _queueFilmOpeningReveal(widget.positionMilliseconds);
    final cue = widget.isExploring ? null : _currentCue();
    final selectedNakshatraIndex = widget.isExploring
        ? _nakshatraIndexForTarget(widget.selectedTargetId)
        : null;
    final transitPositions = _validTransitPositions(widget.transitResult);
    final transitsVisible =
        widget.isExploring &&
        widget.showTransits &&
        transitPositions.isNotEmpty;
    final transitAssetsReady = _transitAssetsReady(transitPositions);
    final selectedTransitPlanet = widget.isExploring
        ? _transitPlanetForTarget(widget.selectedTargetId)
        : null;
    final selectedTargetId = widget.selectedTargetId;
    final signFocus = Astara3dSceneFocus.resolveSignFocus(
      chartMode: widget.chart.mode,
      isExploring: widget.isExploring,
      selectedTargetId: selectedTargetId,
    );
    final signFocusIndex = signFocus.signFocusIndex;
    final vedicSignFocusIndex = signFocus.vedicSignIndex;
    final selectedNatalPlanet =
        widget.isExploring &&
            selectedTargetId != null &&
            _graph.positions.containsKey(selectedTargetId) &&
            widget.chart.bodies.any((body) => body.id == selectedTargetId)
        ? selectedTargetId
        : null;
    final selectedAspectId =
        widget.isExploring &&
            widget.selectedTargetId?.startsWith('aspect-') == true
        ? widget.selectedTargetId
        : null;
    final isTransitFocus =
        selectedTransitPlanet != null &&
        transitsVisible &&
        transitPositions.containsKey(selectedTransitPlanet);
    final isNatalFocus = selectedNatalPlanet != null;
    final isPlanetFocus = isTransitFocus || isNatalFocus;
    final conjunctions = _visibleConjunctions();
    final linkedNatalTargets = {
      for (final event in conjunctions)
        'planet-${event.natalPlanet.wireValue.toLowerCase()}',
    };
    final linkedTransitPlanets = {
      for (final event in conjunctions) event.transitPlanet,
    };
    final dashaTargets = widget.isExploring && widget.showDasha
        ? Astara3dLayers.resolve(
                chart: widget.chart,
                at:
                    widget.dashaReferenceDay ??
                    widget.transitResult?.evaluatedAtUtc ??
                    DateTime.now().toUtc(),
              ).dasha
              .where((entry) => entry.hasNatalBody)
              .map((entry) => 'planet-${entry.planet.wireValue.toLowerCase()}')
              .toSet()
        : <String>{};
    final hasInteriorFocus =
        widget.isExploring &&
        (isPlanetFocus ||
            selectedNakshatraIndex != null ||
            signFocusIndex != null);
    final selectedPlanetNakshatraIndex = isPlanetFocus
        ? _planetNakshatraIndexForTarget(selectedTargetId)
        : null;
    final focusedNakshatraIndex =
        selectedNakshatraIndex ?? selectedPlanetNakshatraIndex;
    final applyTransitPositions =
        force || updateTransitPositions || _transitPositionsDirty;
    final cueKey = widget.isExploring
        ? 'explore:transits:$transitsVisible:focus:${isTransitFocus ? selectedTransitPlanet : 'none'}:natal:${selectedNatalPlanet ?? 'none'}:aspect:${selectedAspectId ?? 'none'}:sign:$signFocusIndex:vedic-sign:$vedicSignFocusIndex:nakshatra:$focusedNakshatraIndex'
        : 'film:${cue?.id ?? 'overview'}:transits:$transitsVisible:nakshatra:$focusedNakshatraIndex';
    if (!force &&
        cueKey == _lastVisibilityCueKey &&
        (!applyTransitPositions || _transitPositionsUpdateRequest != null)) {
      if (widget.isActive && transitsVisible) {
        _scheduleTransitAssetsLoad(_visibilityQueue, viewer, _generation);
      }
      return _visibilityQueue;
    }
    _lastVisibilityCueKey = cueKey;
    final request = ++_visibilityRequestGeneration;
    if (applyTransitPositions) _transitPositionsUpdateRequest = request;
    final generation = _generation;
    final graph = _graph;
    bool isCurrent() =>
        mounted &&
        generation == _generation &&
        request == _visibilityRequestGeneration &&
        identical(viewer, _viewer) &&
        identical(graph, _graph) &&
        !graph.isClosing;
    final aspectFocusTargets = _aspectFocusTargetsForCue(cue);
    final visibility = Astara3dSceneVisibility.forCue(
      cue,
      hasAspectFocusTargets: aspectFocusTargets != null,
      isSelectedExploreAspect: widget.isExploring && aspectFocusTargets != null,
      hasInteriorFocus: hasInteriorFocus,
      hasNakshatraFocus: selectedNakshatraIndex != null,
      isPlanetFocus: isPlanetFocus,
      signFocusIndex: signFocusIndex,
    );
    final curvedZodiacWallVisible = Astara3dSceneFocus.showCurvedZodiacWall(
      isExploring: widget.isExploring,
      hasInteriorFocus: hasInteriorFocus,
      cameraDistance: _cameraDistanceFromCenter,
    );
    final aspectFocusCueId = visibility.aspectFocus
        ? cue?.id ?? widget.selectedTargetId
        : null;
    final aspectFocusTargetId = _aspectTargetFromFocusTargets(
      aspectFocusTargets,
    );
    final aspectFocusChanged = aspectFocusCueId != _activeAspectFocusCueId;
    final resetAspectReveal =
        aspectFocusChanged ||
        (widget.isActive &&
            aspectFocusTargetId != null &&
            _aspectLinkAnimationTimer == null);

    final update = _visibilityQueue.then((_) async {
      if (generation != _generation ||
          request != _visibilityRequestGeneration ||
          !identical(viewer, _viewer)) {
        return;
      }
      if (resetAspectReveal) {
        await _enqueueAspectLinkRevealReset(
          graph,
          aspectFocusTargetId,
          isCurrent: isCurrent,
        );
        if (!isCurrent()) return;
      }
      if (!transitsVisible || applyTransitPositions || !transitAssetsReady) {
        await viewer.setLayerVisibility(_transitLayer, false);
        if (generation != _generation ||
            request != _visibilityRequestGeneration ||
            !identical(viewer, _viewer)) {
          return;
        }
      }
      if (aspectFocusChanged || _aspectFocusLayersDirty) {
        _aspectFocusLayersDirty = true;
        for (final entry in graph.targets.entries) {
          if (generation != _generation ||
              request != _visibilityRequestGeneration ||
              !identical(viewer, _viewer)) {
            return;
          }
          final targetId = entry.value;
          final layer = aspectFocusTargets?.contains(targetId) == true
              ? _aspectFocusLayer
              : _defaultLayerForTarget(targetId);
          if (targetId.startsWith('transit-')) {
            final planet = _transitPlanetForTarget(targetId);
            final isAvailable =
                planet != null && transitPositions.containsKey(planet);
            await viewer.app.renderableManager.setLayerMask(
              entry.key,
              0xff,
              isAvailable ? 1 << _transitLayer.value : 0,
            );
          } else {
            await viewer.app.renderableManager.setVisibilityLayer(
              entry.key,
              layer.value,
            );
          }
        }
        _activeAspectFocusCueId = aspectFocusCueId;
        _aspectFocusLayersDirty = false;
      }
      final natalPlanetLayerMask = 1 << _planetLayer.value;
      for (final entry in graph.targets.entries) {
        if (!entry.value.startsWith('planet-')) continue;
        if (generation != _generation ||
            request != _visibilityRequestGeneration ||
            !identical(viewer, _viewer)) {
          return;
        }
        if (!viewer.app.renderableManager.isRenderable(entry.key)) continue;
        // Saturn's textured ring meshes share the planet target, so mask the
        // ring renderables independently and keep the body selectable.
        final isSaturnRing =
            graph.saturnRingEntitiesByTargetId[entry.value]?.contains(
              entry.key,
            ) ??
            false;
        final planetVisible =
            (!isNatalFocus || entry.value == selectedNatalPlanet) &&
            (!isTransitFocus || linkedNatalTargets.contains(entry.value)) &&
            (!isSaturnRing || visibility.saturnModelRings);
        await viewer.app.renderableManager.setLayerMask(
          entry.key,
          0xff,
          planetVisible ? natalPlanetLayerMask : 0,
        );
      }
      for (final entry in graph.nodeAccretionRingAssetsByTargetId.entries) {
        if (entry.key.startsWith('transit-')) continue;
        if (generation != _generation ||
            request != _visibilityRequestGeneration ||
            !identical(viewer, _viewer)) {
          return;
        }
        final ringMask =
            visibility.nodeAccretionRings &&
                (!isNatalFocus || entry.key == selectedNatalPlanet) &&
                (!isTransitFocus || linkedNatalTargets.contains(entry.key))
            ? natalPlanetLayerMask
            : 0;
        for (final ring in entry.value) {
          await _setAssetLayerMask(viewer, ring, ringMask);
          if (generation != _generation ||
              request != _visibilityRequestGeneration ||
              !identical(viewer, _viewer)) {
            return;
          }
        }
      }
      for (final entry in graph.planetGlowsByTargetId.entries) {
        if (generation != _generation ||
            request != _visibilityRequestGeneration ||
            !identical(viewer, _viewer)) {
          return;
        }
        final planetVisible =
            visibility.chartPlanetGlows &&
            (!isNatalFocus || entry.key == selectedNatalPlanet) &&
            (!isTransitFocus || linkedNatalTargets.contains(entry.key));
        await _setAssetLayerMask(
          viewer,
          entry.value,
          planetVisible ? natalPlanetLayerMask : 0,
        );
      }
      for (final entry in graph.dashaPlanetGlows.entries) {
        if (!isCurrent()) return;
        final visible =
            dashaTargets.contains(entry.key) &&
            visibility.chartPlanetGlows &&
            (!isTransitFocus || linkedNatalTargets.contains(entry.key)) &&
            (!isNatalFocus || entry.key == selectedNatalPlanet);
        await _setAssetLayerMask(
          viewer,
          entry.value,
          visible ? natalPlanetLayerMask : 0,
        );
      }
      await viewer.setLayerVisibility(_heroEarthLayer, visibility.heroEarth);
      if (generation != _generation ||
          request != _visibilityRequestGeneration ||
          !identical(viewer, _viewer)) {
        return;
      }
      await viewer.setLayerVisibility(
        _planetLayer,
        visibility.planets &&
            (!isTransitFocus || linkedNatalTargets.isNotEmpty),
      );
      if (generation != _generation ||
          request != _visibilityRequestGeneration ||
          !identical(viewer, _viewer)) {
        return;
      }
      await viewer.setLayerVisibility(_zodiacLayer, visibility.zodiac);
      if (generation != _generation ||
          request != _visibilityRequestGeneration ||
          !identical(viewer, _viewer)) {
        return;
      }
      for (final entry in graph.interiorZodiacGlyphs.entries) {
        if (!isCurrent()) return;
        final glyphVisible =
            visibility.interiorZodiacGlyphs &&
            curvedZodiacWallVisible &&
            (visibility.interiorZodiacGlyphSignIndex == null ||
                visibility.interiorZodiacGlyphSignIndex == entry.key);
        await _setAssetLayerMask(
          viewer,
          entry.value,
          glyphVisible ? 1 << _zodiacLayer.value : 0,
        );
        if (!isCurrent()) return;
      }
      for (final entry in graph.importedInteriorZodiacGlyphs.entries) {
        if (!isCurrent()) return;
        final glyphVisible =
            visibility.interiorZodiacGlyphs &&
            curvedZodiacWallVisible &&
            (visibility.interiorZodiacGlyphSignIndex == null ||
                visibility.interiorZodiacGlyphSignIndex == entry.key);
        await viewer.app.renderableManager.setLayerMask(
          entry.value,
          0xff,
          glyphVisible ? 1 << _zodiacLayer.value : 0,
        );
        if (!isCurrent()) return;
      }
      await _syncPlanarDialVisibility(
        viewer,
        graph,
        visible: visibility.planarGuides || widget.isExploring,
        isCurrent: isCurrent,
      );
      if (!isCurrent()) return;
      final showOrrery =
          widget.isActive &&
          !widget.isExploring &&
          visibility.zodiac &&
          cue?.kind == Astara3dCueKind.overview;
      final showSpiral =
          widget.isActive &&
          !widget.isExploring &&
          visibility.zodiac &&
          cue?.kind == Astara3dCueKind.lifePeriod;
      for (final ring in graph.filmOrreryRings) {
        await _setAssetLayerMask(
          viewer,
          ring,
          showOrrery ? 1 << _zodiacLayer.value : 0,
        );
        if (generation != _generation ||
            request != _visibilityRequestGeneration ||
            !identical(viewer, _viewer)) {
          return;
        }
      }
      for (final nodes in graph.filmOrreryNodes) {
        await _setAssetLayerMask(
          viewer,
          nodes,
          showOrrery ? 1 << _zodiacLayer.value : 0,
        );
        if (generation != _generation ||
            request != _visibilityRequestGeneration ||
            !identical(viewer, _viewer)) {
          return;
        }
      }
      final spiral = graph.filmSpiral;
      if (spiral != null) {
        await _setAssetLayerMask(
          viewer,
          spiral,
          showSpiral ? 1 << _zodiacLayer.value : 0,
        );
        if (generation != _generation ||
            request != _visibilityRequestGeneration ||
            !identical(viewer, _viewer)) {
          return;
        }
      }
      final spiralHalo = graph.filmSpiralHalo;
      if (spiralHalo != null) {
        await _setAssetLayerMask(
          viewer,
          spiralHalo,
          showSpiral ? 1 << _zodiacLayer.value : 0,
        );
        if (generation != _generation ||
            request != _visibilityRequestGeneration ||
            !identical(viewer, _viewer)) {
          return;
        }
      }
      for (final connectors in graph.filmSpiralConnectors) {
        await _setAssetLayerMask(
          viewer,
          connectors,
          showSpiral ? 1 << _zodiacLayer.value : 0,
        );
        if (generation != _generation ||
            request != _visibilityRequestGeneration ||
            !identical(viewer, _viewer)) {
          return;
        }
      }
      for (final glyph in graph.filmSpiralGlyphs) {
        await _setAssetLayerMask(
          viewer,
          glyph.asset,
          showSpiral ? 1 << _zodiacLayer.value : 0,
        );
        if (generation != _generation ||
            request != _visibilityRequestGeneration ||
            !identical(viewer, _viewer)) {
          return;
        }
      }
      final showClosingConstellation =
          widget.isActive &&
          !widget.isExploring &&
          visibility.zodiac &&
          cue?.kind == Astara3dCueKind.closing;
      for (final asset in <ThermionAsset?>[
        graph.filmConstellationNodes,
        graph.filmConstellationRingLinks,
        graph.filmConstellationRingLinkHalos,
        graph.filmConstellationPlanetConnectors,
        graph.filmConstellationPlanetConnectorHalos,
      ].whereType<ThermionAsset>()) {
        await _setAssetLayerMask(
          viewer,
          asset,
          showClosingConstellation ? 1 << _zodiacLayer.value : 0,
        );
        if (generation != _generation ||
            request != _visibilityRequestGeneration ||
            !identical(viewer, _viewer)) {
          return;
        }
      }
      await _syncNakshatraHighlights(
        viewer,
        request: request,
        generation: generation,
        selectedIndex: null,
        zodiacVisible: visibility.zodiac,
        signFocusLeaderLinks: visibility.signFocusLeaderLinks,
        signFocusIndex: signFocusIndex,
        vedicSignFocusIndex: vedicSignFocusIndex,
        overlayFocusTargetId: selectedPlanetNakshatraIndex == null
            ? null
            : selectedTargetId,
      );
      if (generation != _generation ||
          request != _visibilityRequestGeneration ||
          !identical(viewer, _viewer)) {
        return;
      }
      await viewer.setLayerVisibility(
        _chartDetailLayer,
        visibility.chartDetails && !hasInteriorFocus,
      );
      await viewer.setLayerVisibility(
        _aspectFocusLayer,
        visibility.aspectFocus || selectedPlanetNakshatraIndex != null,
      );
      if (applyTransitPositions) {
        final applied = await _applyTransitPositions(
          viewer,
          request: request,
          generation: generation,
          positions: transitPositions,
        );
        if (!applied ||
            generation != _generation ||
            request != _visibilityRequestGeneration ||
            !identical(viewer, _viewer)) {
          return;
        }
        _transitPositionsDirty = false;
      }
      if (generation != _generation ||
          request != _visibilityRequestGeneration ||
          !identical(viewer, _viewer)) {
        return;
      }
      await viewer.setLayerVisibility(
        _transitLayer,
        transitsVisible && transitAssetsReady,
      );
      if (generation != _generation ||
          request != _visibilityRequestGeneration ||
          !identical(viewer, _viewer)) {
        return;
      }
      final transitOrbit = graph.transitOrbit;
      if (transitOrbit != null) {
        await _setAssetLayerMask(
          viewer,
          transitOrbit,
          visibility.transitOrbit ? 1 << _transitLayer.value : 0,
        );
      }
      for (final planet in _transitPlanets) {
        if (generation != _generation ||
            request != _visibilityRequestGeneration ||
            !identical(viewer, _viewer)) {
          return;
        }
        final available = transitPositions.containsKey(planet);
        final bodyVisible =
            transitsVisible &&
            transitAssetsReady &&
            (!isNatalFocus || linkedTransitPlanets.contains(planet)) &&
            available &&
            _graph.transitAssets.containsKey(planet) &&
            _graph.transitIndicators.containsKey(planet) &&
            (!isTransitFocus || planet == selectedTransitPlanet);
        final mask = bodyVisible ? 1 << _transitLayer.value : 0;
        final body = _graph.transitAssets[planet];
        if (body != null) {
          await _setAssetLayerMask(viewer, body, mask);
          if (generation != _generation ||
              request != _visibilityRequestGeneration ||
              !identical(viewer, _viewer)) {
            return;
          }
        }
        final saturnRingEntities =
            graph.saturnRingEntitiesByTargetId[_transitTargetId(planet)];
        if (saturnRingEntities != null) {
          final ringMask = visibility.saturnModelRings ? mask : 0;
          for (final ringEntity in saturnRingEntities) {
            if (viewer.app.renderableManager.isRenderable(ringEntity)) {
              await viewer.app.renderableManager.setLayerMask(
                ringEntity,
                0xff,
                ringMask,
              );
            }
            if (generation != _generation ||
                request != _visibilityRequestGeneration ||
                !identical(viewer, _viewer)) {
              return;
            }
          }
        }
        final nodeAccretionRings =
            graph.nodeAccretionRingAssetsByTargetId[_transitTargetId(planet)];
        if (nodeAccretionRings != null) {
          final ringMask = visibility.nodeAccretionRings ? mask : 0;
          for (final ring in nodeAccretionRings) {
            await _setAssetLayerMask(viewer, ring, ringMask);
            if (generation != _generation ||
                request != _visibilityRequestGeneration ||
                !identical(viewer, _viewer)) {
              return;
            }
          }
        }
        final indicator = _graph.transitIndicators[planet];
        if (indicator != null) {
          await _setAssetLayerMask(
            viewer,
            indicator,
            visibility.transitPlanetIndicators ? mask : 0,
          );
          if (generation != _generation ||
              request != _visibilityRequestGeneration ||
              !identical(viewer, _viewer)) {
            return;
          }
        }
        final planetGlow = _graph.transitPlanetGlows[planet];
        if (planetGlow != null) {
          await _setAssetLayerMask(
            viewer,
            planetGlow,
            visibility.transitPlanetGlows ? mask : 0,
          );
          if (generation != _generation ||
              request != _visibilityRequestGeneration ||
              !identical(viewer, _viewer)) {
            return;
          }
        }
      }
      final conjunctionAsset = graph.conjunctionLinks;
      final conjunctionBuffer = graph.conjunctionLinkBuffer;
      if (conjunctionAsset != null && conjunctionBuffer != null) {
        final links = Astara3dConjunctionGeometry.linksFor(
          conjunctions,
          graph.positions,
        );
        await graph.trackResourceOperation(() async {
          if (!isCurrent()) return;
          await conjunctionBuffer.setBufferAt(
            0,
            Astara3dConjunctionGeometry.verticesFor(links),
          );
        });
        if (!isCurrent()) return;
        await _setAssetLayerMask(
          viewer,
          conjunctionAsset,
          links.isEmpty ? 0 : 1 << _transitLayer.value,
        );
        if (!isCurrent()) return;
      }
      final camera = _camera;
      if (camera != null) {
        await _syncPlanetFocusFill(viewer, graph, camera);
      }
    });
    final queuedUpdate = update
        .catchError((Object error) {
          if (mounted && generation == _generation) {
            if (request == _visibilityRequestGeneration) {
              _lastVisibilityCueKey = null;
              if (applyTransitPositions) _transitPositionsDirty = true;
            }
            _reportError(error);
          }
        })
        .whenComplete(() {
          if (_transitPositionsUpdateRequest == request) {
            _transitPositionsUpdateRequest = null;
          }
        });
    _visibilityQueue = queuedUpdate;
    if (widget.isActive && transitsVisible) {
      _scheduleTransitAssetsLoad(queuedUpdate, viewer, generation);
    }
    return queuedUpdate;
  }

  void _scheduleTransitAssetsLoad(
    Future<void> visibilityUpdate,
    ThermionViewer viewer,
    int generation,
  ) {
    unawaited(
      visibilityUpdate.then((_) => _ensureTransitAssets(viewer, generation)),
    );
  }

  Set<String>? _aspectFocusTargetsForCue(Astara3dTimelineCue? cue) {
    final targetId = cue?.kind == Astara3dCueKind.aspect
        ? cue?.targetId
        : widget.isExploring
        ? widget.selectedTargetId
        : null;
    if (targetId == null) return null;
    for (final aspect in widget.chart.aspects) {
      if (aspect.id != targetId) continue;
      final sourceId = 'planet-${aspect.sourcePlanet.wireValue.toLowerCase()}';
      final houseId = 'house-${aspect.targetHouseNumber}';
      if (!_graph.positions.containsKey(sourceId) ||
          !_graph.positions.containsKey(houseId) ||
          !_graph.positions.containsKey(aspect.id)) {
        return null;
      }
      return {sourceId, houseId, aspect.id};
    }
    return null;
  }

  static String? _aspectTargetFromFocusTargets(Set<String>? targets) {
    if (targets == null) return null;
    for (final targetId in targets) {
      if (targetId.startsWith('aspect-')) return targetId;
    }
    return null;
  }

  static VisibilityLayers _defaultLayerForTarget(String targetId) {
    if (targetId.startsWith('planet-')) return _planetLayer;
    if (targetId.startsWith('transit-')) return _transitLayer;
    if (targetId.startsWith('nakshatra-')) return _zodiacLayer;
    if (targetId.startsWith('sign-')) return _zodiacLayer;
    if (targetId.startsWith('aspect-')) return _aspectLayer;
    return _chartDetailLayer;
  }

  Future<void> _syncNakshatraFocusAppearance(
    _SceneGraph graph, {
    required bool planetContext,
    required bool Function() isCurrent,
  }) async {
    if (graph.nakshatraPlanetContextStyle == planetContext) return;
    final core = graph.nakshatraFocusCoreMaterial;
    final halo = graph.nakshatraFocusHaloMaterial;
    final vignette = graph.nakshatraFocusVignetteMaterial;
    final pointGlow = graph.nakshatraFocusPointGlowMaterial;
    if (core == null || halo == null || vignette == null || pointGlow == null) {
      return;
    }

    if (!isCurrent()) return;
    graph.nakshatraPlanetContextStyle = null;
    await core.setParameterFloat4(
      'baseColorFactor',
      planetContext ? 0.94 : 1.0,
      planetContext ? 0.98 : 0.94,
      planetContext ? 1.0 : 0.86,
      1.0,
    );
    if (!isCurrent()) return;
    await halo.setParameterFloat4(
      'baseColorFactor',
      planetContext ? 0.38 : 0.4,
      planetContext ? 0.68 : 0.72,
      1.0,
      planetContext ? 0.68 : 0.76,
    );
    if (!isCurrent()) return;
    await vignette.setParameterFloat4(
      'baseColorFactor',
      0.008,
      0.018,
      0.045,
      planetContext ? 0.24 : 0.56,
    );
    if (!isCurrent()) return;
    await pointGlow.setParameterFloat4(
      'baseColorFactor',
      planetContext ? 0.9 : 0.55,
      planetContext ? 0.97 : 0.78,
      1.0,
      planetContext ? 1.0 : 0.72,
    );
    if (isCurrent()) graph.nakshatraPlanetContextStyle = planetContext;
  }

  Future<void> _syncNakshatraHighlights(
    ThermionViewer viewer, {
    required int request,
    required int generation,
    required int? selectedIndex,
    required bool zodiacVisible,
    required bool signFocusLeaderLinks,
    int? signFocusIndex,
    int? vedicSignFocusIndex,
    String? overlayFocusTargetId,
    int? preparedOverlayIndex,
  }) async {
    bool isCurrent() =>
        generation == _generation &&
        request == _visibilityRequestGeneration &&
        identical(viewer, _viewer) &&
        !_graph.isClosing;

    if (!isCurrent()) return;
    await _syncNakshatraFocusAppearance(
      _graph,
      planetContext: overlayFocusTargetId != null,
      isCurrent: isCurrent,
    );
    if (!isCurrent()) return;
    final planarVedicMap = zodiacVisible && widget.isExploring;
    _nakshatraOverviewMapVisible = Astara3dSceneFocus.showsGlobalNakshatraMap(
      zodiacVisible: zodiacVisible,
      selectedNakshatraIndex: selectedIndex,
      signFocusIndex: signFocusIndex,
      planarVedicMap: planarVedicMap,
    );
    final pulseHalos = _graph.nakshatraOverviewPulseHalo;
    if (pulseHalos != null) {
      await _setAssetLayerMask(
        viewer,
        pulseHalos,
        widget.isExploring && _nakshatraOverviewMapVisible
            ? 1 << _zodiacLayer.value
            : 0,
      );
      if (!isCurrent()) return;
    }
    final mapMask = _nakshatraOverviewMapVisible ? 1 << _zodiacLayer.value : 0;
    for (final asset in _graph.nakshatraConstellationMap) {
      if (!isCurrent()) return;
      await _setAssetLayerMask(viewer, asset, mapMask);
    }
    if (!isCurrent()) return;
    final signFocusMask =
        zodiacVisible && vedicSignFocusIndex != null && !planarVedicMap
        ? 1 << _zodiacLayer.value
        : 0;
    var signFocusBillboardReady = false;
    if (signFocusMask != 0 && vedicSignFocusIndex != null) {
      _cancelSignFocusOverlaySync();
      for (final assets in [
        _graph.signFocusNakshatraPatterns,
        _graph.signFocusNakshatraLineHalos,
        _graph.signFocusNakshatraNodeGlows,
        _graph.signFocusNakshatraLeaderHalos,
        _graph.signFocusNakshatraLeaders,
      ]) {
        final asset = assets[vedicSignFocusIndex];
        if (asset != null) {
          await _setSignFocusBillboardAssetLayerMask(
            viewer,
            _graph,
            asset,
            0,
            isCurrent: isCurrent,
          );
        }
        if (!isCurrent()) return;
      }
      final camera = _camera;
      signFocusBillboardReady =
          camera != null &&
          await _syncSignFocusOverlayTransform(
            viewer,
            _graph,
            camera,
            vedicSignFocusIndex,
          );
      if (!isCurrent()) return;
    } else {
      _cancelSignFocusOverlaySync();
    }
    for (final entry in _graph.signFocusNakshatraRangeMarkers.entries) {
      if (!isCurrent()) return;
      await _setAssetLayerMask(
        viewer,
        entry.value,
        entry.key == vedicSignFocusIndex ? signFocusMask : 0,
      );
    }
    if (!isCurrent()) return;
    for (final signFocusAssets in [
      _graph.signFocusNakshatraPatterns,
      _graph.signFocusNakshatraLineHalos,
      _graph.signFocusNakshatraNodeGlows,
    ]) {
      for (final entry in signFocusAssets.entries) {
        if (!isCurrent()) return;
        await _setSignFocusBillboardAssetLayerMask(
          viewer,
          _graph,
          entry.value,
          vedicSignFocusIndex == entry.key && signFocusBillboardReady
              ? signFocusMask
              : 0,
          isCurrent: isCurrent,
        );
      }
      if (!isCurrent()) return;
    }
    final signFocusLeaderMask =
        signFocusBillboardReady &&
            vedicSignFocusIndex != null &&
            signFocusLeaderLinks
        ? signFocusMask
        : 0;
    for (final signFocusLeaderAssets in [
      _graph.signFocusNakshatraLeaderHalos,
      _graph.signFocusNakshatraLeaders,
    ]) {
      for (final entry in signFocusLeaderAssets.entries) {
        if (!isCurrent()) return;
        await _setSignFocusBillboardAssetLayerMask(
          viewer,
          _graph,
          entry.value,
          vedicSignFocusIndex == entry.key ? signFocusLeaderMask : 0,
          isCurrent: isCurrent,
        );
      }
      if (!isCurrent()) return;
    }

    if (signFocusBillboardReady &&
        widget.isActive &&
        vedicSignFocusIndex != null) {
      _startSignFocusConstellationAnimation(
        viewer,
        generation: generation,
        signIndex: vedicSignFocusIndex,
      );
    } else {
      _stopSignFocusConstellationAnimation();
    }

    if (_nakshatraOverviewMapVisible && widget.isActive) {
      _startNakshatraOverviewTwinkle();
    } else {
      _stopNakshatraOverviewTwinkle();
    }

    for (final index in _activeNakshatraHighlightIndices.toList()) {
      if (index == selectedIndex) continue;
      if (!isCurrent()) return;
      final asset = _graph.nakshatraHighlights[index];
      if (asset != null) {
        await _setAssetLayerMask(viewer, asset, 0);
        if (!isCurrent()) return;
      }
      await _setNakshatraFocusOverlayLayerMask(
        viewer: viewer,
        graph: _graph,
        index: index,
        layerMask: 0,
        isCurrent: isCurrent,
      );
      if (!isCurrent()) return;
      _activeNakshatraHighlightIndices.remove(index);
    }

    if (!isCurrent()) return;
    if (selectedIndex == null) {
      _stopNakshatraHaloAnimation();
      return;
    }
    final asset = _graph.nakshatraHighlights[selectedIndex];
    _activeNakshatraHighlightIndices.add(selectedIndex);
    final overlayPlacementReady = preparedOverlayIndex == selectedIndex
        ? true
        : await _prepareNakshatraFocusOverlay(
            viewer,
            _graph,
            selectedIndex,
            focusTargetId: overlayFocusTargetId,
            request: request,
            highlightAsset: asset,
            isCurrent: isCurrent,
          );
    if (!isCurrent()) return;
    if (overlayPlacementReady && preparedOverlayIndex != selectedIndex) {
      await _setNakshatraFocusOverlayLayerMask(
        viewer: viewer,
        graph: _graph,
        index: selectedIndex,
        layerMask: 1 << _zodiacLayer.value,
        isCurrent: isCurrent,
      );
    }
    if (!isCurrent()) return;
    if (widget.isActive && overlayPlacementReady) {
      _startNakshatraHaloAnimation(
        viewer,
        generation: generation,
        index: selectedIndex,
        request: request,
        selectedTargetId: widget.selectedTargetId,
      );
    } else {
      _stopNakshatraHaloAnimation();
    }
  }

  void _startNakshatraHaloAnimation(
    ThermionViewer viewer, {
    required int generation,
    required int index,
    required int request,
    required String? selectedTargetId,
  }) {
    if (_animatingNakshatraHaloIndex == index &&
        _animatingNakshatraHaloTargetId == selectedTargetId &&
        _animatingNakshatraHaloRequest == request &&
        _nakshatraHaloTimer != null) {
      return;
    }
    _stopNakshatraHaloAnimation();
    final graph = _graph;
    final targetId = selectedTargetId;
    final coreBuffer = graph.nakshatraConstellationHighlightCoreBuffers[index];
    final coreColors = graph.nakshatraConstellationHighlightCoreColors[index];
    final vertexBuffer =
        graph.nakshatraConstellationHighlightHaloBuffers[index];
    final pointGlowBuffer =
        graph.nakshatraConstellationHighlightPointGlowBuffers[index];
    if (coreBuffer == null ||
        coreColors == null ||
        vertexBuffer == null ||
        pointGlowBuffer == null ||
        !mounted ||
        !widget.isActive ||
        !widget.isExploring ||
        targetId == null ||
        generation != _generation ||
        request != _visibilityRequestGeneration ||
        !identical(viewer, _viewer)) {
      return;
    }

    final stopwatch = Stopwatch()..start();
    final animationRevision = ++_nakshatraHaloAnimationRevision;
    bool isCurrent() =>
        mounted &&
        widget.isActive &&
        widget.isExploring &&
        request == _visibilityRequestGeneration &&
        Astara3dSceneFocus.matchesNakshatraFocus(
          expectedTargetId: targetId,
          expectedIndex: index,
          selectedTargetId: widget.selectedTargetId,
          selectedIndex: _selectedNakshatraIndexForTarget(
            widget.selectedTargetId,
          ),
        ) &&
        generation == _generation &&
        animationRevision == _nakshatraHaloAnimationRevision &&
        identical(viewer, _viewer) &&
        identical(graph, _graph) &&
        !graph.isClosing;
    _animatingNakshatraHaloIndex = index;
    _animatingNakshatraHaloTargetId = targetId;
    _animatingNakshatraHaloRequest = request;
    _nakshatraHaloStopwatch = stopwatch;
    _nakshatraHaloTimer = Timer.periodic(const Duration(milliseconds: 33), (
      timer,
    ) {
      if (!isCurrent()) {
        timer.cancel();
        if (animationRevision == _nakshatraHaloAnimationRevision) {
          _stopNakshatraHaloAnimation();
        }
        return;
      }
      if (_nakshatraHaloUploadToken != null) return;

      final token = Object();
      _nakshatraHaloUploadToken = token;
      final elapsed = stopwatch.elapsed;
      final elapsedSeconds =
          elapsed.inMicroseconds / Duration.microsecondsPerSecond;
      final reveal = Astara3dSceneFocus.nakshatraFocusRevealOpacities(elapsed);
      final upload = _uploadNakshatraHaloColors(
        token: token,
        graph: graph,
        coreBuffer: coreBuffer,
        coreColors: coreColors,
        coreOpacity: reveal.core,
        haloColors:
            Astara3dNakshatraGeometry.constellationCameraFacingFocusHaloColors(
              index,
              elapsedSeconds,
              revealOpacity: reveal.halo,
            ),
        pointGlowColors: Astara3dNakshatraGeometry.cameraFacingPointGlowColors(
          index,
          elapsedSeconds,
          planetContext: _planetForTarget(targetId) != null,
          revealOpacity: reveal.pointGlows,
        ),
        haloBuffer: vertexBuffer,
        pointGlowBuffer: pointGlowBuffer,
        isCurrent: isCurrent,
      );
      _nakshatraHaloUpload = upload;
      unawaited(
        upload.then((_) {
          if (identical(_nakshatraHaloUpload, upload)) {
            _nakshatraHaloUpload = null;
          }
        }),
      );
    });
  }

  Future<void> _uploadNakshatraHaloColors({
    required _SceneGraph graph,
    required VertexBuffer coreBuffer,
    required Float32List coreColors,
    required double coreOpacity,
    required VertexBuffer haloBuffer,
    required VertexBuffer pointGlowBuffer,
    required Object token,
    required Float32List haloColors,
    required Float32List pointGlowColors,
    required bool Function() isCurrent,
  }) async {
    try {
      if (!isCurrent()) return;
      // createGeometry lays out position, UV0, UV1, then COLOR when the
      // geometry has no normals, so the writable FLOAT4 color stream is 3.
      await graph.trackResourceOperation(() async {
        if (!isCurrent() || graph.isClosing) return;
        await haloBuffer.setBufferAt(3, haloColors);
        if (!isCurrent() || graph.isClosing) return;
        Astara3dNakshatraGeometry.writeCameraFacingFocusCoreOpacity(
          coreColors,
          coreOpacity,
        );
        await coreBuffer.setBufferAt(3, coreColors);
        if (!isCurrent() || graph.isClosing) return;
        await pointGlowBuffer.setBufferAt(3, pointGlowColors);
      });
    } catch (error) {
      if (isCurrent()) {
        _stopNakshatraHaloAnimation();
        _reportError(error);
      }
    } finally {
      if (identical(_nakshatraHaloUploadToken, token)) {
        _nakshatraHaloUploadToken = null;
      }
    }
  }

  void _stopNakshatraHaloAnimation() {
    _nakshatraHaloAnimationRevision++;
    _nakshatraHaloTimer?.cancel();
    _nakshatraHaloTimer = null;
    _nakshatraHaloStopwatch?.stop();
    _nakshatraHaloStopwatch = null;
    _animatingNakshatraHaloIndex = null;
    _animatingNakshatraHaloTargetId = null;
    _animatingNakshatraHaloRequest = null;
  }

  void _startNakshatraOverviewTwinkle() {
    if (!mounted ||
        !widget.isActive ||
        _reduceMotion ||
        !_ready ||
        !_nakshatraOverviewMapVisible ||
        _graph.isClosing ||
        _nakshatraOverviewTwinkleTimer != null) {
      return;
    }
    final viewer = _viewer;
    final graph = _graph;
    final vertexBuffer = graph.nakshatraOverviewNodeGlowBuffer;
    final colors = graph.nakshatraOverviewNodeGlowColors;
    if (viewer == null || vertexBuffer == null || colors == null) return;

    final stopwatch = Stopwatch()..start();
    final generation = _generation;
    final revision = ++_nakshatraOverviewTwinkleRevision;
    _nakshatraOverviewTwinkleStopwatch = stopwatch;
    _nakshatraOverviewTwinkleTimer = Timer.periodic(
      _nakshatraOverviewTwinkleInterval,
      (timer) {
        final isCurrent =
            mounted &&
            widget.isActive &&
            _ready &&
            _nakshatraOverviewMapVisible &&
            generation == _generation &&
            revision == _nakshatraOverviewTwinkleRevision &&
            identical(viewer, _viewer) &&
            identical(graph, _graph) &&
            !graph.isClosing;
        if (!isCurrent) {
          timer.cancel();
          if (revision == _nakshatraOverviewTwinkleRevision) {
            _stopNakshatraOverviewTwinkle();
          }
          return;
        }
        if (_nakshatraOverviewTwinkleUploadToken != null) return;

        final token = Object();
        _nakshatraOverviewTwinkleUploadToken = token;
        final elapsedSeconds =
            stopwatch.elapsedMicroseconds / Duration.microsecondsPerSecond;
        unawaited(
          _uploadNakshatraOverviewTwinkle(
            viewer,
            graph,
            vertexBuffer,
            generation: generation,
            revision: revision,
            token: token,
            elapsedSeconds: elapsedSeconds,
            colors: colors,
          ),
        );
      },
    );
  }

  Future<void> _uploadNakshatraOverviewTwinkle(
    ThermionViewer viewer,
    _SceneGraph graph,
    VertexBuffer vertexBuffer, {
    required int generation,
    required int revision,
    required Object token,
    required double elapsedSeconds,
    required Float32List colors,
  }) async {
    bool isCurrent() =>
        mounted &&
        widget.isActive &&
        _ready &&
        _nakshatraOverviewMapVisible &&
        generation == _generation &&
        revision == _nakshatraOverviewTwinkleRevision &&
        identical(viewer, _viewer) &&
        identical(graph, _graph) &&
        !graph.isClosing;

    try {
      if (!isCurrent()) return;
      // The token stays held until node and any pulse uploads finish, so these
      // graph-owned color buffers are not rewritten while a call is pending.
      // The combined mesh uses the same writable COLOR stream as the focused halos.
      Astara3dNakshatraGeometry.writeConstellationNodeGlowColors(
        colors,
        elapsedSeconds,
        natalIndices: graph.natalNakshatraIndices,
      );
      await vertexBuffer.setBufferAt(3, colors);
      if (!isCurrent()) return;
      final signatureBuffer = graph.zodiacSignatureStarBuffer;
      final signatureColors = graph.zodiacSignatureStarColors;
      if (widget.isExploring &&
          signatureBuffer != null &&
          signatureColors != null) {
        Astara3dZodiacSignatureGeometry.writeFlatStarColors(
          signatureColors,
          elapsedSeconds,
        );
        await signatureBuffer.setBufferAt(3, signatureColors);
        if (!isCurrent()) return;
      }
      final pulseHaloBuffer = graph.nakshatraOverviewPulseHaloBuffer;
      final pulseHaloColors = graph.nakshatraOverviewPulseHaloColors;
      if (widget.isExploring &&
          pulseHaloBuffer != null &&
          pulseHaloColors != null) {
        Astara3dNakshatraGeometry.writeConstellationPulseHaloColors(
          pulseHaloColors,
          elapsedSeconds,
          natalIndices: graph.natalNakshatraIndices,
        );
        await pulseHaloBuffer.setBufferAt(3, pulseHaloColors);
        if (!isCurrent()) return;
      }

      final haloMaterial = graph.nakshatraConstellationHaloMaterial;
      final haloAlpha =
          _nakshatraOverviewHaloBaseOpacity +
          math.sin(
                elapsedSeconds * _nakshatraOverviewHaloPulseAngularVelocity,
              ) *
              _nakshatraOverviewHaloPulseAmplitude;
      final previousHaloAlpha = graph.nakshatraOverviewHaloAlpha;
      if (widget.isExploring &&
          haloMaterial != null &&
          (previousHaloAlpha == null ||
              (previousHaloAlpha - haloAlpha).abs() >=
                  _nakshatraOverviewHaloWriteThreshold)) {
        graph.filmRevealAlphas.remove('constellation-halo');
        await haloMaterial.setParameterFloat4(
          'baseColorFactor',
          1.0,
          1.0,
          1.0,
          haloAlpha,
        );
        graph.filmRevealAlphas.remove('constellation-halo');
        if (isCurrent() && widget.isExploring) {
          graph.nakshatraOverviewHaloAlpha = haloAlpha;
        } else if (isCurrent()) {
          graph.nakshatraOverviewHaloAlpha = null;
          _queueFilmOpeningReveal(widget.positionMilliseconds);
        }
      }
    } catch (error) {
      if (isCurrent()) {
        _stopNakshatraOverviewTwinkle();
        _reportError(error);
      }
    } finally {
      if (identical(_nakshatraOverviewTwinkleUploadToken, token)) {
        _nakshatraOverviewTwinkleUploadToken = null;
      }
    }
  }

  void _stopNakshatraOverviewTwinkle() {
    _nakshatraOverviewTwinkleRevision++;
    _nakshatraOverviewTwinkleTimer?.cancel();
    _nakshatraOverviewTwinkleTimer = null;
    _nakshatraOverviewTwinkleStopwatch?.stop();
    _nakshatraOverviewTwinkleStopwatch = null;
    _graph.nakshatraOverviewHaloAlpha = null;
    _graph.filmRevealAlphas.remove('constellation-halo');
  }

  bool _isSignFocusAnimationTarget(int signIndex) =>
      widget.isExploring &&
      widget.chart.mode == AstrologyMode.vedic &&
      _signIndexForTarget(widget.selectedTargetId ?? '') == signIndex;

  void _startSignFocusConstellationAnimation(
    ThermionViewer viewer, {
    required int generation,
    required int signIndex,
  }) {
    if (_animatingSignFocusConstellationIndex == signIndex &&
        _signFocusConstellationAnimationTimer != null) {
      return;
    }
    _stopSignFocusConstellationAnimation();
    final graph = _graph;
    final patternBuffer =
        graph.signFocusNakshatraPatternColorBuffers[signIndex];
    final patternColors = graph.signFocusNakshatraPatternColors[signIndex];
    final nodeGlowBuffer =
        graph.signFocusNakshatraNodeGlowColorBuffers[signIndex];
    final nodeGlowColors = graph.signFocusNakshatraNodeGlowColors[signIndex];
    if (patternBuffer == null ||
        patternColors == null ||
        nodeGlowBuffer == null ||
        nodeGlowColors == null ||
        !mounted ||
        !widget.isActive ||
        !_ready ||
        !_isSignFocusAnimationTarget(signIndex) ||
        generation != _generation ||
        !identical(viewer, _viewer)) {
      return;
    }

    final stopwatch = Stopwatch()..start();
    final revision = ++_signFocusConstellationAnimationRevision;
    bool isCurrent() =>
        mounted &&
        widget.isActive &&
        _ready &&
        _isSignFocusAnimationTarget(signIndex) &&
        generation == _generation &&
        revision == _signFocusConstellationAnimationRevision &&
        identical(viewer, _viewer) &&
        identical(graph, _graph) &&
        !graph.isClosing;

    _animatingSignFocusConstellationIndex = signIndex;
    _signFocusConstellationAnimationStopwatch = stopwatch;
    _signFocusConstellationAnimationTimer = Timer.periodic(
      _signFocusConstellationAnimationInterval,
      (timer) {
        if (!isCurrent()) {
          timer.cancel();
          if (revision == _signFocusConstellationAnimationRevision) {
            _stopSignFocusConstellationAnimation();
          }
          return;
        }
        if (_signFocusConstellationUploadToken != null) return;

        final token = Object();
        _signFocusConstellationUploadToken = token;
        final elapsedSeconds =
            stopwatch.elapsedMicroseconds / Duration.microsecondsPerSecond;
        unawaited(
          _uploadSignFocusConstellationColors(
            viewer,
            graph,
            signIndex: signIndex,
            generation: generation,
            revision: revision,
            token: token,
            patternBuffer: patternBuffer,
            patternColors: patternColors,
            nodeGlowBuffer: nodeGlowBuffer,
            nodeGlowColors: nodeGlowColors,
            elapsedSeconds: elapsedSeconds,
          ),
        );
      },
    );
  }

  Future<void> _uploadSignFocusConstellationColors(
    ThermionViewer viewer,
    _SceneGraph graph, {
    required int signIndex,
    required int generation,
    required int revision,
    required Object token,
    required VertexBuffer patternBuffer,
    required Float32List patternColors,
    required VertexBuffer nodeGlowBuffer,
    required Float32List nodeGlowColors,
    required double elapsedSeconds,
  }) async {
    bool isCurrent() =>
        mounted &&
        widget.isActive &&
        _ready &&
        _isSignFocusAnimationTarget(signIndex) &&
        generation == _generation &&
        revision == _signFocusConstellationAnimationRevision &&
        identical(viewer, _viewer) &&
        identical(graph, _graph) &&
        !graph.isClosing;

    try {
      if (!isCurrent()) return;
      await graph.trackResourceOperation(() async {
        if (!isCurrent() || graph.isClosing) return;
        Astara3dNakshatraGeometry.writeSignFocusConstellationCoreColors(
          signIndex,
          elapsedSeconds,
          patternColors,
        );
        await patternBuffer.setBufferAt(3, patternColors);
        if (!isCurrent() || graph.isClosing) return;
        Astara3dNakshatraGeometry.writeSignFocusConstellationNodeGlowColors(
          signIndex,
          elapsedSeconds,
          nodeGlowColors,
        );
        await nodeGlowBuffer.setBufferAt(3, nodeGlowColors);
      });
    } catch (error) {
      if (isCurrent()) {
        _stopSignFocusConstellationAnimation();
        _reportError(error);
      }
    } finally {
      if (identical(_signFocusConstellationUploadToken, token)) {
        _signFocusConstellationUploadToken = null;
      }
    }
  }

  void _stopSignFocusConstellationAnimation() {
    _signFocusConstellationAnimationRevision++;
    _signFocusConstellationAnimationTimer?.cancel();
    _signFocusConstellationAnimationTimer = null;
    _signFocusConstellationAnimationStopwatch?.stop();
    _signFocusConstellationAnimationStopwatch = null;
    _animatingSignFocusConstellationIndex = null;
  }

  void _syncFilmPlaybackClock({bool reanchor = false}) {
    if (!widget.isActive || widget.isExploring || !widget.isPlaying) {
      _filmPlaybackAnchorPositionMilliseconds = widget.positionMilliseconds;
      _filmPlaybackStopwatch.stop();
      return;
    }
    if (reanchor || !_filmPlaybackStopwatch.isRunning) {
      _filmPlaybackAnchorPositionMilliseconds = widget.positionMilliseconds;
      _filmPlaybackStopwatch
        ..reset()
        ..start();
    }
  }

  int get _filmPlaybackPositionMilliseconds {
    if (!widget.isActive ||
        widget.isExploring ||
        !widget.isPlaying ||
        !_filmPlaybackStopwatch.isRunning) {
      return widget.positionMilliseconds;
    }
    return math.min(
      widget.timeline.durationMilliseconds,
      _filmPlaybackAnchorPositionMilliseconds +
          _filmPlaybackStopwatch.elapsedMilliseconds,
    );
  }

  static bool _isFilmWheelCue(Astara3dTimelineCue? cue) =>
      cue?.kind == Astara3dCueKind.overview ||
      cue?.kind == Astara3dCueKind.lifePeriod ||
      cue?.kind == Astara3dCueKind.closing;

  void _syncFilmWheelAnimation() {
    final viewer = _viewer;
    final graph = _graph;
    final cue = widget.isExploring ? null : _currentCue();
    if (!widget.isActive ||
        !_ready ||
        viewer == null ||
        !_isFilmWheelCue(cue)) {
      _stopFilmWheelAnimation();
      return;
    }

    if (widget.isPlaying) {
      _startFilmWheelAnimation(viewer, graph);
    } else {
      _stopFilmWheelAnimation();
    }
    _enqueueFilmWheelPose(
      viewer,
      graph,
      cue: cue!,
      positionMilliseconds: _filmPlaybackPositionMilliseconds,
    );
  }

  void _startFilmWheelAnimation(ThermionViewer viewer, _SceneGraph graph) {
    if (_filmWheelAnimationTimer != null) return;
    final generation = _generation;
    _filmWheelAnimationTimer = Timer.periodic(_filmWheelAnimationInterval, (
      timer,
    ) {
      final cue = widget.isExploring ? null : _currentCue();
      final isCurrent =
          mounted &&
          widget.isActive &&
          widget.isPlaying &&
          _ready &&
          _isFilmWheelCue(cue) &&
          generation == _generation &&
          identical(viewer, _viewer) &&
          identical(graph, _graph);
      if (!isCurrent) {
        timer.cancel();
        if (identical(_filmWheelAnimationTimer, timer)) {
          _filmWheelAnimationTimer = null;
        }
        _filmWheelTransformRevision++;
        return;
      }
      _enqueueFilmWheelPose(
        viewer,
        graph,
        cue: cue!,
        positionMilliseconds: _filmPlaybackPositionMilliseconds,
      );
    });
  }

  void _stopFilmWheelAnimation() {
    _filmWheelAnimationTimer?.cancel();
    _filmWheelAnimationTimer = null;
    _filmWheelTransformRevision++;
  }

  void _enqueueFilmWheelPose(
    ThermionViewer viewer,
    _SceneGraph graph, {
    required Astara3dTimelineCue cue,
    required int positionMilliseconds,
  }) {
    final cueEnd = cue.startMilliseconds + cue.durationMilliseconds;
    final boundedPosition = positionMilliseconds.clamp(
      cue.startMilliseconds,
      cueEnd,
    );
    final localProgress = cue.durationMilliseconds <= 0
        ? 1.0
        : ((boundedPosition - cue.startMilliseconds) / cue.durationMilliseconds)
              .clamp(0.0, 1.0);
    final generation = _generation;
    final poseKey = cue.kind == Astara3dCueKind.overview
        ? 'overview:$boundedPosition'
        : cue.kind == Astara3dCueKind.lifePeriod
        ? 'lifePeriod:${_filmWheelEaseInOutCubic((localProgress / _filmSpiralRevealFraction).clamp(0.0, 1.0)).toStringAsFixed(5)}'
        : 'closing:$boundedPosition';
    final previousRequestedPoseKey = _filmWheelLastRequestedPoseKey;
    final request = ++_filmWheelTransformRevision;
    _filmWheelLastRequestedPoseKey = poseKey;
    if (graph.filmWheelPoseKey == poseKey &&
        previousRequestedPoseKey == poseKey) {
      return;
    }

    bool isCurrent() =>
        mounted &&
        widget.isActive &&
        generation == _generation &&
        request == _filmWheelTransformRevision &&
        identical(viewer, _viewer) &&
        identical(graph, _graph);

    final update = _filmWheelTransformQueue.then((_) async {
      if (!isCurrent()) return;

      final transforms = <({ThermionAsset asset, Matrix4 transform})>[];
      final nodeColorUpdates = <Future<void>>[];
      if (cue.kind == Astara3dCueKind.overview) {
        final elapsedSeconds = boundedPosition / Duration.millisecondsPerSecond;
        for (var index = 0; index < graph.filmOrreryRings.length; index++) {
          final transform = Matrix4.identity()
            ..rotateX(_filmOrreryTiltX[index] * localProgress)
            ..rotateY(
              elapsedSeconds *
                  Astara3dFilmWheelGeometry.orreryAngularSpeeds[index],
            )
            ..rotateZ(_filmOrreryTiltZ[index] * localProgress);
          transforms.add((
            asset: graph.filmOrreryRings[index],
            transform: transform,
          ));
          if (index < graph.filmOrreryNodes.length) {
            transforms.add((
              asset: graph.filmOrreryNodes[index],
              transform: transform.clone(),
            ));
            final nodeColorBuffer =
                index < graph.filmOrreryNodeColorBuffers.length
                ? graph.filmOrreryNodeColorBuffers[index]
                : null;
            if (nodeColorBuffer != null) {
              nodeColorUpdates.add(
                nodeColorBuffer.setBufferAt(
                  3,
                  Astara3dFilmWheelGeometry.createOrreryNodeColors(
                    count: Astara3dFilmWheelGeometry.orreryNodeCounts[index],
                    ringIndex: index,
                    timeSeconds: elapsedSeconds,
                    reveal: 1,
                  ),
                ),
              );
            }
          }
        }
      } else if (cue.kind == Astara3dCueKind.closing) {
        final elapsedSeconds = boundedPosition / Duration.millisecondsPerSecond;
        final ringReveal = _filmWheelEaseInOutCubic(
          (localProgress / _filmConstellationRingRevealEnd).clamp(0.0, 1.0),
        );
        final connectorReveal = _filmWheelEaseInOutCubic(
          ((localProgress - _filmConstellationConnectorRevealStart) /
                  (_filmConstellationConnectorRevealEnd -
                      _filmConstellationConnectorRevealStart))
              .clamp(0.0, 1.0),
        );
        final nodeBuffer = graph.filmConstellationNodeColorBuffer;
        if (nodeBuffer != null) {
          nodeColorUpdates.add(
            nodeBuffer.setBufferAt(
              3,
              Astara3dFilmConstellationGeometry.nodeColors(
                elapsedSeconds,
                reveal: ringReveal,
              ),
            ),
          );
        }
        final ringLinkBuffer = graph.filmConstellationRingLinkColorBuffer;
        if (ringLinkBuffer != null) {
          nodeColorUpdates.add(
            ringLinkBuffer.setBufferAt(
              3,
              Astara3dFilmConstellationGeometry.ringLinkColors(ringReveal),
            ),
          );
        }
        final ringHaloBuffer = graph.filmConstellationRingLinkHaloColorBuffer;
        if (ringHaloBuffer != null) {
          nodeColorUpdates.add(
            ringHaloBuffer.setBufferAt(
              3,
              Astara3dFilmConstellationGeometry.ringLinkHaloColors(ringReveal),
            ),
          );
        }
        final connectorBuffer =
            graph.filmConstellationPlanetConnectorColorBuffer;
        if (connectorBuffer != null) {
          nodeColorUpdates.add(
            connectorBuffer.setBufferAt(
              3,
              Astara3dFilmConstellationGeometry.planetConnectorColors(
                graph.filmConstellationConnections,
                connectorReveal,
              ),
            ),
          );
        }
        final connectorHaloBuffer =
            graph.filmConstellationPlanetConnectorHaloColorBuffer;
        if (connectorHaloBuffer != null) {
          nodeColorUpdates.add(
            connectorHaloBuffer.setBufferAt(
              3,
              Astara3dFilmConstellationGeometry.planetConnectorHaloColors(
                graph.filmConstellationConnections,
                connectorReveal,
              ),
            ),
          );
        }
      } else {
        final reveal = _filmWheelEaseInOutCubic(
          (localProgress / _filmSpiralRevealFraction).clamp(0.0, 1.0),
        );
        final transform = Matrix4.identity()
          ..scaleByDouble(1.0, reveal, 1.0, 1.0);
        final spiral = graph.filmSpiral;
        if (spiral != null) {
          transforms.add((asset: spiral, transform: transform));
        }
        final spiralHalo = graph.filmSpiralHalo;
        if (spiralHalo != null) {
          final haloTransform = transform.clone()
            ..translateByVector3(Vector3(0, -_filmSpiralHaloOffset, 0));
          transforms.add((asset: spiralHalo, transform: haloTransform));
        }
        for (final connectors in graph.filmSpiralConnectors) {
          transforms.add((asset: connectors, transform: transform.clone()));
        }
        for (final glyph in graph.filmSpiralGlyphs) {
          transforms.add((
            asset: glyph.asset,
            transform: transform * glyph.baseTransform,
          ));
        }
      }

      await Future.wait([
        ...nodeColorUpdates,
        for (final entry in transforms)
          entry.asset.setTransform(entry.transform),
      ]);
      if (isCurrent()) graph.filmWheelPoseKey = poseKey;
    });
    _filmWheelTransformQueue = update.catchError((Object error) {
      if (isCurrent()) {
        graph.filmWheelPoseKey = null;
        _reportError(error);
      }
    });
  }

  static double _filmWheelEaseInOutCubic(double progress) {
    if (progress < 0.5) return 4 * progress * progress * progress;
    final shifted = -2 * progress + 2;
    return 1 - shifted * shifted * shifted / 2;
  }

  void _startPlanetAxialSpin() {
    if (!mounted ||
        !widget.isActive ||
        !_ready ||
        _planetAxialSpinTimer != null) {
      return;
    }
    final viewer = _viewer;
    if (viewer == null || _graph.planetSpinAssets.isEmpty) return;

    final stopwatch = _planetAxialSpinStopwatch ??= Stopwatch();
    if (!stopwatch.isRunning) stopwatch.start();
    final generation = _generation;
    final revision = ++_planetAxialSpinRevision;
    final graph = _graph;
    _planetAxialSpinTimer = Timer.periodic(_planetAxialSpinInterval, (timer) {
      final isCurrent =
          mounted &&
          widget.isActive &&
          _ready &&
          generation == _generation &&
          revision == _planetAxialSpinRevision &&
          identical(viewer, _viewer) &&
          identical(graph, _graph);
      if (!isCurrent) {
        timer.cancel();
        if (revision == _planetAxialSpinRevision) _stopPlanetAxialSpin();
        return;
      }
      if (_planetAxialSpinUpdateToken != null) return;

      final token = Object();
      _planetAxialSpinUpdateToken = token;
      unawaited(
        _updatePlanetAxialSpin(
          viewer,
          graph,
          stopwatch: stopwatch,
          generation: generation,
          revision: revision,
          token: token,
        ),
      );
    });
  }

  Future<void> _updatePlanetAxialSpin(
    ThermionViewer viewer,
    _SceneGraph graph, {
    required Stopwatch stopwatch,
    required int generation,
    required int revision,
    required Object token,
  }) async {
    bool isCurrent() =>
        mounted &&
        widget.isActive &&
        _ready &&
        generation == _generation &&
        revision == _planetAxialSpinRevision &&
        identical(viewer, _viewer) &&
        identical(graph, _graph);

    try {
      final elapsedSeconds = widget.isExploring
          ? stopwatch.elapsedMicroseconds / Duration.microsecondsPerSecond
          : _filmPlaybackPositionMilliseconds / Duration.millisecondsPerSecond;
      final updates = <Future<void>>[];
      for (final entry in graph.planetSpinAssets.entries) {
        if (!isCurrent()) return;
        if (entry.key.startsWith('transit-') &&
            (_transitPositionsDirty ||
                _transitPositionsUpdateRequest != null)) {
          continue;
        }
        final position = graph.positions[entry.key];
        if (position == null) continue;
        final angle =
            _reduceMotion || !_supportsPlanetAxialSpin(entry.value.planet)
            ? 0.0
            : _planetAxialSpinAngle(entry.value.planet, elapsedSeconds);
        final scale = _planetFocusScale(entry.key);
        final previousAngle = graph.planetSpinAnglesRadians[entry.key];
        if (previousAngle != null &&
            (angle - previousAngle).abs() < 0.0001 &&
            graph.planetSpinScales[entry.key] == scale) {
          continue;
        }
        updates.add(
          entry.value.asset.setTransform(
            _planetAxialSpinTransform(
              position,
              entry.value.baseTransform,
              entry.value.localPole,
              entry.value.poleAlignment,
              angle,
              scale,
            ),
          ),
        );
        graph.planetSpinAnglesRadians[entry.key] = angle;
        graph.planetSpinScales[entry.key] = scale;
      }
      await Future.wait(updates);
    } catch (error) {
      if (isCurrent()) {
        _stopPlanetAxialSpin();
        _reportError(error);
      }
    } finally {
      if (identical(_planetAxialSpinUpdateToken, token)) {
        _planetAxialSpinUpdateToken = null;
      }
    }
  }

  void _stopPlanetAxialSpin() {
    _planetAxialSpinRevision++;
    _planetAxialSpinTimer?.cancel();
    _planetAxialSpinTimer = null;
    _planetAxialSpinStopwatch?.stop();
  }

  void _startPlanetGlowPulse() {
    if (!mounted ||
        !widget.isActive ||
        _reduceMotion ||
        !_ready ||
        _planetGlowPulseTimer != null) {
      return;
    }
    final viewer = _viewer;
    if (viewer == null) return;

    final stopwatch = Stopwatch()..start();
    final generation = _generation;
    final revision = ++_planetGlowPulseRevision;
    _planetGlowPulseStopwatch = stopwatch;
    _planetGlowPulseTimer = Timer.periodic(_planetGlowPulseInterval, (timer) {
      final isCurrent =
          mounted &&
          widget.isActive &&
          _ready &&
          generation == _generation &&
          revision == _planetGlowPulseRevision &&
          identical(viewer, _viewer);
      if (!isCurrent) {
        timer.cancel();
        if (revision == _planetGlowPulseRevision) _stopPlanetGlowPulse();
        return;
      }
      if (_planetGlowPulseUpdateInFlight) return;

      _planetGlowPulseUpdateInFlight = true;
      final elapsedSeconds =
          stopwatch.elapsedMicroseconds / Duration.microsecondsPerSecond;
      unawaited(
        _updatePlanetGlowPulse(
          viewer,
          _graph,
          generation: generation,
          revision: revision,
          elapsedSeconds: elapsedSeconds,
        ),
      );
    });
  }

  Future<void> _updatePlanetGlowPulse(
    ThermionViewer viewer,
    _SceneGraph graph, {
    required int generation,
    required int revision,
    required double elapsedSeconds,
  }) async {
    bool isCurrent() =>
        mounted &&
        widget.isActive &&
        _ready &&
        generation == _generation &&
        revision == _planetGlowPulseRevision &&
        identical(viewer, _viewer) &&
        identical(graph, _graph);

    try {
      // The wheel, chart positions and pick targets share the animated root.
      final previousBillboardRotation =
          graph.planetGlowBillboardRotationRadians;
      if (_chartRotationTimer != null &&
          (previousBillboardRotation == null ||
              (previousBillboardRotation - _chartRootRotationRadians).abs() >=
                  _planetGlowBillboardRotationThreshold)) {
        final camera = _camera;
        if (camera != null) {
          await _syncPlanetGlowBillboards(viewer, graph, camera);
          if (!isCurrent()) return;
        }
      }
      for (final entry in graph.planetGlowPulses.entries.toList(
        growable: false,
      )) {
        if (!isCurrent()) return;
        final pulse = entry.value;
        final isFocused = _highlightedTarget == entry.key;
        final angularVelocity = isFocused
            ? _planetGlowFocusAngularVelocity
            : _planetGlowPulseAngularVelocity;
        final wave =
            (math.sin(elapsedSeconds * angularVelocity + pulse.phase) + 1) / 2;
        final opacity =
            pulse.baseOpacity *
            (isFocused ? 1.15 + wave * 0.2 : 0.88 + wave * 0.16);
        if (pulse.lastOpacity == null ||
            (pulse.lastOpacity! - opacity).abs() >= 0.004) {
          await pulse.material.setParameterFloat4(
            'baseColorFactor',
            pulse.color.r,
            pulse.color.g,
            pulse.color.b,
            opacity,
          );
          pulse.lastOpacity = opacity;
        }
        final ringPulses = graph.nodeAccretionRingPulsesByTargetId[entry.key];
        if (ringPulses == null) continue;
        for (final ringPulse in ringPulses) {
          if (!isCurrent()) return;
          final ringWave =
              (math.sin(elapsedSeconds * 0.72 + ringPulse.phase) + 1) / 2;
          final ringOpacity = ringPulse.baseOpacity * (0.82 + ringWave * 0.18);
          if (ringPulse.lastOpacity != null &&
              (ringPulse.lastOpacity! - ringOpacity).abs() < 0.004) {
            continue;
          }
          await ringPulse.material.setParameterFloat4(
            'baseColorFactor',
            ringPulse.color.r,
            ringPulse.color.g,
            ringPulse.color.b,
            ringOpacity,
          );
          ringPulse.lastOpacity = ringOpacity;
        }
      }
    } catch (error) {
      if (isCurrent()) {
        _stopPlanetGlowPulse();
        _reportError(error);
      }
    } finally {
      if (revision == _planetGlowPulseRevision) {
        _planetGlowPulseUpdateInFlight = false;
      }
    }
  }

  void _stopPlanetGlowPulse() {
    _planetGlowPulseRevision++;
    _planetGlowPulseTimer?.cancel();
    _planetGlowPulseTimer = null;
    _planetGlowPulseStopwatch?.stop();
    _planetGlowPulseStopwatch = null;
    _planetGlowPulseUpdateInFlight = false;
  }

  ({String targetId, String key, Astara3dTimelineCue? cue})?
  _aspectLinkFocusContext() {
    final cue = widget.isExploring ? null : _currentCue();
    final targetId = widget.isExploring
        ? widget.selectedTargetId
        : cue?.kind == Astara3dCueKind.aspect
        ? cue?.targetId
        : null;
    if (targetId == null || !_graph.aspectLineEndpoints.containsKey(targetId)) {
      return null;
    }
    final key = widget.isExploring
        ? 'explore:$targetId'
        : 'film:${cue!.id}:${cue.startMilliseconds}:$targetId';
    return (targetId: targetId, key: key, cue: cue);
  }

  void _syncAspectLinkAnimation() {
    final viewer = _viewer;
    final graph = _graph;
    final context = _aspectLinkFocusContext();
    if (!mounted ||
        !_ready ||
        !widget.isActive ||
        viewer == null ||
        graph.aspectPulseBead == null ||
        context == null) {
      _stopAspectLinkAnimation();
      return;
    }
    if (_aspectLinkAnimationKey == context.key &&
        (_aspectLinkAnimationTimer != null ||
            _aspectLinkAnimationUploadToken != null)) {
      return;
    }

    _stopAspectLinkAnimation();
    final generation = _generation;
    final revision = ++_aspectLinkAnimationRevision;
    final stopwatch = Stopwatch()..start();
    _aspectLinkAnimationStopwatch = stopwatch;
    _aspectLinkAnimationKey = context.key;
    bool isCurrent() =>
        mounted &&
        _ready &&
        widget.isActive &&
        generation == _generation &&
        revision == _aspectLinkAnimationRevision &&
        identical(viewer, _viewer) &&
        identical(graph, _graph) &&
        !graph.isClosing &&
        _aspectLinkFocusContext()?.key == context.key;

    final resetToken = Object();
    _aspectLinkAnimationUploadToken = resetToken;
    _aspectLinkAnimationQueue = _aspectLinkAnimationQueue
        .then((_) async {
          if (isCurrent()) {
            await _resetAspectLinkReveal(
              graph,
              context.targetId,
              isCurrent: isCurrent,
            );
          }
        })
        .catchError((Object error) {
          if (isCurrent()) {
            _stopAspectLinkAnimation();
            _reportError(error);
          }
        })
        .whenComplete(() {
          if (identical(_aspectLinkAnimationUploadToken, resetToken)) {
            _aspectLinkAnimationUploadToken = null;
          }
          if (!isCurrent() || _aspectLinkAnimationTimer != null) return;
          _aspectLinkAnimationTimer = Timer.periodic(
            _aspectLinkAnimationInterval,
            (timer) {
              if (!isCurrent()) {
                timer.cancel();
                if (revision == _aspectLinkAnimationRevision) {
                  _stopAspectLinkAnimation();
                }
                return;
              }
              if (context.cue != null &&
                  !widget.isPlaying &&
                  _aspectLinkLastRenderedCueKey == context.key &&
                  _aspectLinkLastRenderedFilmPositionMilliseconds ==
                      widget.positionMilliseconds) {
                return;
              }
              if (_aspectLinkAnimationUploadToken != null) return;

              final token = Object();
              _aspectLinkAnimationUploadToken = token;
              _aspectLinkAnimationQueue = _aspectLinkAnimationQueue
                  .then((_) async {
                    if (!isCurrent()) return;
                    final framePositionMilliseconds = context.cue == null
                        ? null
                        : widget.positionMilliseconds;
                    final frameSeekRevision = widget.timelineSeekRevision;
                    final elapsedSeconds = context.cue == null
                        ? stopwatch.elapsedMicroseconds /
                              Duration.microsecondsPerSecond
                        : math.max(
                                0,
                                framePositionMilliseconds! -
                                    context.cue!.startMilliseconds,
                              ) /
                              Duration.millisecondsPerSecond;
                    await _updateAspectLinkAnimationFrame(
                      viewer,
                      graph,
                      contextKey: context.key,
                      targetId: context.targetId,
                      generation: generation,
                      revision: revision,
                      frameSeekRevision: frameSeekRevision,
                      token: token,
                      framePositionMilliseconds: framePositionMilliseconds,
                      elapsedSeconds: elapsedSeconds,
                    );
                  })
                  .catchError((Object error) {
                    if (isCurrent()) {
                      _stopAspectLinkAnimation();
                      _reportError(error);
                    }
                  })
                  .whenComplete(() {
                    if (identical(_aspectLinkAnimationUploadToken, token)) {
                      _aspectLinkAnimationUploadToken = null;
                    }
                  });
            },
          );
        });
  }

  Future<void> _resetAspectLinkReveal(
    _SceneGraph graph,
    String? targetId, {
    required bool Function() isCurrent,
  }) async {
    if (!isCurrent()) return;
    if (targetId != null) {
      final rainbowOffset = _aspectRainbowPhase(targetId);
      final coreBuffer = graph.aspectCoreBuffers[targetId];
      final coreColors = graph.aspectCoreColorBuffers[targetId];
      if (coreBuffer != null && coreColors != null) {
        _writeAspectLineVertexColors(
          coreColors,
          0,
          spectrumOffset: rainbowOffset,
        );
        await coreBuffer.setBufferAt(3, coreColors);
        if (!isCurrent()) return;
      }
      final haloBuffer = graph.aspectHaloBuffers[targetId];
      final haloColors = graph.aspectHaloColorBuffers[targetId];
      if (haloBuffer != null && haloColors != null) {
        _writeAspectLineVertexColors(
          haloColors,
          0,
          spectrumOffset: rainbowOffset,
        );
        await haloBuffer.setBufferAt(3, haloColors);
        if (!isCurrent()) return;
      }
      graph.aspectCoreRevealProgress[targetId] = 0;
      graph.aspectHaloRevealProgress[targetId] = 0;
      graph.aspectRainbowOffsets[targetId] = rainbowOffset;
    }

    if (!isCurrent()) return;
    final material = graph.aspectPulseBeadMaterial;
    if (material == null) return;
    final color = targetId == null
        ? const Color(0xffa88df4)
        : _highlightedTarget == targetId
        ? const Color(0xff6fe5ff)
        : _baseColorForTarget(targetId);
    await material.setParameterFloat4(
      'baseColorFactor',
      color.r,
      color.g,
      color.b,
      0,
    );
    if (!isCurrent()) return;
    graph.aspectPulseLastColor = color;
    graph.aspectPulseLastOpacity = 0;
  }

  Future<void> _enqueueAspectLinkRevealReset(
    _SceneGraph graph,
    String? targetId, {
    required bool Function() isCurrent,
  }) {
    final token = Object();
    _aspectLinkAnimationUploadToken = token;
    return _aspectLinkAnimationQueue = _aspectLinkAnimationQueue
        .then((_) async {
          if (!isCurrent()) return;
          await _resetAspectLinkReveal(graph, targetId, isCurrent: isCurrent);
        })
        .catchError((Object error) {
          if (isCurrent()) _reportError(error);
        })
        .whenComplete(() {
          if (identical(_aspectLinkAnimationUploadToken, token)) {
            _aspectLinkAnimationUploadToken = null;
          }
        });
  }

  Future<void> _updateAspectLinkAnimationFrame(
    ThermionViewer viewer,
    _SceneGraph graph, {
    required String contextKey,
    required String targetId,
    required int generation,
    required int revision,
    required int frameSeekRevision,
    required Object token,
    required int? framePositionMilliseconds,
    required double elapsedSeconds,
  }) async {
    bool isCurrent() =>
        mounted &&
        _ready &&
        widget.isActive &&
        generation == _generation &&
        revision == _aspectLinkAnimationRevision &&
        widget.timelineSeekRevision == frameSeekRevision &&
        identical(viewer, _viewer) &&
        identical(graph, _graph) &&
        _aspectLinkAnimationUploadToken == token &&
        (framePositionMilliseconds == null ||
            (!widget.isPlaying &&
                widget.positionMilliseconds == framePositionMilliseconds) ||
            (widget.isPlaying &&
                (widget.positionMilliseconds - framePositionMilliseconds)
                        .abs() <=
                    _aspectLinkMaximumPlaybackFrameLagMilliseconds)) &&
        _aspectLinkFocusContext()?.targetId == targetId;

    final endpoints = graph.aspectLineEndpoints[targetId];
    final bead = graph.aspectPulseBead;
    final beadMaterial = graph.aspectPulseBeadMaterial;
    final camera = _camera;
    if (endpoints == null ||
        bead == null ||
        beadMaterial == null ||
        camera == null) {
      return;
    }

    final haloReveal = _smoothReveal(
      elapsedSeconds / _aspectLinkHaloRevealDurationSeconds,
    );
    final coreReveal = _smoothReveal(
      (elapsedSeconds - _aspectLinkCoreRevealDelaySeconds) /
          _aspectLinkCoreRevealDurationSeconds,
    );
    final rainbowOffset =
        (_aspectRainbowPhase(targetId) +
            elapsedSeconds * _aspectLinkRainbowCyclesPerSecond) %
        1.0;
    final previousRainbowOffset =
        graph.aspectRainbowOffsets[targetId] ?? _aspectRainbowPhase(targetId);
    final rainbowOffsetDelta = (rainbowOffset - previousRainbowOffset).abs();
    final rainbowChanged =
        math.min(rainbowOffsetDelta, 1 - rainbowOffsetDelta) >=
        _aspectLinkRainbowWriteThreshold;
    final coreRevealChanged =
        (coreReveal - (graph.aspectCoreRevealProgress[targetId] ?? 0)).abs() >=
        0.01;
    final haloRevealChanged =
        (haloReveal - (graph.aspectHaloRevealProgress[targetId] ?? 0)).abs() >=
        0.01;
    if (rainbowChanged || coreRevealChanged || haloRevealChanged) {
      final coreBuffer = graph.aspectCoreBuffers[targetId];
      final coreColors = graph.aspectCoreColorBuffers[targetId];
      if (coreBuffer != null && coreColors != null) {
        _writeAspectLineVertexColors(
          coreColors,
          coreReveal,
          spectrumOffset: rainbowOffset,
        );
        await coreBuffer.setBufferAt(3, coreColors);
        if (!isCurrent()) return;
        graph.aspectCoreRevealProgress[targetId] = coreReveal;
      }
      final haloBuffer = graph.aspectHaloBuffers[targetId];
      final haloColors = graph.aspectHaloColorBuffers[targetId];
      if (haloBuffer != null && haloColors != null) {
        _writeAspectLineVertexColors(
          haloColors,
          haloReveal,
          spectrumOffset: rainbowOffset,
        );
        await haloBuffer.setBufferAt(3, haloColors);
        if (!isCurrent()) return;
        graph.aspectHaloRevealProgress[targetId] = haloReveal;
      }
      graph.aspectRainbowOffsets[targetId] = rainbowOffset;
    }

    final travelStartSeconds = math.max(
      _aspectLinkHaloRevealDurationSeconds,
      _aspectLinkCoreRevealDelaySeconds + _aspectLinkCoreRevealDurationSeconds,
    );
    final pulseElapsed = math.max(0, elapsedSeconds - travelStartSeconds);
    final progress = (pulseElapsed * _aspectLinkPulseCyclesPerSecond) % 1.0;
    final position = _aspectQuadraticPoint(
      endpoints.start,
      endpoints.control,
      endpoints.end,
      progress,
    );
    final cameraModel = _chartLocalCameraModel(await camera.getModelMatrix());
    if (!isCurrent()) return;
    await bead.setTransform(
      Astara3dNodeGlowGeometry.billboardTransform(
        cameraModelMatrix: cameraModel,
        position: position,
        depthOffset: -0.012,
      ),
    );
    if (!isCurrent()) return;

    final spectrumColor = _aspectSpectrumColor(
      progress,
      spectrumOffset: rainbowOffset,
    );
    final color = _highlightedTarget == targetId
        ? Color.lerp(spectrumColor, const Color(0xffe4f7ff), 0.22)!
        : spectrumColor;
    final endpointFade = math.min(
      _smoothReveal(progress / _aspectLinkBeadEndpointFadeFraction),
      _smoothReveal((1 - progress) / _aspectLinkBeadEndpointFadeFraction),
    );
    final opacity =
        _smoothReveal((elapsedSeconds - travelStartSeconds) / 0.3) *
        endpointFade;
    if (graph.aspectPulseLastColor != color ||
        graph.aspectPulseLastOpacity == null ||
        (graph.aspectPulseLastOpacity! - opacity).abs() >= 0.02) {
      await beadMaterial.setParameterFloat4(
        'baseColorFactor',
        color.r,
        color.g,
        color.b,
        opacity,
      );
      if (!isCurrent()) return;
      graph.aspectPulseLastColor = color;
      graph.aspectPulseLastOpacity = opacity;
    }

    if (isCurrent()) {
      _aspectLinkLastRenderedCueKey = contextKey;
      _aspectLinkLastRenderedFilmPositionMilliseconds =
          framePositionMilliseconds;
    }
  }

  void _stopAspectLinkAnimation() {
    _aspectLinkAnimationRevision++;
    _aspectLinkAnimationTimer?.cancel();
    _aspectLinkAnimationTimer = null;
    _aspectLinkAnimationStopwatch?.stop();
    _aspectLinkAnimationStopwatch = null;
    _aspectLinkAnimationKey = null;
    _aspectLinkLastRenderedCueKey = null;
    _aspectLinkLastRenderedFilmPositionMilliseconds = null;
  }

  static double _smoothReveal(double progress) {
    final value = progress.clamp(0.0, 1.0);
    return value * value * (3 - 2 * value);
  }

  Future<bool> _applyTransitPositions(
    ThermionViewer viewer, {
    required int request,
    required int generation,
    required Map<AstrologyPlanet, double> positions,
  }) async {
    bool isCurrent() =>
        generation == _generation &&
        request == _visibilityRequestGeneration &&
        identical(viewer, _viewer);

    final nextPositions = <String, Vector3>{};
    for (final planet in _transitPlanets) {
      if (!isCurrent()) return false;
      final asset = _graph.transitAssets[planet];
      final indicator = _graph.transitIndicators[planet];
      if (asset == null || indicator == null) continue;
      final ringAssets =
          _graph.nodeAccretionRingAssetsByTargetId[_transitTargetId(planet)] ??
          const <ThermionAsset>[];
      final planetGlow = _graph.transitPlanetGlows[planet];
      final longitude = positions[planet];
      if (longitude == null) {
        await _setAssetLayerMask(viewer, asset, 0);
        if (!isCurrent()) return false;
        await _setAssetLayerMask(viewer, indicator, 0);
        if (!isCurrent()) return false;
        if (planetGlow != null) {
          await _setAssetLayerMask(viewer, planetGlow, 0);
          if (!isCurrent()) return false;
        }
        for (final ring in ringAssets) {
          await _setAssetLayerMask(viewer, ring, 0);
          if (!isCurrent()) return false;
        }
        continue;
      }
      final position = _transitPoint(planet, longitude);
      final baseTransform = _transitBodyTransform(planet, position);
      await asset.setTransform(baseTransform);
      if (!isCurrent()) return false;
      final spinTarget = _graph.planetSpinAssets[_transitTargetId(planet)];
      if (spinTarget != null) {
        _graph.planetSpinAssets[_transitTargetId(planet)] = (
          planet: spinTarget.planet,
          asset: spinTarget.asset,
          baseTransform: baseTransform,
          localPole: spinTarget.localPole,
          poleAlignment: spinTarget.poleAlignment,
        );
        _graph.planetSpinAnglesRadians.remove(_transitTargetId(planet));
      }
      for (var index = 0; index < ringAssets.length; index++) {
        await ringAssets[index].setTransform(
          _nodeAccretionRingTransform(position, index == 0 ? 0.14 : -0.1),
        );
        if (!isCurrent()) return false;
      }
      final indicatorPosition = Vector3(
        position.x,
        position.y + 0.015,
        position.z,
      );
      await indicator.setTransform(
        Matrix4.identity()..setTranslation(indicatorPosition),
      );
      if (!isCurrent()) return false;
      if (planetGlow != null) {
        final camera = _camera;
        if (camera != null) {
          final cameraModelMatrix = _chartLocalCameraModel(
            await camera.getModelMatrix(),
          );
          if (!isCurrent()) return false;
          await planetGlow.setTransform(
            _planetGlowTransform(
              cameraModelMatrix: cameraModelMatrix,
              position: position,
              planet: planet,
              targetId: _transitTargetId(planet),
            ),
          );
          if (!isCurrent()) return false;
        }
      }
      await _setAssetLayerMask(viewer, asset, 1 << _transitLayer.value);
      if (!isCurrent()) return false;
      await _setAssetLayerMask(viewer, indicator, 1 << _transitLayer.value);
      if (!isCurrent()) return false;
      if (planetGlow != null) {
        await _setAssetLayerMask(viewer, planetGlow, 1 << _transitLayer.value);
        if (!isCurrent()) return false;
      }
      for (final ring in ringAssets) {
        await _setAssetLayerMask(viewer, ring, 1 << _transitLayer.value);
        if (!isCurrent()) return false;
      }
      nextPositions[_transitTargetId(planet)] = position;
    }

    for (final planet in _transitPlanets) {
      _graph.positions.remove(_transitTargetId(planet));
    }
    _graph.positions.addAll(nextPositions);
    return isCurrent();
  }

  Future<void> _flyTo(
    Vector3 focus, {
    required double distance,
    Vector3? viewDirection,
    Vector3? up,
    double? fitRadius,
  }) async {
    _stopChartRotation();
    await _chartRootTransformQueue;
    final worldFocus = _chartPointToWorld(focus);
    final worldViewDirection = viewDirection == null
        ? null
        : _chartDirectionToWorld(viewDirection);
    _cameraPreferredUp = up == null
        ? Vector3(0, 1, 0)
        : _chartDirectionToWorld(up);
    _sceneInput.setOrbitTarget(worldFocus);
    final camera = _camera;
    if (camera == null) return;
    _stopCameraTimer();
    _clearCameraShot();
    _clearCameraShotSeeds();
    final generation = _generation;
    final request = ++_cameraRequestGeneration;
    final current = await camera.getPosition();
    if (generation != _generation ||
        request != _cameraRequestGeneration ||
        !identical(camera, _camera)) {
      return;
    }
    if (fitRadius != null) {
      final fieldOfViews = await Future.wait<double>([
        camera.getHorizontalFieldOfView(),
        camera.getVerticalFieldOfView(),
      ]);
      if (generation != _generation ||
          request != _cameraRequestGeneration ||
          !identical(camera, _camera)) {
        return;
      }
      distance = Astara3dCameraFraming.fitSphereDistance(
        radius: fitRadius,
        horizontalFieldOfViewDegrees: fieldOfViews[0],
        verticalFieldOfViewDegrees: fieldOfViews[1],
      );
    }
    var direction = worldViewDirection ?? (current - worldFocus);
    if (direction.length2 < 0.01) direction = Vector3(0.35, 0.22, 1);
    direction.normalize();
    _cameraFrom = current;
    _cameraControl = null;
    final cameraTo = worldFocus + direction * distance;
    final cameraFocusFrom = _cameraFocus ?? worldFocus;
    _cameraTo = cameraTo;
    _cameraFocusFrom = cameraFocusFrom;
    _cameraFocus = worldFocus;
    if ((widget.isPlaying || widget.isExploring) && !_reduceMotion) {
      _startCameraFlight(
        const Duration(milliseconds: 650),
        flight: Astara3dCameraFlight(
          from: _cameraPoint(current),
          to: _cameraPoint(cameraTo),
          focusFrom: _cameraPoint(cameraFocusFrom),
          focusTo: _cameraPoint(worldFocus),
          durationMilliseconds: 650,
          motion: Astara3dCameraMotion.arc,
          easing: Astara3dCameraEasing.cinematic,
        ),
      );
    } else {
      _cameraStopwatch = null;
      _cameraFlightDuration = null;
      _queueCameraLookAt(cameraTo, worldFocus);
    }
  }

  Future<void> _flyToOverview() async {
    _cameraPreferredUp = Vector3(0, 0, 1);
    _stopChartRotation();
    await _chartRootTransformQueue;
    _sceneInput.setOrbitTarget(Vector3.zero());
    final camera = _camera;
    if (camera == null) return;
    _stopCameraTimer();
    _clearCameraShot();
    _clearCameraShotSeeds();
    final generation = _generation;
    final request = ++_cameraRequestGeneration;
    final current = await camera.getPosition();
    if (generation != _generation ||
        request != _cameraRequestGeneration ||
        !identical(camera, _camera)) {
      return;
    }
    final horizontalFieldOfView = await camera.getHorizontalFieldOfView();
    if (generation != _generation ||
        request != _cameraRequestGeneration ||
        !identical(camera, _camera)) {
      return;
    }
    final fittedDistance = Astara3dCameraFraming.overviewDistance(
      sceneRadius: 7.6,
      horizontalFieldOfViewDegrees: horizontalFieldOfView,
    );
    final horizontalDistance = math.max(
      Astara3dCelestialCamera.nakshatraOuterRadius + 0.5,
      fittedDistance / math.sqrt(1 + 0.86 * 0.86),
    );
    final pose = Astara3dCelestialCamera.overviewPose(
      horizontalDistance: horizontalDistance,
    );
    _cameraFrom = current;
    _cameraControl = null;
    final cameraTo = Vector3(pose.position.x, pose.position.y, pose.position.z);
    final cameraFocusTo = Vector3(pose.focus.x, pose.focus.y, pose.focus.z);
    final cameraFocusFrom = _cameraFocus ?? cameraFocusTo;
    _cameraTo = cameraTo;
    _cameraFocusFrom = cameraFocusFrom;
    _cameraFocus = cameraFocusTo;
    if ((widget.isPlaying || widget.isExploring) && !_reduceMotion) {
      _startCameraFlight(
        const Duration(milliseconds: 720),
        flight: Astara3dCameraFlight(
          from: _cameraPoint(current),
          to: _cameraPoint(cameraTo),
          focusFrom: _cameraPoint(cameraFocusFrom),
          focusTo: _cameraPoint(cameraFocusTo),
          durationMilliseconds: 720,
          motion: Astara3dCameraMotion.arc,
          easing: Astara3dCameraEasing.cinematic,
        ),
      );
    } else {
      _cameraStopwatch = null;
      _cameraFlightDuration = null;
      _queueCameraLookAt(cameraTo, cameraFocusTo);
    }
  }

  void _syncCameraShot(Astara3dTimelineCue cue, Astara3dCameraShot shot) {
    final camera = _camera;
    if (camera == null) return;

    _cameraPreferredUp = Vector3(0, 1, 0);

    _stopCameraTimer();
    if (!identical(_activeCameraShotCue, cue)) {
      final previousCue = _activeCameraShotCue;
      final previousPosition = _lastCameraShotTimelinePositionMilliseconds;
      final followsPlayback =
          widget.isPlaying &&
          previousCue != null &&
          previousCue.startMilliseconds + previousCue.durationMilliseconds ==
              cue.startMilliseconds &&
          previousPosition != null &&
          widget.positionMilliseconds >= previousPosition &&
          widget.positionMilliseconds - previousPosition <= 250;
      final startPose = _cameraShotSeeds.putIfAbsent(
        cue.id,
        () => followsPlayback
            ? _visibleCameraPose ?? _cameraPoseAtCueStart(cue)
            : _cameraPoseAtCueStart(cue),
      );
      final flight = _cameraFlightForCue(cue, shot, startPose);
      _activeCameraShotCue = cue;
      _cameraShotFlight = flight;
      _cameraFrom = _scenePoint(flight.from);
      final controlPoint = shot.controlPoint;
      _cameraControl = controlPoint == null ? null : _scenePoint(controlPoint);
      _cameraTo = _scenePoint(flight.to);
      _cameraFocusFrom = _scenePoint(flight.focusFrom);
      _cameraFocus = _scenePoint(flight.focusTo);
    }

    final flight = _cameraShotFlight;
    if (flight == null) return;
    _cameraFlightDuration = Duration(milliseconds: cue.durationMilliseconds);
    _cameraTimelineAnchorMilliseconds = widget.positionMilliseconds;
    _applyCameraShotAtTimelinePosition(
      flight,
      cue,
      widget.positionMilliseconds,
    );

    final cueEndMilliseconds = cue.startMilliseconds + cue.durationMilliseconds;
    if (widget.isPlaying && widget.positionMilliseconds < cueEndMilliseconds) {
      _cameraStopwatch = Stopwatch()..start();
      _startCameraFlightTicker();
    } else {
      _cameraStopwatch = null;
    }
  }

  void _applyCameraShotAtTimelinePosition(
    Astara3dCameraFlight flight,
    Astara3dTimelineCue cue,
    int positionMilliseconds,
  ) {
    _queueFilmOpeningReveal(positionMilliseconds);
    _lastCameraShotTimelinePositionMilliseconds = positionMilliseconds;
    final elapsedMilliseconds = positionMilliseconds - cue.startMilliseconds;
    final entryDurationMilliseconds = flight.durationMilliseconds;
    if (elapsedMilliseconds <= entryDurationMilliseconds) {
      _applyCameraFlightProgress(
        (elapsedMilliseconds / entryDurationMilliseconds).clamp(0.0, 1.0),
      );
      return;
    }

    final cueEndMilliseconds = cue.startMilliseconds + cue.durationMilliseconds;
    final restDurationMilliseconds = math.max(
      1,
      cueEndMilliseconds - cue.startMilliseconds - entryDurationMilliseconds,
    );
    final restProgress =
        ((elapsedMilliseconds - entryDurationMilliseconds) /
                restDurationMilliseconds)
            .clamp(0.0, 1.0);
    final pose = flight.restPoseAtProgress(restProgress);
    _queueCameraLookAt(_scenePoint(pose.position), _scenePoint(pose.focus));
  }

  void _startCameraFlight(Duration duration, {Astara3dCameraFlight? flight}) {
    if (_camera == null || duration.inMilliseconds <= 0) return;
    _stopCameraTimer();
    _clearCameraShot();
    _cameraShotFlight = flight;
    _cameraFlightDuration = duration;
    _cameraTimelineAnchorMilliseconds = widget.positionMilliseconds;
    _cameraStopwatch = Stopwatch()..start();
    _startCameraFlightTicker();
  }

  void _queueFilmOpeningReveal(int positionMilliseconds) {
    final viewer = _viewer;
    if (viewer == null) return;
    _pendingFilmOpeningReveal = (
      viewer: viewer,
      graph: _graph,
      generation: _generation,
      revision: _filmOpeningRevealRevision,
      position: positionMilliseconds,
      isExploring: widget.isExploring,
      selectedTargetId: widget.selectedTargetId,
    );
    if (_filmOpeningRevealRunning) return;
    _filmOpeningRevealRunning = true;
    unawaited(_drainFilmOpeningReveal());
  }

  Future<void> _drainFilmOpeningReveal() async {
    try {
      while (true) {
        final frame = _pendingFilmOpeningReveal;
        if (frame == null) break;
        _pendingFilmOpeningReveal = null;
        try {
          await _applyFilmOpeningReveal(frame);
        } catch (error) {
          if (mounted &&
              frame.generation == _generation &&
              identical(frame.viewer, _viewer)) {
            _reportError(error);
          }
        }
      }
    } finally {
      _filmOpeningRevealRunning = false;
      if (_pendingFilmOpeningReveal != null) {
        _filmOpeningRevealRunning = true;
        unawaited(_drainFilmOpeningReveal());
      }
    }
  }

  Future<void> _applyFilmOpeningReveal(
    ({
      ThermionViewer viewer,
      _SceneGraph graph,
      int generation,
      int revision,
      int position,
      bool isExploring,
      String? selectedTargetId,
    })
    frame,
  ) async {
    bool isCurrent() =>
        mounted &&
        frame.generation == _generation &&
        frame.revision == _filmOpeningRevealRevision &&
        identical(frame.viewer, _viewer) &&
        identical(frame.graph, _graph) &&
        frame.isExploring == widget.isExploring &&
        frame.selectedTargetId == widget.selectedTargetId;
    if (!isCurrent()) return;

    final cue = _timelineCueAt(frame.position);
    final focusTargetId = frame.isExploring
        ? frame.selectedTargetId
        : cue?.targetId;
    final isZodiacIntro = !frame.isExploring && cue?.id == 'opening-zodiac';
    final progress = isZodiacIntro
        ? ((frame.position - cue!.startMilliseconds) / cue.durationMilliseconds)
              .clamp(0.0, 1.0)
        : 1.0;
    double stage(double start, double end) {
      final t = ((progress - start) / (end - start)).clamp(0.0, 1.0);
      return t * t * (3 - 2 * t);
    }

    Future<void> setAlpha({
      required String key,
      required MaterialInstance? material,
      required double red,
      required double green,
      required double blue,
      required double baseAlpha,
      required double reveal,
    }) async {
      if (!isCurrent() || material == null) return;
      final alpha = baseAlpha * reveal;
      final previous = frame.graph.filmRevealAlphas[key];
      if (previous != null && (previous - alpha).abs() < 0.01) return;
      await material.setParameterFloat4(
        'baseColorFactor',
        red,
        green,
        blue,
        alpha,
      );
      if (isCurrent()) {
        frame.graph.filmRevealAlphas[key] = alpha;
      } else {
        frame.graph.filmRevealAlphas.remove(key);
      }
    }

    // Keep the ring, constellation and glyph reveal beats inside this cue so
    // seeking and pause always resolve to the same frame.
    await setAlpha(
      key: 'dial',
      material: frame.graph.zodiacWheelMaterial,
      red: _zodiacWheelColor.r,
      green: _zodiacWheelColor.g,
      blue: _zodiacWheelColor.b,
      baseAlpha: 0.62,
      reveal: stage(0, 0.46),
    );
    final constellationReveal = stage(0.44, 0.76);
    await setAlpha(
      key: 'constellation-halo',
      material: frame.graph.nakshatraConstellationHaloMaterial,
      red: 1,
      green: 1,
      blue: 1,
      baseAlpha: _nakshatraOverviewHaloBaseOpacity,
      reveal: constellationReveal,
    );
    await setAlpha(
      key: 'constellation-nodes',
      material: frame.graph.nakshatraConstellationNodeMaterial,
      red: 1,
      green: 1,
      blue: 1,
      baseAlpha: 1,
      reveal: constellationReveal,
    );
    await setAlpha(
      key: 'constellation-lines',
      material: frame.graph.nakshatraConstellationLineMaterial,
      red: 1,
      green: 1,
      blue: 1,
      baseAlpha: 0.5,
      reveal: constellationReveal,
    );

    final focusedSectorIndex = _zodiacSectorIndexForTarget(
      focusTargetId,
      frame.graph,
    );
    final zodiacSectorReveal = _zodiacSignSectorRevealAt(
      frame.position,
      isExploring: frame.isExploring,
    );
    final curvedZodiacWallVisible = Astara3dSceneFocus.showCurvedZodiacWall(
      isExploring: frame.isExploring,
      hasInteriorFocus: _hasInteriorFocusForTarget(
        frame.isExploring ? frame.selectedTargetId : null,
      ),
      cameraDistance: _cameraDistanceFromCenter,
    );
    for (final sign in ZodiacSign.values.take(12)) {
      final index = sign.index;
      final sectorColor = _zodiacBandColor(_zodiacSignColors[index]);
      final sectorOpacity = Astara3dSceneFocus.zodiacSectorOpacity(
        sectorIndex: index,
        focusedSectorIndex: focusedSectorIndex,
        isPlanetFocus:
            frame.isExploring && _planetForTarget(focusTargetId) != null,
        isInteriorFocus:
            frame.isExploring &&
            (_planetForTarget(focusTargetId) != null ||
                _signIndexForTarget(focusTargetId ?? '') != null ||
                _nakshatraIndexForTarget(focusTargetId) != null),
      );
      await setAlpha(
        key: 'zodiac-sector-${sign.name}',
        material: frame.graph.zodiacSignSectorMaterials[index],
        red: sectorColor.r,
        green: sectorColor.g,
        blue: sectorColor.b,
        baseAlpha: Astara3dSceneFocus.zodiacSectorMaterialOpacity(
          baseOpacity: sectorOpacity,
          reveal: zodiacSectorReveal,
          curvedWallVisible: curvedZodiacWallVisible,
        ),
        reveal: 1,
      );

      final stagger = ((index * 5) % 12) * 0.012;
      final targetId = _signTargetId(sign);
      final glyphColor = focusTargetId == targetId
          ? const Color(0xff6fe5ff)
          : _zodiacGlyphColor;
      await setAlpha(
        key: 'glyph-${sign.name}',
        material: frame.graph.targetMaterials[targetId],
        red: glyphColor.r,
        green: glyphColor.g,
        blue: glyphColor.b,
        baseAlpha: 1,
        reveal: stage(0.58 + stagger, 0.78 + stagger),
      );
      final glyphHaloColor = focusTargetId == targetId
          ? const Color(0xff6fe5ff)
          : _zodiacGlyphHaloColor;
      await setAlpha(
        key: 'glyph-halo-${sign.name}',
        material: frame.graph.targetHaloMaterials[targetId],
        red: glyphHaloColor.r,
        green: glyphHaloColor.g,
        blue: glyphHaloColor.b,
        baseAlpha: _zodiacGlyphHaloOpacity,
        reveal: stage(0.58 + stagger, 0.78 + stagger),
      );
    }
  }

  void _startCameraFlightTicker() {
    final generation = _generation;
    final camera = _camera;
    final stopwatch = _cameraStopwatch;
    final duration = _cameraFlightDuration;
    if (camera == null || stopwatch == null || duration == null) return;
    final request = ++_cameraRequestGeneration;
    final timer = Timer.periodic(const Duration(milliseconds: 33), (timer) {
      if (generation != _generation ||
          request != _cameraRequestGeneration ||
          !mounted ||
          !identical(camera, _camera)) {
        timer.cancel();
        return;
      }

      final flight = _cameraShotFlight;
      final cue = _activeCameraShotCue;
      if (flight != null && cue != null) {
        final timelinePosition =
            _cameraTimelineAnchorMilliseconds + stopwatch.elapsedMilliseconds;
        _applyCameraShotAtTimelinePosition(flight, cue, timelinePosition);
        final cueEndMilliseconds =
            cue.startMilliseconds + cue.durationMilliseconds;
        if (timelinePosition < cueEndMilliseconds) return;
      } else {
        final progress =
            (stopwatch.elapsedMilliseconds / duration.inMilliseconds).clamp(
              0.0,
              1.0,
            );
        _applyCameraFlightProgress(progress);
        if (progress < 1) return;
      }
      if (identical(_cameraTimer, timer)) {
        timer.cancel();
        stopwatch.stop();
        _cameraTimer = null;
        if (_canResumeChartRotation()) {
          unawaited(
            _cameraLookAtQueue.then((_) {
              if (_canResumeChartRotation() &&
                  _chartRotationResumeTimer == null) {
                _scheduleChartRotationResume();
              }
            }),
          );
        }
      }
    });
    _cameraTimer = timer;
  }

  Astara3dCameraPose _cameraPoseAtCueStart(Astara3dTimelineCue targetCue) {
    var position = const Astara3dScenePoint(0, 4.8, 13.5);
    var focus = const Astara3dScenePoint(0, 0, 0);
    for (final cue in widget.timeline.cues) {
      if (cue.startMilliseconds >= targetCue.startMilliseconds) break;
      final shot = _cameraShotForCue(cue);
      if (shot == null) continue;

      final flight = _cameraFlightForCue(
        cue,
        shot,
        Astara3dCameraPose(position: position, focus: focus),
      );
      final elapsedMilliseconds =
          targetCue.startMilliseconds - cue.startMilliseconds;
      if (elapsedMilliseconds < cue.durationMilliseconds) {
        if (elapsedMilliseconds <= shot.durationMilliseconds) {
          return flight.poseAtProgress(
            elapsedMilliseconds / shot.durationMilliseconds,
          );
        }
        final restDurationMilliseconds = math.max(
          1,
          cue.durationMilliseconds - shot.durationMilliseconds,
        );
        return flight.restPoseAtProgress(
          (elapsedMilliseconds - shot.durationMilliseconds) /
              restDurationMilliseconds,
        );
      }
      final restPose = flight.restPoseAtProgress(1);
      position = restPose.position;
      focus = restPose.focus;
    }
    return Astara3dCameraPose(position: position, focus: focus);
  }

  void _applyCameraFlightProgress(double progress) {
    final shotFlight = _cameraShotFlight;
    if (shotFlight != null) {
      final pose = shotFlight.poseAtProgress(progress);
      _queueCameraLookAt(_scenePoint(pose.position), _scenePoint(pose.focus));
      return;
    }

    final from = _cameraFrom;
    final control = _cameraControl;
    final to = _cameraTo;
    final focusFrom = _cameraFocusFrom;
    final focusTo = _cameraFocus;
    if (from == null || to == null || focusFrom == null || focusTo == null) {
      return;
    }
    final eased = progress * progress * (3 - 2 * progress);
    final inverse = 1 - eased;
    final position = control == null
        ? from * inverse + to * eased
        : from * (inverse * inverse) +
              control * (2 * inverse * eased) +
              to * (eased * eased);
    final focus = focusFrom * inverse + focusTo * eased;
    _queueCameraLookAt(position, focus);
  }

  Future<void> _syncNodeGlowBillboards(
    ThermionViewer viewer,
    _SceneGraph graph,
    Camera camera,
  ) async {
    final generation = _generation;
    bool isCurrent() =>
        mounted &&
        generation == _generation &&
        identical(viewer, _viewer) &&
        identical(graph, _graph) &&
        identical(camera, _camera) &&
        !graph.isClosing;
    if (!isCurrent()) return;
    final cameraModelMatrix = _chartLocalCameraModel(
      await camera.getModelMatrix(),
    );
    if (!isCurrent()) return;
    for (final entry in graph.nodeGlowsByTargetId.entries) {
      if (!isCurrent()) return;
      final planet = _planetForTarget(entry.key);
      final position = graph.positions[entry.key];
      if (planet == null || position == null) continue;
      await entry.value.setTransform(
        Astara3dNodeGlowGeometry.billboardTransform(
          cameraModelMatrix: cameraModelMatrix,
          position: position,
          depthOffset: _planetRadius(planet) * 0.08,
        ),
      );
    }
    for (final entry in graph.transitNodeGlows.entries) {
      if (!isCurrent()) return;
      final position = graph.positions[_transitTargetId(entry.key)];
      if (position == null) continue;
      await entry.value.setTransform(
        Astara3dNodeGlowGeometry.billboardTransform(
          cameraModelMatrix: cameraModelMatrix,
          position: position,
          depthOffset: _planetRadius(entry.key, transit: true) * 0.08,
        ),
      );
    }
  }

  Matrix4 _planetGlowTransform({
    required Matrix4 cameraModelMatrix,
    required Vector3 position,
    required AstrologyPlanet planet,
    required String targetId,
    bool dasha = false,
  }) {
    final radius = _planetRadius(
      planet,
      transit: targetId.startsWith('transit-'),
    );
    final scale = dasha ? 1.0 : _planetFocusScale(targetId);
    return Astara3dNodeGlowGeometry.planetBillboardTransform(
      cameraModelMatrix: cameraModelMatrix,
      position: position,
      radius: radius,
      scale: scale,
      luminousCore: !dasha && _isLunarNode(planet),
    );
  }

  Future<void> _syncPlanetGlowBillboards(
    ThermionViewer viewer,
    _SceneGraph graph,
    Camera camera,
  ) async {
    final generation = _generation;
    bool isCurrent() =>
        mounted &&
        generation == _generation &&
        identical(viewer, _viewer) &&
        identical(graph, _graph) &&
        identical(camera, _camera) &&
        !graph.isClosing;
    if (!isCurrent()) return;
    await _syncNodeGlowBillboards(viewer, graph, camera);
    if (!isCurrent()) return;
    final cameraModelMatrix = _chartLocalCameraModel(
      await camera.getModelMatrix(),
    );
    if (!isCurrent()) return;
    for (final entry in graph.planetGlowsByTargetId.entries) {
      if (!isCurrent()) return;
      final planet = _planetForTarget(entry.key);
      final position = graph.positions[entry.key];
      if (planet == null || position == null) continue;
      await entry.value.setTransform(
        _planetGlowTransform(
          cameraModelMatrix: cameraModelMatrix,
          position: position,
          planet: planet,
          targetId: entry.key,
        ),
      );
    }
    for (final entry in graph.dashaPlanetGlows.entries) {
      if (!isCurrent()) return;
      final planet = _planetForTarget(entry.key);
      final position = graph.positions[entry.key];
      if (planet == null || position == null) continue;
      await entry.value.setTransform(
        _planetGlowTransform(
          cameraModelMatrix: cameraModelMatrix,
          position: position,
          planet: planet,
          targetId: entry.key,
          dasha: true,
        ),
      );
    }
    for (final entry in graph.transitPlanetGlows.entries) {
      if (!isCurrent()) return;
      final position = graph.positions[_transitTargetId(entry.key)];
      if (position == null) continue;
      await entry.value.setTransform(
        _planetGlowTransform(
          cameraModelMatrix: cameraModelMatrix,
          position: position,
          planet: entry.key,
          targetId: _transitTargetId(entry.key),
        ),
      );
    }
    if (isCurrent()) {
      graph.planetGlowBillboardRotationRadians = _chartRootRotationRadians;
    }
  }

  Future<void> _syncCameraFacingAssets(
    ThermionViewer viewer,
    _SceneGraph graph,
    Camera camera,
  ) async {
    if (!identical(viewer, _viewer) ||
        !identical(graph, _graph) ||
        !identical(camera, _camera)) {
      return;
    }
    final generation = _generation;
    final probe = ++_cameraDistanceProbeRevision;
    final position = await camera.getPosition();
    if (!mounted ||
        generation != _generation ||
        probe != _cameraDistanceProbeRevision ||
        !identical(viewer, _viewer) ||
        !identical(graph, _graph) ||
        !identical(camera, _camera) ||
        graph.isClosing) {
      return;
    }
    final wasVisible = Astara3dSceneFocus.showNatalOrbits(
      planarGuides: true,
      cameraDistance: _cameraDistanceFromCenter,
    );
    final selectedTargetId = widget.isExploring
        ? widget.selectedTargetId
        : null;
    final hasInteriorFocus = _hasInteriorFocusForTarget(selectedTargetId);
    final wasCurvedZodiacWallVisible = Astara3dSceneFocus.showCurvedZodiacWall(
      isExploring: widget.isExploring,
      hasInteriorFocus: hasInteriorFocus,
      cameraDistance: _cameraDistanceFromCenter,
    );
    _cameraDistanceFromCenter = position.length;
    final nowVisible = Astara3dSceneFocus.showNatalOrbits(
      planarGuides: true,
      cameraDistance: _cameraDistanceFromCenter,
    );
    final nowCurvedZodiacWallVisible = Astara3dSceneFocus.showCurvedZodiacWall(
      isExploring: widget.isExploring,
      hasInteriorFocus: hasInteriorFocus,
      cameraDistance: _cameraDistanceFromCenter,
    );
    if (_ready &&
        (wasVisible != nowVisible ||
            wasCurvedZodiacWallVisible != nowCurvedZodiacWallVisible)) {
      unawaited(_syncSceneVisibility(force: true));
    }
    _cancelSignFocusOverlaySync();
    await _syncPlanetGlowBillboards(viewer, graph, camera);
    await _syncPlanetFocusFill(viewer, graph, camera);
  }

  Future<void> _syncPlanetFocusFill(
    ThermionViewer viewer,
    _SceneGraph graph,
    Camera camera,
  ) {
    final revision = ++_planetFocusFillSyncRevision;
    final generation = _generation;
    final targetId = _planetFocusTargetId(graph);
    final sync = _planetFocusFillQueue.then((_) async {
      bool isCurrent() =>
          mounted &&
          generation == _generation &&
          revision == _planetFocusFillSyncRevision &&
          identical(viewer, _viewer) &&
          identical(graph, _graph) &&
          identical(camera, _camera);

      final light = graph.planetFocusFillLight;
      if (!isCurrent() || light == null) return;
      if (targetId == null) {
        if (graph.planetFocusFillEnabled) {
          viewer.app.lightManager.setIntensity(light, 0);
          graph.planetFocusFillEnabled = false;
          graph.planetFocusFillDirection = null;
        }
        return;
      }

      final cameraModelMatrix = await camera.getModelMatrix();
      if (!isCurrent()) return;
      final direction = Vector3(
        -cameraModelMatrix[8],
        -cameraModelMatrix[9],
        -cameraModelMatrix[10],
      );
      final directionLength = direction.length;
      if (!directionLength.isFinite || directionLength < 0.0001) return;
      direction.scale(1 / directionLength);

      final previousDirection = graph.planetFocusFillDirection;
      final shouldUpdateDirection =
          previousDirection == null ||
          (previousDirection - direction).length2 > 0.0001;
      if (shouldUpdateDirection) {
        await viewer.setLightDirection(light, direction);
        if (!isCurrent()) {
          // A stale write may still have reached Filament; force the next
          // current request to restore its direction instead of trusting cache.
          graph.planetFocusFillDirection = null;
          return;
        }
        graph.planetFocusFillDirection = direction;
      }
      if (!graph.planetFocusFillEnabled && isCurrent()) {
        viewer.app.lightManager.setIntensity(
          light,
          _focusedPlanetFillIntensityLux,
        );
        graph.planetFocusFillEnabled = true;
      }
    });
    return _planetFocusFillQueue = sync.catchError((Object error) {
      if (mounted && generation == _generation) _reportError(error);
    });
  }

  String? _planetFocusTargetId(_SceneGraph graph) {
    if (!widget.isActive) return null;
    if (widget.isExploring) {
      final targetId = widget.selectedTargetId;
      if (targetId == null) return null;
      final planet = _planetForTarget(targetId);
      if (planet == null || !graph.positions.containsKey(targetId)) return null;
      if (targetId.startsWith('transit-') &&
          (!widget.showTransits ||
              !_validTransitPositions(
                widget.transitResult,
              ).containsKey(planet))) {
        return null;
      }
      return targetId;
    }

    final cue = _currentCue();
    final cueTargetId = cue?.targetId;
    if (_planetForTarget(cueTargetId) != null &&
        graph.positions.containsKey(cueTargetId)) {
      return cueTargetId;
    }
    if (cue?.kind == Astara3dCueKind.aspect) {
      for (final aspect in widget.chart.aspects) {
        if (aspect.id != cueTargetId) continue;
        final sourceId =
            'planet-${aspect.sourcePlanet.wireValue.toLowerCase()}';
        return graph.positions.containsKey(sourceId) ? sourceId : null;
      }
    }
    return null;
  }

  static Vector2? _projectToViewport(
    Vector3 position, {
    required Matrix4 viewMatrix,
    required Matrix4 projectionMatrix,
    required Viewport viewport,
  }) {
    final clip =
        projectionMatrix *
        viewMatrix *
        Vector4(position.x, position.y, position.z, 1);
    if (!clip.w.isFinite || clip.w <= 0) return null;
    final ndcX = clip.x / clip.w;
    final ndcY = clip.y / clip.w;
    final x = (ndcX + 1) * viewport.width / 2;
    final y = (1 - ndcY) * viewport.height / 2;
    if (!x.isFinite || !y.isFinite) return null;
    return Vector2(x, y);
  }

  List<ThermionAsset?> _nakshatraFocusOverlayAssets(
    _SceneGraph graph,
    int index,
  ) => [
    graph.nakshatraConstellationHighlightHalos[index],
    graph.nakshatraConstellationHighlights[index],
    graph.nakshatraConstellationHighlightPointGlows[index],
  ];

  Future<T> _enqueueNakshatraOverlaySync<T>(Future<T> Function() sync) {
    final queued = _nakshatraOverlaySyncQueue.then((_) => sync());
    _nakshatraOverlaySyncQueue = queued.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );
    return queued;
  }

  Future<void> _setNakshatraFocusOverlayLayerMaskNow({
    required ThermionViewer viewer,
    required _SceneGraph graph,
    required int index,
    required int layerMask,
    required bool Function() isCurrent,
  }) async {
    for (final asset in _nakshatraFocusOverlayAssets(graph, index)) {
      if (!isCurrent() ||
          !identical(viewer, _viewer) ||
          !identical(graph, _graph) ||
          graph.isClosing) {
        return;
      }
      if (asset == null) continue;
      if (graph.nakshatraFocusOverlayLayerMasks[asset] == layerMask) continue;
      await _setAssetLayerMask(viewer, asset, layerMask);
      if (identical(viewer, _viewer) &&
          identical(graph, _graph) &&
          !graph.isClosing) {
        graph.nakshatraFocusOverlayLayerMasks[asset] = layerMask;
      }
      if (!isCurrent()) return;
    }
  }

  Future<void> _setNakshatraFocusOverlayLayerMask({
    required ThermionViewer viewer,
    required _SceneGraph graph,
    required int index,
    required int layerMask,
    required bool Function() isCurrent,
  }) => _enqueueNakshatraOverlaySync(() async {
    await _setNakshatraFocusOverlayLayerMaskNow(
      viewer: viewer,
      graph: graph,
      index: index,
      layerMask: layerMask,
      isCurrent: isCurrent,
    );
  });

  Future<bool> _syncNakshatraFocusPatternTransform(
    ThermionViewer viewer,
    _SceneGraph graph,
    int index, {
    String? focusTargetId,
    required int request,
  }) async {
    if (!identical(viewer, _viewer) || !identical(graph, _graph)) {
      return false;
    }

    final generation = _generation;
    final transformRevision = ++_nakshatraOverlayTransformRevision;
    bool hasCurrentFocus() => focusTargetId == null
        ? _nakshatraIndexForTarget(widget.selectedTargetId) == index
        : widget.selectedTargetId == focusTargetId &&
              _planetNakshatraIndexForTarget(focusTargetId) == index;
    bool isCurrent() =>
        mounted &&
        generation == _generation &&
        request == _visibilityRequestGeneration &&
        transformRevision == _nakshatraOverlayTransformRevision &&
        widget.isExploring &&
        hasCurrentFocus() &&
        identical(viewer, _viewer) &&
        identical(graph, _graph) &&
        !graph.isClosing;

    return _enqueueNakshatraOverlaySync(() async {
      if (!isCurrent()) return false;
      final localFocus = graph.positions[_nakshatraTargetId(index)];
      if (localFocus == null) {
        await _setNakshatraFocusOverlayLayerMaskNow(
          viewer: viewer,
          graph: graph,
          index: index,
          layerMask: 0,
          isCurrent: isCurrent,
        );
        return false;
      }

      final focusPlanet = _planetForTarget(focusTargetId);
      final hasPlanetCoreVariant = graph.nakshatraPlanetCoreVariantIndices
          .contains(index);
      final needsPlanetCoreVariant = focusPlanet != null;
      if (hasPlanetCoreVariant != needsPlanetCoreVariant) {
        final coreAsset = graph.nakshatraConstellationHighlights[index];
        final coreVertexBuffer = coreAsset?.getVertexBuffer();
        if (coreVertexBuffer == null) {
          await _setNakshatraFocusOverlayLayerMaskNow(
            viewer: viewer,
            graph: graph,
            index: index,
            layerMask: 0,
            isCurrent: isCurrent,
          );
          return false;
        }
        final coreGeometry =
            Astara3dNakshatraGeometry.createCameraFacingFocusCore(
              index,
              starRadius: needsPlanetCoreVariant
                  ? Astara3dNakshatraGeometry.planetContextCoreStarRadius
                  : Astara3dNakshatraGeometry.cameraFacingFocusCoreStarRadius,
            );
        await graph.trackResourceOperation(() async {
          if (!isCurrent() || graph.isClosing) return;
          await coreVertexBuffer.setBufferAt(0, coreGeometry.vertices);
        });
        if (identical(viewer, _viewer) &&
            identical(graph, _graph) &&
            !graph.isClosing) {
          if (needsPlanetCoreVariant) {
            graph.nakshatraPlanetCoreVariantIndices.add(index);
          } else {
            graph.nakshatraPlanetCoreVariantIndices.remove(index);
          }
        }
        if (!isCurrent()) return false;
      }

      final longitudeDegrees =
          math.atan2(localFocus.x, -localFocus.z) * 180 / math.pi;
      final center = Astara3dCelestialCamera.pointAtLongitude(
        longitudeDegrees: longitudeDegrees,
        radius: _nakshatraFocusPatternRadius,
        height: Astara3dDemoLayout.nakshatraArtworkHeight,
      );
      final transform = Astara3dSceneFocus.nakshatraFocusTransform(
        center: Vector3(center.x, center.y, center.z),
        longitudeDegrees: longitudeDegrees,
        scale: _nakshatraFocusPatternScale,
      );
      final assets = _nakshatraFocusOverlayAssets(graph, index);
      if (!isCurrent()) return false;
      await Future.wait<void>([
        for (final asset in assets)
          if (asset != null) asset.setTransform(transform),
      ]);
      if (!isCurrent()) return false;
      return isCurrent();
    });
  }

  Future<bool> _prepareNakshatraFocusOverlay(
    ThermionViewer viewer,
    _SceneGraph graph,
    int index, {
    String? focusTargetId,
    required int request,
    required ThermionAsset? highlightAsset,
    required bool Function() isCurrent,
  }) async {
    if (!isCurrent()) return false;
    if (highlightAsset != null) {
      await _setAssetLayerMask(viewer, highlightAsset, 1 << _zodiacLayer.value);
      if (!isCurrent()) return false;
    }
    final placementReady = await _syncNakshatraFocusPatternTransform(
      viewer,
      graph,
      index,
      focusTargetId: focusTargetId,
      request: request,
    );
    if (!placementReady || !isCurrent()) return false;
    return _resetNakshatraFocusReveal(
      viewer: viewer,
      graph: graph,
      index: index,
      isCurrent: isCurrent,
    );
  }

  Future<bool> _resetNakshatraFocusReveal({
    required ThermionViewer viewer,
    required _SceneGraph graph,
    required int index,
    required bool Function() isCurrent,
  }) async {
    _stopNakshatraHaloAnimation();
    final pendingUpload = _nakshatraHaloUpload;
    if (pendingUpload != null) await pendingUpload;
    bool isCurrentGraph() =>
        isCurrent() &&
        identical(viewer, _viewer) &&
        identical(graph, _graph) &&
        !graph.isClosing;
    if (!isCurrentGraph()) {
      return false;
    }
    await _setNakshatraFocusOverlayLayerMask(
      viewer: viewer,
      graph: graph,
      index: index,
      layerMask: 0,
      isCurrent: isCurrentGraph,
    );
    if (!isCurrentGraph()) return false;

    final coreBuffer = graph.nakshatraConstellationHighlightCoreBuffers[index];
    final coreColors = graph.nakshatraConstellationHighlightCoreColors[index];
    final haloBuffer = graph.nakshatraConstellationHighlightHaloBuffers[index];
    final pointGlowBuffer =
        graph.nakshatraConstellationHighlightPointGlowBuffers[index];
    if (coreBuffer == null ||
        coreColors == null ||
        haloBuffer == null ||
        pointGlowBuffer == null) {
      return false;
    }

    await graph.trackResourceOperation(() async {
      if (!isCurrentGraph()) return;
      Astara3dNakshatraGeometry.writeCameraFacingFocusCoreOpacity(
        coreColors,
        0,
      );
      await coreBuffer.setBufferAt(3, coreColors);
      if (!isCurrentGraph()) return;
      await haloBuffer.setBufferAt(
        3,
        Astara3dNakshatraGeometry.constellationCameraFacingFocusHaloColors(
          index,
          0,
          revealOpacity: 0,
        ),
      );
      if (!isCurrentGraph()) return;
      await pointGlowBuffer.setBufferAt(
        3,
        Astara3dNakshatraGeometry.cameraFacingPointGlowColors(
          index,
          0,
          revealOpacity: 0,
        ),
      );
    });
    return isCurrentGraph();
  }

  void _syncCurrentCameraFacingAssets() {
    final viewer = _viewer;
    final graph = _graph;
    final camera = _camera;
    if (viewer == null || camera == null) return;
    final generation = _generation;
    unawaited(
      _syncCameraFacingAssets(viewer, graph, camera).catchError((Object error) {
        if (mounted && generation == _generation) _reportError(error);
      }),
    );
  }

  void _cancelSignFocusOverlaySync() {
    _signFocusOverlayTransformRevision++;
  }

  Future<bool> _syncSignFocusOverlayTransform(
    ThermionViewer viewer,
    _SceneGraph graph,
    Camera camera,
    int signIndex,
  ) {
    if (!identical(viewer, _viewer) ||
        !identical(graph, _graph) ||
        !identical(camera, _camera)) {
      return Future<bool>.value(false);
    }
    final generation = _generation;
    final revision = ++_signFocusOverlayTransformRevision;
    bool isCurrent() =>
        mounted &&
        generation == _generation &&
        revision == _signFocusOverlayTransformRevision &&
        widget.isExploring &&
        widget.chart.mode == AstrologyMode.vedic &&
        _signIndexForTarget(widget.selectedTargetId ?? '') == signIndex &&
        identical(viewer, _viewer) &&
        identical(graph, _graph) &&
        identical(camera, _camera) &&
        !graph.isClosing;

    return _enqueueNakshatraOverlaySync(() async {
      if (!isCurrent()) return false;
      final viewport = _sceneViewport;
      final projectionMatrix = _cameraProjectionMatrix;
      if (viewport == null || projectionMatrix == null) {
        await _setSignFocusBillboardMaskNow(
          viewer,
          graph,
          signIndex,
          0,
          isCurrent: isCurrent,
        );
        return false;
      }
      final cameraModelMatrix = await camera.getModelMatrix();
      if (!isCurrent()) return false;
      final focus = _chartPointToWorld(
        _focusPositionForTarget(_signTargetId(ZodiacSign.values[signIndex])),
      );
      final placement = _cameraComposedSignPlacement(
        signIndex: signIndex,
        focus: focus,
        cameraModelMatrix: cameraModelMatrix,
        projectionMatrix: projectionMatrix,
        viewport: viewport,
        safeRectNormalized: widget.focusSafeRectNormalized,
      );
      if (!isCurrent()) return false;
      if (placement == null) {
        await _setSignFocusBillboardMaskNow(
          viewer,
          graph,
          signIndex,
          0,
          isCurrent: isCurrent,
        );
        return false;
      }

      final anchorViewMatrix = Matrix4.copy(cameraModelMatrix)..invert();
      final localLeaderAnchors = <(double, double)?>[];
      for (final anchor in Astara3dNakshatraGeometry.signFocusLeaderAnchors(
        signIndex,
      )) {
        final worldPoint = _chartPointToWorld(
          Vector3(anchor.position.$1, anchor.position.$2, anchor.position.$3),
        );
        final screenPoint = _projectToViewport(
          worldPoint,
          viewMatrix: anchorViewMatrix,
          projectionMatrix: projectionMatrix,
          viewport: viewport,
        );
        if (screenPoint == null ||
            screenPoint.x < 0 ||
            screenPoint.x >= viewport.width ||
            screenPoint.y < 0 ||
            screenPoint.y >= viewport.height) {
          localLeaderAnchors.add(null);
          continue;
        }
        localLeaderAnchors.add((
          (screenPoint.x - placement.screenCenter.x) /
              (placement.pixelsPerWorldX * placement.diagramSize),
          (placement.screenCenter.y - screenPoint.y) /
              (placement.pixelsPerWorldY * placement.diagramSize),
        ));
      }

      final haloGeometry =
          Astara3dNakshatraGeometry.createSignFocusCameraFacingLeaders(
            signIndex,
            localLeaderAnchors,
            attachAtTop: placement.attachAtTop,
            width: Astara3dNakshatraGeometry.signFocusLeaderCoreWidth * 3,
          );
      final coreGeometry =
          Astara3dNakshatraGeometry.createSignFocusCameraFacingLeaders(
            signIndex,
            localLeaderAnchors,
            attachAtTop: placement.attachAtTop,
            width: Astara3dNakshatraGeometry.signFocusLeaderCoreWidth,
          );
      final haloAsset = graph.signFocusNakshatraLeaderHalos[signIndex];
      final coreAsset = graph.signFocusNakshatraLeaders[signIndex];
      final haloBuffer = haloAsset?.getVertexBuffer();
      final coreBuffer = coreAsset?.getVertexBuffer();
      if (haloAsset == null ||
          coreAsset == null ||
          haloBuffer == null ||
          coreBuffer == null ||
          haloGeometry.vertices.length != haloBuffer.getVertexCount() * 3 ||
          coreGeometry.vertices.length != coreBuffer.getVertexCount() * 3) {
        await _setSignFocusBillboardMaskNow(
          viewer,
          graph,
          signIndex,
          0,
          isCurrent: isCurrent,
        );
        return false;
      }

      final transform = Matrix4.copy(cameraModelMatrix)
        ..scaleByVector3(Vector3.all(placement.diagramSize))
        ..setTranslation(placement.position);
      final assets = _signFocusBillboardAssets(graph, signIndex);
      if (_signFocusTransformChanged(
        graph.signFocusTransforms[signIndex],
        transform.storage,
      )) {
        graph.signFocusTransforms.remove(signIndex);
        await Future.wait<void>([
          for (final asset in assets) asset.setTransform(transform),
        ]);
        graph.signFocusTransforms[signIndex] = List<double>.from(
          transform.storage,
        );
        if (!isCurrent()) return false;
      }

      final cachedHalo = graph.signFocusLeaderVertices[signIndex]?.$1;
      final cachedCore = graph.signFocusLeaderVertices[signIndex]?.$2;
      final updateHalo = _signFocusVerticesChanged(
        cachedHalo,
        haloGeometry.vertices,
      );
      final updateCore = _signFocusVerticesChanged(
        cachedCore,
        coreGeometry.vertices,
      );
      if (updateHalo || updateCore) {
        graph.signFocusLeaderVertices.remove(signIndex);
        await Future.wait<void>([
          if (updateHalo) haloBuffer.setBufferAt(0, haloGeometry.vertices),
          if (updateCore) coreBuffer.setBufferAt(0, coreGeometry.vertices),
        ]);
        final submittedHalo = updateHalo
            ? Float32List.fromList(haloGeometry.vertices)
            : cachedHalo;
        final submittedCore = updateCore
            ? Float32List.fromList(coreGeometry.vertices)
            : cachedCore;
        if (submittedHalo != null && submittedCore != null) {
          graph.signFocusLeaderVertices[signIndex] = (
            submittedHalo,
            submittedCore,
          );
        }
        if (!isCurrent()) return false;
      }
      await _setSignFocusBillboardMaskNow(
        viewer,
        graph,
        signIndex,
        1 << _zodiacLayer.value,
        isCurrent: isCurrent,
      );
      return isCurrent();
    });
  }

  Future<void> _setSignFocusBillboardMaskNow(
    ThermionViewer viewer,
    _SceneGraph graph,
    int signIndex,
    int mask, {
    required bool Function() isCurrent,
  }) async {
    for (final asset in _signFocusBillboardAssets(graph, signIndex)) {
      if (!isCurrent()) return;
      await _setSignFocusBillboardAssetLayerMaskNow(
        viewer,
        graph,
        asset,
        mask,
        isCurrent: isCurrent,
      );
    }
  }

  Future<void> _setSignFocusBillboardAssetLayerMask(
    ThermionViewer viewer,
    _SceneGraph graph,
    ThermionAsset asset,
    int mask, {
    required bool Function() isCurrent,
  }) => _enqueueNakshatraOverlaySync(
    () => _setSignFocusBillboardAssetLayerMaskNow(
      viewer,
      graph,
      asset,
      mask,
      isCurrent: isCurrent,
    ),
  );

  Future<void> _setSignFocusBillboardAssetLayerMaskNow(
    ThermionViewer viewer,
    _SceneGraph graph,
    ThermionAsset asset,
    int mask, {
    required bool Function() isCurrent,
  }) async {
    if (!isCurrent() || graph.signFocusBillboardLayerMasks[asset] == mask) {
      return;
    }
    graph.signFocusBillboardLayerMasks.remove(asset);
    final generation = _generation;
    var submitted = false;
    await graph.trackResourceOperation(() async {
      if (!isCurrent() || graph.isClosing) return;
      await _setAssetLayerMask(viewer, asset, mask);
      submitted = true;
    });
    if (submitted &&
        generation == _generation &&
        identical(viewer, _viewer) &&
        identical(graph, _graph) &&
        !graph.isClosing) {
      graph.signFocusBillboardLayerMasks[asset] = mask;
    } else {
      graph.signFocusBillboardLayerMasks.remove(asset);
    }
  }

  List<ThermionAsset> _signFocusBillboardAssets(
    _SceneGraph graph,
    int signIndex,
  ) => [
    graph.signFocusNakshatraPatterns[signIndex],
    graph.signFocusNakshatraLineHalos[signIndex],
    graph.signFocusNakshatraNodeGlows[signIndex],
    graph.signFocusNakshatraLeaderHalos[signIndex],
    graph.signFocusNakshatraLeaders[signIndex],
  ].whereType<ThermionAsset>().toList(growable: false);

  static bool _signFocusVerticesChanged(
    Float32List? previous,
    Float32List next,
  ) {
    if (previous == null || previous.length != next.length) return true;
    for (var index = 0; index < next.length; index++) {
      if ((previous[index] - next[index]).abs() > 0.001) return true;
    }
    return false;
  }

  static bool _signFocusTransformChanged(
    List<double>? previous,
    List<double> next,
  ) {
    if (previous == null || previous.length != next.length) return true;
    for (var index = 0; index < next.length; index++) {
      if ((previous[index] - next[index]).abs() > 0.0008) return true;
    }
    return false;
  }

  ({
    Vector3 position,
    double diagramSize,
    Vector2 screenCenter,
    double pixelsPerWorldX,
    double pixelsPerWorldY,
    bool attachAtTop,
  })?
  _cameraComposedSignPlacement({
    required int signIndex,
    required Vector3 focus,
    required Matrix4 cameraModelMatrix,
    required Matrix4 projectionMatrix,
    required Viewport viewport,
    required Rect? safeRectNormalized,
  }) {
    if (viewport.width <= 0 || viewport.height <= 0) return null;
    final cameraPosition = cameraModelMatrix.getTranslation();
    final directionToCamera = cameraPosition - focus;
    final cameraDistance = directionToCamera.length;
    if (!cameraDistance.isFinite || cameraDistance <= 0.1) return null;
    directionToCamera.scale(1 / cameraDistance);
    final planeDistance = cameraDistance - math.min(cameraDistance * 0.18, 1.2);
    if (!planeDistance.isFinite || planeDistance <= 0) return null;

    final viewMatrix = Matrix4.copy(cameraModelMatrix)..invert();
    final screenCenter = _projectToViewport(
      focus,
      viewMatrix: viewMatrix,
      projectionMatrix: projectionMatrix,
      viewport: viewport,
    );
    if (screenCenter == null) return null;
    final cameraRight = Vector3(
      cameraModelMatrix[0],
      cameraModelMatrix[1],
      cameraModelMatrix[2],
    )..normalize();
    final cameraUp = Vector3(
      cameraModelMatrix[4],
      cameraModelMatrix[5],
      cameraModelMatrix[6],
    )..normalize();
    final pixelsPerWorldX =
        viewport.width * projectionMatrix[0].abs() / (2 * planeDistance);
    final pixelsPerWorldY =
        viewport.height * projectionMatrix[5].abs() / (2 * planeDistance);
    if (!pixelsPerWorldX.isFinite ||
        !pixelsPerWorldY.isFinite ||
        pixelsPerWorldX <= 0 ||
        pixelsPerWorldY <= 0) {
      return null;
    }

    final safeRect = safeRectNormalized == null
        ? Rect.fromLTRB(
            viewport.width * 0.05,
            viewport.height * 0.08,
            viewport.width * 0.95,
            viewport.height * 0.9,
          )
        : Rect.fromLTRB(
            safeRectNormalized.left * viewport.width,
            safeRectNormalized.top * viewport.height,
            safeRectNormalized.right * viewport.width,
            safeRectNormalized.bottom * viewport.height,
          );
    if (safeRect.width <= 0 || safeRect.height <= 0) return null;

    final anchorScreens = <Vector2>[];
    for (final anchor in Astara3dNakshatraGeometry.signFocusLeaderAnchors(
      signIndex,
    )) {
      final world = _chartPointToWorld(
        Vector3(anchor.position.$1, anchor.position.$2, anchor.position.$3),
      );
      final screen = _projectToViewport(
        world,
        viewMatrix: viewMatrix,
        projectionMatrix: projectionMatrix,
        viewport: viewport,
      );
      if (screen != null &&
          screen.x >= 0 &&
          screen.x < viewport.width &&
          screen.y >= 0 &&
          screen.y < viewport.height) {
        anchorScreens.add(screen);
      }
    }
    final fallbackAnchor = anchorScreens.isNotEmpty
        ? anchorScreens
        : [screenCenter];
    final anchorBounds = Rect.fromLTRB(
      fallbackAnchor.map((point) => point.x).reduce(math.min),
      fallbackAnchor.map((point) => point.y).reduce(math.min),
      fallbackAnchor.map((point) => point.x).reduce(math.max),
      fallbackAnchor.map((point) => point.y).reduce(math.max),
    );
    final anchorCenter = Vector2(
      anchorBounds.center.dx,
      anchorBounds.center.dy,
    );
    final projectedSectorBounds = _projectedSignSectorBounds(
      signIndex: signIndex,
      viewMatrix: viewMatrix,
      projectionMatrix: projectionMatrix,
      viewport: viewport,
    );
    final diagramHalfExtents =
        Astara3dNakshatraGeometry.signFocusBillboardHalfExtents(signIndex);
    final maxScale = math.min(
      safeRect.width *
          _signFocusOverlaySafeWidthFraction /
          (2 * diagramHalfExtents.$1 * pixelsPerWorldX),
      safeRect.height *
          _signFocusOverlaySafeHeightFraction /
          (2 * diagramHalfExtents.$2 * pixelsPerWorldY),
    );
    final minimumCellPixels = math.min(viewport.width, viewport.height) * 0.105;
    final minimumScale =
        minimumCellPixels / math.min(pixelsPerWorldX, pixelsPerWorldY) / 1.2;
    final fallbackMinimumScale = minimumScale * 0.3;
    final planetBounds = _visiblePlanetScreenBounds(
      cameraModelMatrix: cameraModelMatrix,
      viewMatrix: viewMatrix,
      projectionMatrix: projectionMatrix,
      viewport: viewport,
    );
    final gap = math
        .max(math.min(viewport.width, viewport.height) * 0.018, 8)
        .toDouble();
    final planetGap =
        math.min(viewport.width, viewport.height) *
        _signFocusOverlayPlanetGapFraction;
    var diagramSize = maxScale;
    while (diagramSize > 0) {
      final halfWidthPixels =
          diagramHalfExtents.$1 * diagramSize * pixelsPerWorldX;
      final halfHeightPixels =
          diagramHalfExtents.$2 * diagramSize * pixelsPerWorldY;
      final minCenterX = safeRect.left + halfWidthPixels;
      final maxCenterX = safeRect.right - halfWidthPixels;
      final minCenterY = safeRect.top + halfHeightPixels;
      final maxCenterY = safeRect.bottom - halfHeightPixels;
      final candidates = <({Vector2 center, bool attachAtTop})>[];
      if (minCenterX <= maxCenterX && minCenterY <= maxCenterY) {
        final xCandidates = <double>{
          anchorBounds.center.dx,
          safeRect.center.dx,
        }.map((x) => x.clamp(minCenterX, maxCenterX));
        final yCandidates = <double>{
          if (projectedSectorBounds != null)
            projectedSectorBounds.top - gap - halfHeightPixels,
          if (projectedSectorBounds != null)
            projectedSectorBounds.bottom + gap + halfHeightPixels,
          anchorBounds.top - gap - halfHeightPixels,
          anchorBounds.bottom + gap + halfHeightPixels,
          safeRect.center.dy,
        };
        for (final centerX in xCandidates) {
          for (final centerY in yCandidates) {
            if (centerY < minCenterY || centerY > maxCenterY) continue;
            final center = Vector2(centerX, centerY);
            if (candidates.any(
              (candidate) => (candidate.center - center).length2 < 1,
            )) {
              continue;
            }
            candidates.add((
              center: center,
              attachAtTop: centerY < anchorCenter.y,
            ));
          }
        }
      }
      candidates.sort((first, second) {
        if (projectedSectorBounds != null) {
          final firstAbove = first.center.y < projectedSectorBounds.top;
          final secondAbove = second.center.y < projectedSectorBounds.top;
          if (firstAbove != secondAbove) return firstAbove ? -1 : 1;
        }
        final firstDistance = (first.center - anchorCenter).length2;
        final secondDistance = (second.center - anchorCenter).length2;
        return firstDistance.compareTo(secondDistance);
      });
      for (final candidate in candidates) {
        final bounds = Rect.fromLTRB(
          candidate.center.x - halfWidthPixels,
          candidate.center.y - halfHeightPixels,
          candidate.center.x + halfWidthPixels,
          candidate.center.y + halfHeightPixels,
        );
        if (projectedSectorBounds != null &&
            !Astara3dSceneFocus.diagramFitsAboveZodiac(
              diagramBounds: bounds,
              zodiacBounds: projectedSectorBounds,
              gap: gap,
            )) {
          continue;
        }
        final planetClearBounds = bounds.inflate(planetGap);
        final avoidsPlanets = planetBounds.every(
          (planet) => !planetClearBounds.overlaps(planet),
        );
        if (!avoidsPlanets) continue;

        final position =
            cameraPosition -
            directionToCamera * planeDistance +
            cameraRight *
                ((candidate.center.x - screenCenter.x) / pixelsPerWorldX) -
            cameraUp *
                ((candidate.center.y - screenCenter.y) / pixelsPerWorldY);
        return (
          position: position,
          diagramSize: diagramSize,
          screenCenter: candidate.center,
          pixelsPerWorldX: pixelsPerWorldX,
          pixelsPerWorldY: pixelsPerWorldY,
          attachAtTop: candidate.attachAtTop,
        );
      }
      if (diagramSize <= fallbackMinimumScale) break;
      diagramSize = math.max(fallbackMinimumScale, diagramSize * 0.88);
    }
    return null;
  }

  Rect? _projectedSignSectorBounds({
    required int signIndex,
    required Matrix4 viewMatrix,
    required Matrix4 projectionMatrix,
    required Viewport viewport,
  }) {
    final points = <Vector2>[];
    for (final point in Astara3dSceneFocus.zodiacBandOutline(signIndex)) {
      final world = _chartPointToWorld(point);
      final screen = _projectToViewport(
        world,
        viewMatrix: viewMatrix,
        projectionMatrix: projectionMatrix,
        viewport: viewport,
      );
      if (screen != null) points.add(screen);
    }
    if (points.length < 3) return null;
    return Rect.fromLTRB(
      points.map((point) => point.x).reduce(math.min),
      points.map((point) => point.y).reduce(math.min),
      points.map((point) => point.x).reduce(math.max),
      points.map((point) => point.y).reduce(math.max),
    );
  }

  List<Rect> _visiblePlanetScreenBounds({
    required Matrix4 cameraModelMatrix,
    required Matrix4 viewMatrix,
    required Matrix4 projectionMatrix,
    required Viewport viewport,
  }) {
    final cameraRight = Vector3(
      cameraModelMatrix[0],
      cameraModelMatrix[1],
      cameraModelMatrix[2],
    )..normalize();
    final cameraUp = Vector3(
      cameraModelMatrix[4],
      cameraModelMatrix[5],
      cameraModelMatrix[6],
    )..normalize();
    final bounds = <Rect>[];
    final selectedTargetId = widget.selectedTargetId;
    final selectedNatalPlanet =
        widget.isExploring &&
            selectedTargetId != null &&
            _graph.positions.containsKey(selectedTargetId) &&
            widget.chart.bodies.any((body) => body.id == selectedTargetId)
        ? selectedTargetId
        : null;
    final transitPositions = _validTransitPositions(widget.transitResult);
    final transitsVisible =
        widget.isExploring &&
        widget.showTransits &&
        transitPositions.isNotEmpty;
    final selectedTransitPlanet = widget.isExploring
        ? _transitPlanetForTarget(selectedTargetId)
        : null;
    final isTransitFocus =
        selectedTransitPlanet != null &&
        transitsVisible &&
        transitPositions.containsKey(selectedTransitPlanet);
    final cue = widget.isExploring ? null : _currentCue();
    final linkedConjunctions = _visibleConjunctions();
    final linkedNatalTargets = {
      for (final event in linkedConjunctions)
        'planet-${event.natalPlanet.wireValue.toLowerCase()}',
    };
    final linkedTransitPlanets = {
      for (final event in linkedConjunctions) event.transitPlanet,
    };
    final natalLayerVisible =
        Astara3dSceneVisibility.forCue(cue).planets &&
        (!isTransitFocus || linkedNatalTargets.isNotEmpty);
    void addPlanet(
      AstrologyPlanet planet,
      Vector3? localPosition, {
      bool transit = false,
    }) {
      if (localPosition == null) return;
      final center = _chartPointToWorld(localPosition);
      final radius =
          _planetRadius(planet, transit: transit) * _planetGlowRadiusScale;
      final screenCenter = _projectToViewport(
        center,
        viewMatrix: viewMatrix,
        projectionMatrix: projectionMatrix,
        viewport: viewport,
      );
      final screenRight = _projectToViewport(
        center + cameraRight * radius,
        viewMatrix: viewMatrix,
        projectionMatrix: projectionMatrix,
        viewport: viewport,
      );
      final screenUp = _projectToViewport(
        center + cameraUp * radius,
        viewMatrix: viewMatrix,
        projectionMatrix: projectionMatrix,
        viewport: viewport,
      );
      if (screenCenter == null || screenRight == null || screenUp == null) {
        return;
      }
      final radiusX = math.max(
        (screenRight.x - screenCenter.x).abs(),
        (screenUp.x - screenCenter.x).abs(),
      );
      final radiusY = math.max(
        (screenRight.y - screenCenter.y).abs(),
        (screenUp.y - screenCenter.y).abs(),
      );
      bounds.add(
        Rect.fromLTRB(
          screenCenter.x - radiusX,
          screenCenter.y - radiusY,
          screenCenter.x + radiusX,
          screenCenter.y + radiusY,
        ),
      );
    }

    if (natalLayerVisible) {
      for (final body in widget.chart.bodies) {
        if (selectedNatalPlanet != null && body.id != selectedNatalPlanet) {
          continue;
        }
        if (isTransitFocus && !linkedNatalTargets.contains(body.id)) continue;
        addPlanet(body.planet, _graph.positions[body.id]);
      }
    }
    if (transitsVisible && _transitAssetsReady(transitPositions)) {
      for (final entry in transitPositions.entries) {
        if (selectedNatalPlanet != null &&
            !linkedTransitPlanets.contains(entry.key)) {
          continue;
        }
        if (isTransitFocus && entry.key != selectedTransitPlanet) continue;
        addPlanet(
          entry.key,
          _graph.positions[_transitTargetId(entry.key)],
          transit: true,
        );
      }
    }
    return bounds;
  }

  void _queueCameraLookAt(Vector3 position, Vector3 focus) {
    final camera = _camera;
    if (camera == null) return;
    final generation = _generation;
    final revision = ++_cameraLookAtRevision;
    final preferredUp = _cameraPreferredUp.clone();
    _cameraLookAtQueue = _cameraLookAtQueue
        .then((_) async {
          if (generation != _generation ||
              revision != _cameraLookAtRevision ||
              !identical(camera, _camera)) {
            return;
          }
          final toward = position - focus;
          var up = preferredUp;
          if (toward.length2 > 0) {
            final direction = toward.normalized();
            if (direction.dot(up.normalized()).abs() > 0.985) {
              up = direction.z.abs() < 0.985
                  ? Vector3(0, 0, 1)
                  : Vector3(0, 1, 0);
            }
          }
          await camera.lookAt(position, focus: focus, up: up);
          if (revision == _cameraLookAtRevision &&
              generation == _generation &&
              identical(camera, _camera)) {
            final viewer = _viewer;
            if (viewer != null) {
              await _syncCameraFacingAssets(viewer, _graph, camera);
            }
            _visibleCameraPose = Astara3dCameraPose(
              position: _cameraPoint(position),
              focus: _cameraPoint(focus),
            );
          }
        })
        .catchError((Object error) {
          if (mounted && generation == _generation) _reportError(error);
        });
  }

  void _pauseCameraFlight() {
    _stopCameraTimer();
  }

  void _resumeCameraFlight() {
    final camera = _camera;
    final stopwatch = _cameraStopwatch;
    final duration = _cameraFlightDuration;
    if (camera == null ||
        stopwatch == null ||
        duration == null ||
        stopwatch.elapsedMilliseconds >= duration.inMilliseconds) {
      return;
    }
    stopwatch.start();
    _startCameraFlightTicker();
  }

  void _stopCameraTimer() {
    _cameraRequestGeneration++;
    _cameraLookAtRevision++;
    _cameraTimer?.cancel();
    _cameraTimer = null;
    _cameraStopwatch?.stop();
  }

  void _clearCameraShot() {
    _activeCameraShotCue = null;
    _cameraShotFlight = null;
  }

  void _clearCameraShotSeeds() {
    _cameraShotSeeds.clear();
    _lastCameraShotTimelinePositionMilliseconds = null;
  }

  static Vector3 _scenePoint(Astara3dScenePoint point) =>
      Vector3(point.x, point.y, point.z);

  static Astara3dScenePoint _cameraPoint(Vector3 point) =>
      Astara3dScenePoint(point.x, point.y, point.z);

  void _cancelCameraFlight({bool forgetFocus = false}) {
    _stopCameraTimer();
    _clearCameraShot();
    _cameraFlightDuration = null;
    if (forgetFocus) _lastFocusKey = null;
  }

  void _syncHighlight() {
    final previous = _highlightedTarget;
    final next = widget.isExploring
        ? widget.selectedTargetId
        : _currentCue()?.targetId;
    if (previous != next) {
      if (previous != null) {
        final baseColor = _baseColorForTarget(previous);
        _setTargetMaterialColor(
          previous,
          baseColor,
          opacity: _baseOpacityForTarget(previous),
        );
        _setTargetHaloColor(
          previous,
          _baseHaloColorForTarget(previous),
          opacity: _baseHaloOpacityForTarget(previous),
        );
      }
      _highlightedTarget = next;
      if (next != null) {
        const highlightColor = Color(0xff6fe5ff);
        _setTargetMaterialColor(next, highlightColor);
        _setTargetHaloColor(
          next,
          highlightColor,
          opacity: _highlightHaloOpacityForTarget(next),
        );
      }
    }
    _syncAspectLinkAnimation();
  }

  bool _hasInteriorFocusForTarget(String? targetId) {
    if (!widget.isExploring || targetId == null) return false;
    if (_nakshatraIndexForTarget(targetId) != null ||
        _signIndexForTarget(targetId) != null) {
      return true;
    }
    if (_graph.positions.containsKey(targetId) &&
        widget.chart.bodies.any((body) => body.id == targetId)) {
      return true;
    }
    final transitPlanet = _transitPlanetForTarget(targetId);
    return widget.showTransits &&
        transitPlanet != null &&
        _validTransitPositions(widget.transitResult).containsKey(transitPlanet);
  }

  Astara3dTimelineCue? _timelineCueAt(int positionMilliseconds) {
    for (final cue in widget.timeline.cues) {
      final cueEnd = cue.startMilliseconds + cue.durationMilliseconds;
      if (positionMilliseconds >= cue.startMilliseconds &&
          positionMilliseconds < cueEnd) {
        return cue;
      }
    }
    return null;
  }

  double _zodiacSignSectorRevealAt(
    int positionMilliseconds, {
    required bool isExploring,
  }) {
    final cue = _timelineCueAt(positionMilliseconds);
    if (isExploring || cue?.id != 'opening-zodiac') return 1;

    final progress =
        ((positionMilliseconds - cue!.startMilliseconds) /
                cue.durationMilliseconds)
            .clamp(0.0, 1.0);
    final stage = ((progress - 0.26) / (0.62 - 0.26)).clamp(0.0, 1.0);
    return stage * stage * (3 - 2 * stage);
  }

  int? _zodiacSectorIndexForTarget(String? targetId, _SceneGraph graph) {
    if (targetId == null) return null;
    if (targetId == 'ascendant') {
      final ascendantSign = widget.chart.ascendantSign;
      if (ascendantSign == null ||
          ascendantSign == ZodiacSign.unknown ||
          ascendantSign.index >= _zodiacSignColors.length) {
        return null;
      }
      return ascendantSign.index;
    }
    for (final sign in ZodiacSign.values.take(12)) {
      if (_signTargetId(sign) == targetId) return sign.index;
    }
    if (targetId.startsWith('aspect-')) {
      for (final aspect in widget.chart.aspects) {
        if (aspect.id != targetId) continue;
        return _zodiacSectorIndexForPosition(
          graph.positions['house-${aspect.targetHouseNumber}'],
        );
      }
      return null;
    }
    if (!targetId.startsWith('planet-') &&
        !targetId.startsWith('transit-') &&
        !targetId.startsWith('house-')) {
      return null;
    }
    return _zodiacSectorIndexForPosition(graph.positions[targetId]);
  }

  static int? _zodiacSectorIndexForPosition(Vector3? position) {
    if (position == null || position.x.abs() + position.z.abs() < 0.0001) {
      return null;
    }
    var longitude = math.atan2(position.x, -position.z) * 180 / math.pi;
    if (longitude < 0) longitude += 360;
    return (longitude / 30).floor();
  }

  void _setTargetMaterialColor(String id, Color color, {double opacity = 1}) {
    // Planet models carry their source albedo; the separate glow supplies
    // focus emphasis without recoloring or losing the original surface.
    if (id.startsWith('planet-') || id.startsWith('transit-')) return;
    final generation = _generation;
    if (id.startsWith('sign-')) {
      final signName = id.substring('sign-'.length);
      _graph.filmRevealAlphas.remove('glyph-$signName');
    }
    final material = _graph.targetMaterials[id];
    if (material == null) return;
    unawaited(
      material
          .setParameterFloat4(
            'baseColorFactor',
            color.r,
            color.g,
            color.b,
            opacity,
          )
          .catchError((Object error) {
            if (mounted && generation == _generation) _reportError(error);
          }),
    );
  }

  void _setTargetHaloColor(String id, Color color, {required double opacity}) {
    final generation = _generation;
    if (id.startsWith('sign-')) {
      final signName = id.substring('sign-'.length);
      _graph.filmRevealAlphas.remove('glyph-halo-$signName');
    }
    final material = _graph.targetHaloMaterials[id];
    if (material == null) return;
    unawaited(
      material
          .setParameterFloat4(
            'baseColorFactor',
            color.r,
            color.g,
            color.b,
            opacity,
          )
          .catchError((Object error) {
            if (mounted && generation == _generation) _reportError(error);
          }),
    );
  }

  double _baseOpacityForTarget(String id) =>
      id.startsWith('aspect-') ? 0.84 : 1;

  double _baseHaloOpacityForTarget(String id) => id.startsWith('aspect-')
      ? 0.14
      : id.startsWith('sign-')
      ? _zodiacGlyphHaloOpacity
      : 0.12;

  double _highlightHaloOpacityForTarget(String id) =>
      id.startsWith('aspect-') || id.startsWith('sign-') ? 0.22 : 0.12;

  Color _baseHaloColorForTarget(String id) =>
      id.startsWith('sign-') ? _zodiacGlyphHaloColor : _baseColorForTarget(id);

  Color _baseColorForTarget(String id) {
    if (id.startsWith('transit-')) return _transitPlanetColor;
    if (id.startsWith('planet-')) {
      final planet = AstrologyPlanet.values.firstWhere(
        (value) => 'planet-${value.wireValue.toLowerCase()}' == id,
        orElse: () => AstrologyPlanet.unknown,
      );
      return _planetColor(planet);
    }
    if (id.startsWith('house-')) return const Color(0xffd3b477);
    if (id.startsWith('aspect-')) return const Color(0xffa88df4);
    if (id.startsWith('sign-')) return _zodiacGlyphColor;
    return const Color(0xfff1d18b);
  }

  void _reportError(Object error) {
    if (_reportedError || !mounted) return;
    _reportedError = true;
    widget.onError(error);
  }

  List<Astara3dConjunction> _visibleConjunctions() {
    if (!widget.isExploring || !widget.showTransits) return const [];
    return Astara3dLayers.resolve(
      chart: widget.chart,
      transits: widget.transitResult,
      at:
          widget.dashaReferenceDay ??
          widget.transitResult?.evaluatedAtUtc ??
          DateTime.now().toUtc(),
      selectedTargetId: widget.selectedTargetId,
    ).visibleConjunctions;
  }

  static Map<AstrologyPlanet, double> _validTransitPositions(
    PlanetTransitResult? result,
  ) {
    if (result?.status != PlanetTransitResultStatus.approximate) {
      return const {};
    }
    final positions = <AstrologyPlanet, double>{};
    for (final position in result!.positions) {
      final longitude = position.longitudeDegrees;
      if (!_transitPlanets.contains(position.planet) ||
          !longitude.isFinite ||
          longitude < 0 ||
          longitude >= 360) {
        continue;
      }
      positions.putIfAbsent(position.planet, () => longitude);
    }
    return positions;
  }

  static Vector3 _transitPoint(
    AstrologyPlanet planet,
    double longitudeDegrees,
  ) => Astara3dDemoLayout.planetPosition(
    planet: planet,
    longitudeDegrees: longitudeDegrees,
    layer: Astara3dDemoLayer.transit,
  );

  static Matrix4 _transitBodyTransform(
    AstrologyPlanet planet,
    Vector3 position,
  ) {
    final path = planet == AstrologyPlanet.sun
        ? 'assets/astara_3d/sun-hero.glb'
        : Astara3dAssetFit.planetModelPath(planet);
    if (path == null) {
      return _planetTransform(position, _planetRadius(planet, transit: true));
    }
    return Astara3dAssetFit.transformForGltf(
      filename: path.split('/').last,
      position: position,
      radius: _planetRadius(planet, transit: true),
    );
  }

  static Matrix4 _planetAxialSpinTransform(
    Vector3 position,
    Matrix4 baseTransform,
    Vector3 localPole,
    Quaternion poleAlignment,
    double angle,
    double scale,
  ) {
    // Match demo_3d: align the imported pole to chart-up, then spin on that pole.
    // Orbit around the visual center while preserving each loaded asset's fit.
    final aroundCenter = Matrix4.identity()..setTranslation(position);
    aroundCenter.multiply(
      Matrix4.compose(
        Vector3.zero(),
        poleAlignment * Quaternion.axisAngle(localPole, angle),
        Vector3.all(scale),
      ),
    );
    aroundCenter.multiply(
      Matrix4.identity()
        ..setTranslation(Vector3(-position.x, -position.y, -position.z)),
    );
    aroundCenter.multiply(baseTransform);
    return aroundCenter;
  }

  static Vector3 _planetAxialSpinPole(AstrologyPlanet planet) {
    final pole = switch (planet) {
      AstrologyPlanet.sun ||
      AstrologyPlanet.moon ||
      AstrologyPlanet.venus ||
      AstrologyPlanet.mars => Vector3(0, -1, 0),
      AstrologyPlanet.mercury ||
      AstrologyPlanet.jupiter => Vector3(0.41574, -0.88192, 0.22221),
      // Saturn has no UV pole on the round body candidate; demo_3d falls back
      // to ORBITAL_PLANE_NORMAL before aligning it with the chart plane.
      AstrologyPlanet.saturn => Vector3(0, 0, 1),
      _ => Vector3(0, 1, 0),
    };
    return pole..normalize();
  }

  static Quaternion _planetAxialSpinAlignment(AstrologyPlanet planet) =>
      Quaternion.fromTwoVectors(_planetAxialSpinPole(planet), Vector3(0, 1, 0));

  static double _planetAxialSpinAngle(
    AstrologyPlanet planet,
    double elapsedSeconds,
  ) {
    final direction = switch (planet) {
      AstrologyPlanet.venus => -1.0,
      AstrologyPlanet.sun ||
      AstrologyPlanet.moon ||
      AstrologyPlanet.mercury ||
      AstrologyPlanet.mars ||
      AstrologyPlanet.jupiter ||
      AstrologyPlanet.saturn ||
      AstrologyPlanet.rahu ||
      AstrologyPlanet.ketu => 1.0,
      _ => 0.0,
    };
    final phase =
        (elapsedSeconds % _planetAxialSpinPeriodSeconds) /
        _planetAxialSpinPeriodSeconds;
    return direction * math.pi * 2 * phase;
  }

  static bool _supportsPlanetAxialSpin(AstrologyPlanet planet) =>
      planet == AstrologyPlanet.sun ||
      planet == AstrologyPlanet.moon ||
      planet == AstrologyPlanet.mercury ||
      planet == AstrologyPlanet.venus ||
      planet == AstrologyPlanet.mars ||
      planet == AstrologyPlanet.jupiter ||
      planet == AstrologyPlanet.saturn ||
      planet == AstrologyPlanet.rahu ||
      planet == AstrologyPlanet.ketu;

  static String _transitTargetId(AstrologyPlanet planet) =>
      'transit-${planet.wireValue.toLowerCase()}';

  static String _nakshatraTargetId(int index) => 'nakshatra-$index';

  static int? _nakshatraIndexForTarget(String? targetId) {
    if (targetId == null || !targetId.startsWith('nakshatra-')) return null;
    final index = int.tryParse(targetId.substring('nakshatra-'.length));
    return index != null && index >= 0 && index < _nakshatraCount
        ? index
        : null;
  }

  int? _planetNakshatraIndexForTarget(String? targetId) {
    if (widget.chart.mode != AstrologyMode.vedic) return null;
    final transitPlanet = _transitPlanetForTarget(targetId);
    if (transitPlanet != null) {
      return _nakshatraIndexForLongitude(
        _validTransitPositions(widget.transitResult)[transitPlanet],
      );
    }

    final planet = _planetForTarget(targetId);
    if (planet == null) return null;
    for (final body in widget.chart.bodies) {
      if (body.id != targetId) continue;
      final degree = Astara3dCoordinates.parseDegree(body.degree);
      if (body.sign != null && body.sign!.index < 12 && degree != null) {
        return _nakshatraIndexForLongitude(body.sign!.index * 30 + degree);
      }
      return _nakshatraIndexForName(body.lunarMansion);
    }
    return null;
  }

  int? _selectedNakshatraIndexForTarget(String? targetId) =>
      _nakshatraIndexForTarget(targetId) ??
      _planetNakshatraIndexForTarget(targetId);

  static int? _nakshatraIndexForLongitude(double? longitude) =>
      Astara3dNakshatraConstellations.indexForLongitude(longitude);

  static int? _nakshatraIndexForName(String? name) {
    if (name == null) return null;
    var normalized = name.toLowerCase().replaceAll(RegExp('[^a-z]'), '');
    if (normalized.endsWith('nakshatra')) {
      normalized = normalized.substring(
        0,
        normalized.length - 'nakshatra'.length,
      );
    }
    for (var index = 0; index < _nakshatraCount; index++) {
      final canonical = Astara3dNakshatraGeometry.nameForIndex(
        index,
      ).toLowerCase().replaceAll(RegExp('[^a-z]'), '');
      if (canonical == normalized) return index;
    }
    return null;
  }

  static AstrologyPlanet? _transitPlanetForTarget(String? targetId) {
    if (targetId == null) return null;
    for (final planet in _transitPlanets) {
      if (_transitTargetId(planet) == targetId) return planet;
    }
    return null;
  }

  static AstrologyPlanet? _planetForTarget(String? targetId) {
    if (targetId == null) return null;
    if (targetId.startsWith('transit-')) {
      return _transitPlanetForTarget(targetId);
    }
    if (!targetId.startsWith('planet-')) return null;
    for (final planet in AstrologyPlanet.values) {
      if ('planet-${planet.wireValue.toLowerCase()}' == targetId) {
        return planet;
      }
    }
    return null;
  }

  static const _transitPlanetColor = Color(0xff32c4ed);
  static String _signTargetId(ZodiacSign sign) =>
      'sign-${sign.name.toLowerCase()}';

  static Geometry _chartStarpointGeometry() {
    const innerRadius = 0.16;
    final vertices = <double>[0, 0, 0];
    for (var vertex = 0; vertex < 8; vertex++) {
      final angle = vertex * math.pi / 4;
      final radius = vertex.isEven ? 1.0 : innerRadius;
      vertices.addAll([math.cos(angle) * radius, 0, math.sin(angle) * radius]);
    }
    final indices = <int>[];
    for (var vertex = 0; vertex < 8; vertex++) {
      indices.addAll([0, (vertex + 1) % 8 + 1, vertex + 1]);
    }
    return Geometry(Float32List.fromList(vertices), indices);
  }

  /// Keeps a flat chart hit strip above any planet sphere it intersects.
  /// The dimensions and clearance are Filament world units; X/Z stay fixed.
  static double _safeChartPickHeight({
    required Vector3 position,
    required double angle,
    required double radialHalfWidth,
    required double tangentialHalfWidth,
    required List<({Vector3 center, double radius})> occluders,
  }) {
    final radialX = math.sin(angle);
    final radialZ = -math.cos(angle);
    final tangentX = math.cos(angle);
    final tangentZ = math.sin(angle);
    var height = position.y;

    for (final occluder in occluders) {
      final deltaX = occluder.center.x - position.x;
      final deltaZ = occluder.center.z - position.z;
      final radialOffset = deltaX * radialX + deltaZ * radialZ;
      final tangentOffset = deltaX * tangentX + deltaZ * tangentZ;
      final nearestRadialOffset = radialOffset
          .clamp(-radialHalfWidth, radialHalfWidth)
          .toDouble();
      final nearestTangentOffset = tangentOffset
          .clamp(-tangentialHalfWidth, tangentialHalfWidth)
          .toDouble();
      final nearestX =
          deltaX -
          (radialX * nearestRadialOffset + tangentX * nearestTangentOffset);
      final nearestZ =
          deltaZ -
          (radialZ * nearestRadialOffset + tangentZ * nearestTangentOffset);
      final distanceSquared = nearestX * nearestX + nearestZ * nearestZ;
      final radiusSquared = occluder.radius * occluder.radius;
      if (distanceSquared >= radiusSquared) continue;

      final sphereTop =
          occluder.center.y + math.sqrt(radiusSquared - distanceSquared);
      height = math.max(height, sphereTop + 0.05);
    }
    return height;
  }

  /// Builds a flat, targetable radial strip in the chart's native world units.
  static Geometry _createRadialPickSurface({
    required Vector3 center,
    required double angle,
    required double radialHalfWidth,
    required double tangentialHalfWidth,
    required double height,
  }) {
    final radialX = math.sin(angle);
    final radialZ = -math.cos(angle);
    final tangentX = math.cos(angle);
    final tangentZ = math.sin(angle);
    final vertices = <double>[];

    for (final (radial, tangent) in const [
      (-1.0, -1.0),
      (1.0, -1.0),
      (1.0, 1.0),
      (-1.0, 1.0),
    ]) {
      vertices.addAll([
        center.x +
            radialX * radial * radialHalfWidth +
            tangentX * tangent * tangentialHalfWidth,
        height,
        center.z +
            radialZ * radial * radialHalfWidth +
            tangentZ * tangent * tangentialHalfWidth,
      ]);
    }
    return Geometry(Float32List.fromList(vertices), const [0, 1, 2, 0, 2, 3]);
  }

  /// Builds a curved, static-bounds aspect ribbon with a soft reveal.
  /// Its COLOR stream uses attribute 3 (position, UV0, UV1, COLOR).
  static Geometry _lineRibbonGeometry(
    Vector3 start,
    Vector3 control,
    Vector3 end,
    double width, {
    required Float32List colors,
  }) {
    final halfWidth = width / 2;
    final vertices = Float32List((_aspectLinkRevealSegments + 1) * 6);
    final indices = <int>[];

    for (var segment = 0; segment <= _aspectLinkRevealSegments; segment++) {
      final progress = segment / _aspectLinkRevealSegments;
      final point = _aspectQuadraticPoint(start, control, end, progress);
      final tangentStart = _aspectQuadraticPoint(
        start,
        control,
        end,
        math.max(0, progress - 1 / _aspectLinkRevealSegments),
      );
      final tangentEnd = _aspectQuadraticPoint(
        start,
        control,
        end,
        math.min(1, progress + 1 / _aspectLinkRevealSegments),
      );
      final tangentX = tangentEnd.x - tangentStart.x;
      final tangentZ = tangentEnd.z - tangentStart.z;
      final tangentLength = math.sqrt(
        tangentX * tangentX + tangentZ * tangentZ,
      );
      final sideX = tangentLength > 0.0001 ? -tangentZ / tangentLength : 1.0;
      final sideZ = tangentLength > 0.0001 ? tangentX / tangentLength : 0.0;
      final offset = segment * 6;
      vertices[offset] = point.x + sideX * halfWidth;
      vertices[offset + 1] = point.y;
      vertices[offset + 2] = point.z + sideZ * halfWidth;
      vertices[offset + 3] = point.x - sideX * halfWidth;
      vertices[offset + 4] = point.y;
      vertices[offset + 5] = point.z - sideZ * halfWidth;
      if (segment == _aspectLinkRevealSegments) continue;
      final startVertex = segment * 2;
      final endVertex = startVertex + 2;
      indices.addAll([
        startVertex,
        endVertex,
        endVertex + 1,
        startVertex,
        endVertex + 1,
        startVertex + 1,
      ]);
    }

    return Geometry(vertices, indices, colors: colors);
  }

  /// Native Filament units form the shallow raised arc and duplicate lanes.
  static Vector3 _aspectCurveControlPoint(
    Vector3 start,
    Vector3 end, {
    required int lane,
  }) {
    final dx = end.x - start.x;
    final dz = end.z - start.z;
    final chordLength = math.sqrt(dx * dx + dz * dz);
    final sideX = chordLength > 0.0001 ? -dz / chordLength : 1.0;
    final sideZ = chordLength > 0.0001 ? dx / chordLength : 0.0;
    final laneNumber = (lane + 1) ~/ 2;
    final laneOffset = lane == 0
        ? 0.0
        : laneNumber * _aspectLinkLaneSpacing * (lane.isOdd ? 1 : -1);
    final lift = math.max(
      _aspectLinkArcMinimumLift,
      math.min(
        chordLength * _aspectLinkArcLiftPerWorldUnit,
        _aspectLinkArcMaximumLift,
      ),
    );
    return Vector3(
      (start.x + end.x) * 0.5 + sideX * laneOffset,
      (start.y + end.y) * 0.5 + lift + laneNumber * 0.025,
      (start.z + end.z) * 0.5 + sideZ * laneOffset,
    );
  }

  static Vector3 _aspectQuadraticPoint(
    Vector3 start,
    Vector3 control,
    Vector3 end,
    double progress,
  ) {
    final inverse = 1 - progress;
    return Vector3(
      inverse * inverse * start.x +
          2 * inverse * progress * control.x +
          progress * progress * end.x,
      inverse * inverse * start.y +
          2 * inverse * progress * control.y +
          progress * progress * end.y,
      inverse * inverse * start.z +
          2 * inverse * progress * control.z +
          progress * progress * end.z,
    );
  }

  static double _aspectRainbowPhase(String targetId) {
    var seed = 17;
    for (final codeUnit in targetId.codeUnits) {
      seed = (seed * 31 + codeUnit) & 0x7fffffff;
    }
    return seed % 1000 / 1000.0;
  }

  static Color _aspectSpectrumColor(
    double progress, {
    required double spectrumOffset,
  }) {
    final wrappedProgress = (progress + spectrumOffset) % 1.0;
    final palettePosition =
        wrappedProgress * (_aspectLinkRainbowColors.length - 1);
    final paletteIndex = palettePosition.floor();
    return Color.lerp(
      _aspectLinkRainbowColors[paletteIndex],
      _aspectLinkRainbowColors[paletteIndex + 1],
      palettePosition - paletteIndex,
    )!;
  }

  static Float32List _aspectLineVertexColors(
    double reveal, {
    required double spectrumOffset,
  }) {
    final colors = Float32List((_aspectLinkRevealSegments + 1) * 2 * 4);
    _writeAspectLineVertexColors(
      colors,
      reveal,
      spectrumOffset: spectrumOffset,
    );
    return colors;
  }

  static void _writeAspectLineVertexColors(
    Float32List colors,
    double reveal, {
    required double spectrumOffset,
  }) {
    final normalizedReveal = reveal.clamp(0.0, 1.0);
    for (var segment = 0; segment <= _aspectLinkRevealSegments; segment++) {
      final vertexProgress = segment / _aspectLinkRevealSegments;
      final alpha = normalizedReveal >= 1
          ? 1.0
          : _smoothReveal(
              (normalizedReveal - vertexProgress) / _aspectLinkRevealSoftEdge,
            );
      final color = _aspectSpectrumColor(
        vertexProgress,
        spectrumOffset: spectrumOffset,
      );
      for (var side = 0; side < 2; side++) {
        final offset = (segment * 2 + side) * 4;
        colors[offset] = color.r;
        colors[offset + 1] = color.g;
        colors[offset + 2] = color.b;
        colors[offset + 3] = alpha;
      }
    }
  }

  static Matrix4 _planetTransform(Vector3 position, double scale) =>
      Matrix4.diagonal3Values(scale, scale, scale)..setTranslation(position);

  double _planetFocusScale(String targetId) =>
      widget.isExploring && widget.selectedTargetId == targetId
      ? Astara3dDemoLayout.selectedPlanetScale
      : 1;

  static double _planetRadius(AstrologyPlanet planet, {bool transit = false}) =>
      Astara3dDemoLayout.bodyRadius(
        planet,
        transit ? Astara3dDemoLayer.transit : Astara3dDemoLayer.natal,
      );

  static bool _isLunarNode(AstrologyPlanet planet) =>
      planet == AstrologyPlanet.rahu || planet == AstrologyPlanet.ketu;

  static Color _planetSurfaceTint(AstrologyPlanet planet) => switch (planet) {
    AstrologyPlanet.rahu => const Color(0xffe4d2fa),
    AstrologyPlanet.ketu => const Color(0xffd5e6ff),
    _ => Colors.white,
  };

  static Color _nodeGlowColor(AstrologyPlanet planet) => switch (planet) {
    AstrologyPlanet.rahu => const Color(0xffd7d9e6),
    AstrologyPlanet.ketu => const Color(0xffead6b7),
    _ => Colors.white,
  };

  static Color _planetColor(AstrologyPlanet planet) => switch (planet) {
    AstrologyPlanet.mercury => const Color(0xff9eb2c6),
    AstrologyPlanet.venus => const Color(0xffffc38e),
    AstrologyPlanet.mars => const Color(0xffe97961),
    AstrologyPlanet.jupiter => const Color(0xffe9b97f),
    AstrologyPlanet.saturn => const Color(0xffe4d0a3),
    AstrologyPlanet.rahu => const Color(0xff7563b6),
    AstrologyPlanet.ketu => const Color(0xffaa88d9),
    AstrologyPlanet.uranus => const Color(0xff75d8d3),
    AstrologyPlanet.neptune => const Color(0xff6ba8ee),
    AstrologyPlanet.pluto => const Color(0xffbd8274),
    _ => const Color(0xffe8eef9),
  };

  static Color _planetGlowColor(AstrologyPlanet planet) {
    if (_isLunarNode(planet)) return _nodeGlowColor(planet);
    return switch (planet) {
      AstrologyPlanet.sun => const Color(0xffffcf7b),
      AstrologyPlanet.moon => const Color(0xffc8e0ff),
      _ => _planetColor(planet),
    };
  }

  static double _planetGlowBaseOpacity(AstrologyPlanet planet) {
    if (_isLunarNode(planet)) return 0.16;
    return planet == AstrologyPlanet.sun ? 0.24 : 0.26;
  }

  static double _planetGlowPhase(AstrologyPlanet planet, String targetId) {
    var seed = planet.index + 1;
    for (final codeUnit in targetId.codeUnits) {
      seed = (seed * 31 + codeUnit) & 0x7fffffff;
    }
    return seed % 1000 / 1000 * math.pi * 2;
  }
}

class _SceneGraph {
  ThermionEntity? chartRoot;
  ThermionEntity? planetFocusFillLight;
  bool planetFocusFillEnabled = false;
  Vector3? planetFocusFillDirection;
  final targets = <ThermionEntity, String>{};
  final positions = <String, Vector3>{};
  ThermionAsset? zodiacHouseGuides;
  ThermionAsset? zodiacPlanarDial;
  ThermionAsset? zodiacSectorFill;
  final zodiacFlatSectors = <ThermionAsset>[];
  final zodiacFlatSignatures = <ThermionAsset>[];
  ThermionAsset? nakshatraPlanarDial;
  final interiorZodiacGlyphs = <int, ThermionAsset>{};
  final importedInteriorZodiacGlyphs = <int, ThermionEntity>{};
  bool? planarDialsVisible;
  bool? planarBandsVisible;
  bool? zodiacDiskVisible;
  ThermionAsset? transitOrbit;
  ThermionAsset? conjunctionLinks;
  VertexBuffer? conjunctionLinkBuffer;
  final filmOrreryRings = <ThermionAsset>[];
  final filmOrreryNodes = <ThermionAsset>[];
  final filmOrreryNodeColorBuffers = <VertexBuffer?>[];
  ThermionAsset? filmSpiral;
  ThermionAsset? filmSpiralHalo;
  final filmSpiralConnectors = <ThermionAsset>[];
  final filmSpiralGlyphs = <({ThermionAsset asset, Matrix4 baseTransform})>[];
  ThermionAsset? filmConstellationNodes;
  ThermionAsset? filmConstellationRingLinks;
  ThermionAsset? filmConstellationRingLinkHalos;
  ThermionAsset? filmConstellationPlanetConnectors;
  ThermionAsset? filmConstellationPlanetConnectorHalos;
  VertexBuffer? filmConstellationNodeColorBuffer;
  VertexBuffer? filmConstellationRingLinkColorBuffer;
  VertexBuffer? filmConstellationRingLinkHaloColorBuffer;
  VertexBuffer? filmConstellationPlanetConnectorColorBuffer;
  VertexBuffer? filmConstellationPlanetConnectorHaloColorBuffer;
  final filmConstellationConnections = <Astara3dFilmConstellationConnection>[];
  String? filmWheelPoseKey;
  final zodiacSignSectorMaterials = <int, MaterialInstance>{};
  MaterialInstance? zodiacWheelMaterial;
  final nodeGlowsByTargetId = <String, ThermionAsset>{};
  final nodeAccretionRingAssetsByTargetId = <String, List<ThermionAsset>>{};
  final nodeAccretionRingPulsesByTargetId =
      <String, List<_NodeAccretionRingPulse>>{};
  final planetGlowsByTargetId = <String, ThermionAsset>{};
  final dashaPlanetGlows = <String, ThermionAsset>{};
  final planetGlowPulses = <String, _PlanetGlowPulse>{};
  final planetSpinAssets =
      <
        String,
        ({
          AstrologyPlanet planet,
          ThermionAsset asset,
          Matrix4 baseTransform,
          Vector3 localPole,
          Quaternion poleAlignment,
        })
      >{};
  final planetSpinAnglesRadians = <String, double>{};
  final planetSpinScales = <String, double>{};
  final aspectLineEndpoints =
      <String, ({Vector3 start, Vector3 control, Vector3 end})>{};
  final aspectCoreBuffers = <String, VertexBuffer>{};
  final aspectHaloBuffers = <String, VertexBuffer>{};
  final aspectCoreColorBuffers = <String, Float32List>{};
  final aspectHaloColorBuffers = <String, Float32List>{};
  final aspectRainbowOffsets = <String, double>{};
  final aspectCoreRevealProgress = <String, double>{};
  final aspectHaloRevealProgress = <String, double>{};
  ThermionAsset? aspectPulseBead;
  MaterialInstance? aspectPulseBeadMaterial;
  Color? aspectPulseLastColor;
  double? aspectPulseLastOpacity;
  final transitAssets = <AstrologyPlanet, ThermionAsset>{};
  final transitNodeGlows = <AstrologyPlanet, ThermionAsset>{};
  final transitPlanetGlows = <AstrologyPlanet, ThermionAsset>{};
  final transitIndicators = <AstrologyPlanet, ThermionAsset>{};
  final saturnRingEntitiesByTargetId = <String, List<ThermionEntity>>{};
  final failedTransitAssets = <AstrologyPlanet>{};
  final nakshatraConstellationMap = <ThermionAsset>[];
  final natalNakshatraIndices = <int>{};
  final signFocusNakshatraPatterns = <int, ThermionAsset>{};
  final signFocusNakshatraPatternColorBuffers = <int, VertexBuffer>{};
  final signFocusNakshatraPatternColors = <int, Float32List>{};
  final signFocusNakshatraRangeMarkers = <int, ThermionAsset>{};
  final signFocusNakshatraLineHalos = <int, ThermionAsset>{};
  final signFocusNakshatraNodeGlows = <int, ThermionAsset>{};
  final signFocusNakshatraNodeGlowColorBuffers = <int, VertexBuffer>{};
  final signFocusNakshatraNodeGlowColors = <int, Float32List>{};
  final signFocusNakshatraLeaderHalos = <int, ThermionAsset>{};
  final signFocusNakshatraLeaders = <int, ThermionAsset>{};
  final signFocusBillboardLayerMasks = HashMap<ThermionAsset, int>.identity();
  final signFocusTransforms = <int, List<double>>{};
  final signFocusLeaderVertices = <int, (Float32List halo, Float32List core)>{};
  ThermionAsset? nakshatraOverviewPulseHalo;
  VertexBuffer? nakshatraOverviewPulseHaloBuffer;
  Float32List? nakshatraOverviewPulseHaloColors;
  MaterialInstance? nakshatraConstellationHaloMaterial;
  double? nakshatraOverviewHaloAlpha;
  double? planetGlowBillboardRotationRadians;
  MaterialInstance? nakshatraConstellationNodeMaterial;
  MaterialInstance? nakshatraConstellationLineMaterial;
  MaterialInstance? nakshatraFocusCoreMaterial;
  MaterialInstance? nakshatraFocusHaloMaterial;
  MaterialInstance? nakshatraFocusVignetteMaterial;
  MaterialInstance? nakshatraFocusPointGlowMaterial;

  /// Null marks an interrupted style update so the next sync reapplies all factors.
  bool? nakshatraPlanetContextStyle;
  VertexBuffer? nakshatraOverviewNodeGlowBuffer;
  Float32List? nakshatraOverviewNodeGlowColors;
  VertexBuffer? zodiacSignatureStarBuffer;
  Float32List? zodiacSignatureStarColors;
  final nakshatraHighlights = <int, ThermionAsset>{};
  final nakshatraConstellationHighlights = <int, ThermionAsset>{};
  final nakshatraConstellationHighlightVignettes = <int, ThermionAsset>{};
  final nakshatraConstellationHighlightHalos = <int, ThermionAsset>{};
  final nakshatraConstellationHighlightPointGlows = <int, ThermionAsset>{};
  final nakshatraConstellationHighlightCoreBuffers = <int, VertexBuffer>{};
  final nakshatraConstellationHighlightCoreColors = <int, Float32List>{};
  final nakshatraConstellationHighlightHaloBuffers = <int, VertexBuffer>{};
  final nakshatraConstellationHighlightPointGlowBuffers = <int, VertexBuffer>{};
  final nakshatraFocusOverlayLayerMasks = Map<ThermionAsset, int>.identity();
  final nakshatraPlanetCoreVariantIndices = <int>{};
  final targetMaterials = <String, MaterialInstance>{};
  final targetHaloMaterials = <String, MaterialInstance>{};
  final filmRevealAlphas = <String, double>{};
  final materials = <MaterialInstance>[];
  final quarantinedAssets = <ThermionAsset>[];
  final quarantinedMaterials = <MaterialInstance>[];
  final samplers = <TextureSampler>[];
  final textures = <Texture>[];
  final sceneTextures = <String, ({Texture texture, TextureSampler sampler})>{};
  final _pendingResourceOperations = <Future<void>>{};
  bool _isClosing = false;

  bool get isClosing => _isClosing;

  void ensureResourceOperationsOpen() {
    if (_isClosing) throw StateError('Astara 3D scene resources are closing.');
  }

  Future<T> trackResourceOperation<T>(Future<T> Function() operation) {
    ensureResourceOperationsOpen();
    final completed = Completer<void>();
    final completion = completed.future;
    _pendingResourceOperations.add(completion);
    return () async {
      try {
        return await operation();
      } finally {
        _pendingResourceOperations.remove(completion);
        completed.complete();
      }
    }();
  }

  void startResourceShutdown() {
    _isClosing = true;
  }

  Future<void> closeResourceOperations() async {
    startResourceShutdown();
    while (_pendingResourceOperations.isNotEmpty) {
      await Future.wait(_pendingResourceOperations.toList());
    }
  }

  void quarantine(ThermionAsset asset, MaterialInstance? material) {
    if (!quarantinedAssets.any((candidate) => identical(candidate, asset))) {
      quarantinedAssets.add(asset);
    }
    if (material == null) return;
    quarantineMaterial(material);
  }

  void quarantineMaterial(MaterialInstance material) {
    materials.remove(material);
    if (!quarantinedMaterials.any(
      (candidate) => identical(candidate, material),
    )) {
      quarantinedMaterials.add(material);
    }
  }
}

class _PlanetGlowPulse {
  _PlanetGlowPulse({
    required this.material,
    required this.color,
    required this.baseOpacity,
    required this.phase,
  });

  final MaterialInstance material;
  final Color color;
  final double baseOpacity;
  final double phase;
  double? lastOpacity;
}

class _NodeAccretionRingPulse {
  _NodeAccretionRingPulse({
    required this.material,
    required this.color,
    required this.baseOpacity,
    required this.phase,
  });

  final MaterialInstance material;
  final Color color;
  final double baseOpacity;
  final double phase;
  double? lastOpacity;
}

class _AstaraSceneInputHandler implements InputHandler {
  _AstaraSceneInputHandler({
    required this.onSelection,
    required this.onError,
    required this.onResolveTap,
    required this.onCameraOrbit,
    required this.onChartInteraction,
    required this.onCameraTransformChanged,
    required this.cameraControlsEnabled,
  });

  ThermionViewer? _viewer;
  InputHandler? _orbit;
  Vector3 _orbitTarget = Vector3.zero();
  Map<ThermionEntity, String> _targets = const {};
  int _generation = 0;
  int _pickGeneration = 0;
  ValueChanged<String> onSelection;
  ValueChanged<Object> onError;
  Future<String?> Function(ThermionViewer, Vector2) onResolveTap;
  VoidCallback onCameraOrbit;
  Future<void> Function() onChartInteraction;
  VoidCallback onCameraTransformChanged;
  bool cameraControlsEnabled;
  bool enabled = true;
  double _pixelRatio = 1;

  void setPixelRatio(double pixelRatio) {
    if (_pixelRatio == pixelRatio) return;
    _pixelRatio = pixelRatio;
    final viewer = _viewer;
    if (!cameraControlsEnabled || viewer == null) return;
    final previousOrbit = _orbit;
    _orbit = _createOrbit(viewer);
    if (previousOrbit != null) unawaited(previousOrbit.dispose());
  }

  void attach(ThermionViewer viewer, Map<ThermionEntity, String> targets) {
    final previousOrbit = _orbit;
    if (previousOrbit != null) unawaited(previousOrbit.dispose());
    _generation++;
    _pickGeneration++;
    _viewer = viewer;
    _orbitTarget = Vector3.zero();
    _targets = Map<ThermionEntity, String>.of(targets);
    if (cameraControlsEnabled) _orbit = _createOrbit(viewer);
  }

  void updateTargets(Map<ThermionEntity, String> targets) {
    _pickGeneration++;
    _targets = Map<ThermionEntity, String>.of(targets);
  }

  void setCameraControlsEnabled(bool enabled) {
    if (cameraControlsEnabled == enabled) return;
    cameraControlsEnabled = enabled;
    final previousOrbit = _orbit;
    _orbit = null;
    if (previousOrbit != null) unawaited(previousOrbit.dispose());
    final viewer = _viewer;
    if (enabled && viewer != null) _orbit = _createOrbit(viewer);
  }

  void setOrbitTarget(Vector3 target) {
    if (target.x == _orbitTarget.x &&
        target.y == _orbitTarget.y &&
        target.z == _orbitTarget.z) {
      return;
    }
    _orbitTarget = Vector3(target.x, target.y, target.z);
    final viewer = _viewer;
    if (!cameraControlsEnabled || viewer == null) return;
    final previousOrbit = _orbit;
    _orbit = _createOrbit(viewer);
    if (previousOrbit != null) unawaited(previousOrbit.dispose());
  }

  InputHandler _createOrbit(ThermionViewer viewer) =>
      DelegateInputHandler.fixedOrbit(
        viewer,
        // Close-up planet shots start below 1.1 world units; clamping to that
        // distance on the first drag made the camera jump away from them.
        minimumDistance: 0.25,
        target: Vector3(_orbitTarget.x, _orbitTarget.y, _orbitTarget.z),
        // Thermion reports physical-pixel deltas; match the reference's
        // logical-pixel drag sensitivity independently of screen density.
        sensitivity: InputSensitivityOptions(
          touchSensitivity: 0.006 / _pixelRatio,
        ),
      );

  void detach() {
    _generation++;
    _pickGeneration++;
    _viewer = null;
    _targets = const {};
    final orbit = _orbit;
    _orbit = null;
    if (orbit != null) unawaited(orbit.dispose());
  }

  void invalidatePendingPicks() => _pickGeneration++;

  @override
  void handle(InputEvent event) {
    if (!enabled) return;
    final viewer = _viewer;
    if (event case TouchEvent(
      type: TouchEventType.tap,
      localPosition: final position?,
    ) when viewer != null) {
      final generation = _generation;
      final pickGeneration = ++_pickGeneration;
      unawaited(
        _resolveSelection(
          viewer,
          position,
          generation: generation,
          pickGeneration: pickGeneration,
        ),
      );
    }
    if (!cameraControlsEnabled) return;
    var cameraMoved = false;
    if (event case ScaleUpdateEvent(
      localFocalPointDelta: final delta,
      scale: final scale,
    )) {
      if ((delta?.$1 ?? 0) != 0 || (delta?.$2 ?? 0) != 0 || scale != 1) {
        onCameraOrbit();
        cameraMoved = true;
      }
    }
    if (event case ScrollEvent(delta: final delta) when delta != 0) {
      onCameraOrbit();
      cameraMoved = true;
    }
    final orbit = _orbit;
    orbit?.handle(event);
    if (cameraMoved) onCameraTransformChanged();
  }

  Future<void> _resolveSelection(
    ThermionViewer viewer,
    Vector2 position, {
    required int generation,
    required int pickGeneration,
  }) async {
    bool isCurrent() =>
        enabled &&
        generation == _generation &&
        pickGeneration == _pickGeneration &&
        identical(viewer, _viewer);

    try {
      await onChartInteraction();
      if (!isCurrent()) return;
      final target = await onResolveTap(viewer, position);
      if (!isCurrent() ||
          target == null ||
          !Astara3dSceneFocus.acceptsTapTarget(
            target,
            registeredTargetIds: _targets.values,
          )) {
        return;
      }
      onSelection(target);
    } catch (error) {
      if (isCurrent()) onError(error);
    }
  }

  @override
  Future<void> dispose() async {
    _generation++;
    _pickGeneration++;
    _viewer = null;
    _targets = const {};
    final orbit = _orbit;
    _orbit = null;
    if (orbit != null) await orbit.dispose();
  }
}
