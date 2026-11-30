import 'dart:math' as math;

import 'package:thermion_dart/thermion_dart.dart';

/// A chart-local natal-planet connection for the Film constellation ring.
typedef Astara3dFilmConstellationConnection = ({
  Vector3 start,
  Vector3 end,
  Vector4 color,
});

/// Geometry for the 27-node closing constellation from ban-giao's W6 scene.
///
/// Coordinates use the mobile chart convention: longitude zero points down
/// negative Z, positive longitude advances toward positive X, and Y is up.
/// All geometry is decorative and must stay outside chart picking targets.
abstract final class Astara3dFilmConstellationGeometry {
  /// The source wheel radius in ban-giao's Remotion scene.
  static const sourceWheelRadius = 48.0;

  /// The mobile zodiac wheel radius in Filament world units.
  static const chartWheelRadius = 5.2;

  /// The W6 ring radius, source R+7 scaled into mobile chart units.
  static const ringRadius =
      (sourceWheelRadius + 7) * chartWheelRadius / sourceWheelRadius;

  /// Number of equal Nakshatra sectors around the closing constellation.
  static const nodeCount = 27;

  /// Source node diameter before scaling to the mobile chart radius.
  static const sourceNodeSize = 1.6;

  /// Source pulse amplitude before scaling to the mobile chart radius.
  static const sourceNodePulse = 0.5;

  /// Link ribbon core width in Filament world units.
  static const linkWidth = 0.026;

  /// Soft halo width around each ribbon core in Filament world units.
  static const linkHaloWidth = 0.12;

  // Clear the nakshatra dial plane at y=0.055 so the outer W6 links stay above
  // the chart surfaces as they leave the natal orbit and reach the node ring.
  static const nodeHeight = 0.075;
  static const _nodeSegments = 16;
  static const _nodeRadius =
      (sourceNodeSize + sourceNodePulse) *
      chartWheelRadius /
      sourceWheelRadius /
      2;
  static const _nodeRingRadii = <double>[0.38, 0.68, 0.88, 1.0];
  static const _nodeRingAlphas = <double>[0.28, 0.105, 0.025, 0.0];
  static const _nodeCoreAlpha = 0.74;
  static const _haloCrossSection = <double>[
    0.0,
    0.12,
    0.34,
    0.64,
    0.88,
    0.64,
    0.34,
    0.12,
    0.0,
  ];
  static const _haloVerticesPerLink = 18;

  /// Returns the chart-local center of a zero-based Nakshatra ring node.
  ///
  /// The angular placement matches [createNodes] and uses the center of each
  /// equal sector, allowing the scene to connect planets to the rendered node.
  static Vector3 nodePositionForIndex(int index) {
    RangeError.checkValueInInterval(index, 0, nodeCount - 1, 'index');
    return _point((index + 0.5) * 360 / nodeCount, ringRadius, nodeHeight);
  }

  /// Builds one combined radial-glow mesh for all 27 sector-center stars.
  ///
  /// Upload [nodeColors] to vertex-color buffer 3 to pulse and reveal the nodes
  /// without rebuilding native geometry or creating one asset per star.
  static Geometry createNodes() {
    final vertices = <double>[];
    final indices = <int>[];

    for (var node = 0; node < nodeCount; node++) {
      _addRadialGlow(vertices, indices, nodePositionForIndex(node));
    }

    return Geometry(
      Float32List.fromList(vertices),
      indices,
      colors: nodeColors(0, reveal: 0),
    );
  }

  /// Returns pulsing RGBA vertex colors for [createNodes].
  ///
  /// [reveal] is clamped to 0–1 and reveals nodes in source order. Vertex alpha
  /// keeps the radial falloff while RGB carries the animated pulse energy.
  static Float32List nodeColors(double elapsedSeconds, {double reveal = 1}) {
    final colors = <double>[];
    final revealProgress = reveal.clamp(0.0, 1.0) * nodeCount;

    for (var node = 0; node < nodeCount; node++) {
      final nodeReveal = (revealProgress - node).clamp(0.0, 1.0);
      final phase = elapsedSeconds * 2 + node;
      final pulse = 0.72 + 0.28 * ((math.sin(phase) + 1) / 2);
      _appendRadialGlowColors(colors, pulse * nodeReveal);
    }

    return Float32List.fromList(colors);
  }

  /// Builds one combined 27-segment ring mesh with vertex colors initially off.
  ///
  /// Upload [ringLinkColors] to vertex-color buffer 3 for a progressive reveal.
  static Geometry createRingLinks() {
    final vertices = <double>[];
    final indices = <int>[];

    for (var link = 0; link < nodeCount; link++) {
      final startLongitude = (link + 0.5) * 360 / nodeCount;
      final endLongitude = (link + 1.5) * 360 / nodeCount;
      _addRibbon(
        vertices,
        indices,
        _point(startLongitude, ringRadius, nodeHeight),
        _point(endLongitude, ringRadius, nodeHeight),
        linkWidth,
      );
    }

    return Geometry(
      Float32List.fromList(vertices),
      indices,
      colors: ringLinkColors(0),
    );
  }

  /// Returns RGBA vertex colors that reveal the ring links in order.
  ///
  /// Each source edge receives one quad, so a fractional edge can fade in
  /// smoothly while preceding edges remain fully visible.
  static Float32List ringLinkColors(double reveal) {
    final colors = Float32List(nodeCount * 4 * 4);
    final revealProgress = reveal.clamp(0.0, 1.0) * nodeCount;

    for (var link = 0; link < nodeCount; link++) {
      final linkReveal = (revealProgress - link).clamp(0.0, 1.0);
      final eased = linkReveal * linkReveal * (3 - 2 * linkReveal);
      for (var vertex = 0; vertex < 4; vertex++) {
        final offset = (link * 4 + vertex) * 4;
        colors[offset] = 1;
        colors[offset + 1] = 1;
        colors[offset + 2] = 1;
        colors[offset + 3] = eased;
      }
    }

    return colors;
  }

  /// Builds one combined feathered halo mesh for all 27 ring links.
  ///
  /// Use a separate unlit, alpha-blended vertex-color material from the core
  /// ribbon. Upload [ringLinkHaloColors] to vertex-color buffer 3.
  static Geometry createRingLinkHalos() {
    final vertices = <double>[];
    final indices = <int>[];

    for (var link = 0; link < nodeCount; link++) {
      final startLongitude = (link + 0.5) * 360 / nodeCount;
      final endLongitude = (link + 1.5) * 360 / nodeCount;
      _addFeatheredRibbon(
        vertices,
        indices,
        _point(startLongitude, ringRadius, nodeHeight),
        _point(endLongitude, ringRadius, nodeHeight),
        linkHaloWidth,
      );
    }

    return Geometry(
      Float32List.fromList(vertices),
      indices,
      colors: ringLinkHaloColors(0),
    );
  }

  /// Returns feathered RGBA colors for [createRingLinkHalos].
  ///
  /// The color buffer contains 18 vertices per link, matching the nine
  /// cross-section samples at both ribbon endpoints.
  static Float32List ringLinkHaloColors(double reveal) {
    final colors = Float32List(nodeCount * _haloVerticesPerLink * 4);
    final revealProgress = reveal.clamp(0.0, 1.0) * nodeCount;

    for (var link = 0; link < nodeCount; link++) {
      final linkReveal = (revealProgress - link).clamp(0.0, 1.0);
      final eased = linkReveal * linkReveal * (3 - 2 * linkReveal);
      for (var sample = 0; sample < _haloCrossSection.length; sample++) {
        final falloff = _haloCrossSection[sample];
        for (var endpoint = 0; endpoint < 2; endpoint++) {
          final offset =
              (link * _haloVerticesPerLink + sample * 2 + endpoint) * 4;
          colors[offset] = 1;
          colors[offset + 1] = 1;
          colors[offset + 2] = 1;
          colors[offset + 3] = falloff * eased;
        }
      }
    }

    return colors;
  }

  /// Builds one batched ribbon mesh for the placed natal-body connections.
  ///
  /// Each connector includes its chart-local endpoints and normalized RGBA
  /// tint. Pass the same connection list to [planetConnectorColors] to fade the
  /// complete set in from a single writable vertex-color buffer.
  static Geometry createPlanetConnectors(
    List<Astara3dFilmConstellationConnection> connections,
  ) {
    final vertices = <double>[];
    final indices = <int>[];

    for (final connection in connections) {
      _addRibbon(
        vertices,
        indices,
        connection.start,
        connection.end,
        linkWidth,
      );
    }

    return Geometry(
      Float32List.fromList(vertices),
      indices,
      colors: planetConnectorColors(connections, 0),
    );
  }

  /// Returns one RGBA tint per connector vertex with a shared reveal opacity.
  static Float32List planetConnectorColors(
    List<Astara3dFilmConstellationConnection> connections,
    double reveal,
  ) {
    final opacity = reveal.clamp(0.0, 1.0);
    final colors = Float32List(connections.length * 4 * 4);

    for (var link = 0; link < connections.length; link++) {
      final color = connections[link].color;
      for (var vertex = 0; vertex < 4; vertex++) {
        final offset = (link * 4 + vertex) * 4;
        colors[offset] = color.x;
        colors[offset + 1] = color.y;
        colors[offset + 2] = color.z;
        colors[offset + 3] = color.w * opacity;
      }
    }

    return colors;
  }

  /// Builds one combined feathered halo mesh for all natal-body connectors.
  ///
  /// Pass the same chart-local connections to [planetConnectorHaloColors] so
  /// each halo vertex keeps its planet tint while sharing the reveal progress.
  static Geometry createPlanetConnectorHalos(
    List<Astara3dFilmConstellationConnection> connections,
  ) {
    final vertices = <double>[];
    final indices = <int>[];

    for (final connection in connections) {
      if (!_isRibbonRenderable(connection.start, connection.end)) continue;
      _addFeatheredRibbon(
        vertices,
        indices,
        connection.start,
        connection.end,
        linkHaloWidth,
      );
    }

    return Geometry(
      Float32List.fromList(vertices),
      indices,
      colors: planetConnectorHaloColors(connections, 0),
    );
  }

  /// Returns feathered planet-tinted RGBA colors for connector halos.
  ///
  /// The color buffer contains 18 vertices per connection, matching the nine
  /// cross-section samples at both ribbon endpoints.
  static Float32List planetConnectorHaloColors(
    List<Astara3dFilmConstellationConnection> connections,
    double reveal,
  ) {
    final opacity = reveal.clamp(0.0, 1.0);
    final renderableConnections = connections.where(
      (connection) => _isRibbonRenderable(connection.start, connection.end),
    );
    final colors = Float32List(
      renderableConnections.length * _haloVerticesPerLink * 4,
    );

    var link = 0;
    for (final connection in renderableConnections) {
      final color = connection.color;
      for (var sample = 0; sample < _haloCrossSection.length; sample++) {
        final alpha = color.w * opacity * _haloCrossSection[sample];
        for (var endpoint = 0; endpoint < 2; endpoint++) {
          final offset =
              (link * _haloVerticesPerLink + sample * 2 + endpoint) * 4;
          colors[offset] = color.x;
          colors[offset + 1] = color.y;
          colors[offset + 2] = color.z;
          colors[offset + 3] = alpha;
        }
      }
      link++;
    }

    return colors;
  }

  static void _addRadialGlow(
    List<double> vertices,
    List<int> indices,
    Vector3 center,
  ) {
    final first = vertices.length ~/ 3;
    vertices.addAll([center.x, center.y, center.z]);
    final ringStarts = <int>[];

    for (final ringRadiusScale in _nodeRingRadii) {
      ringStarts.add(vertices.length ~/ 3);
      for (var segment = 0; segment < _nodeSegments; segment++) {
        final angle = segment * math.pi * 2 / _nodeSegments;
        final radius = _nodeRadius * ringRadiusScale;
        vertices.addAll([
          center.x + math.cos(angle) * radius,
          center.y,
          center.z + math.sin(angle) * radius,
        ]);
      }
    }

    for (var segment = 0; segment < _nodeSegments; segment++) {
      final next = (segment + 1) % _nodeSegments;
      indices.addAll([
        first,
        ringStarts.first + next,
        ringStarts.first + segment,
      ]);
      for (var ring = 1; ring < ringStarts.length; ring++) {
        final inner = ringStarts[ring - 1];
        final outer = ringStarts[ring];
        indices.addAll([
          inner + segment,
          outer + next,
          outer + segment,
          inner + segment,
          inner + next,
          outer + next,
        ]);
      }
    }
  }

  static void _appendRadialGlowColors(List<double> colors, double intensity) {
    colors.addAll([intensity, intensity, intensity, _nodeCoreAlpha]);
    for (final alpha in _nodeRingAlphas) {
      for (var segment = 0; segment < _nodeSegments; segment++) {
        colors.addAll([intensity, intensity, intensity, alpha]);
      }
    }
  }

  static void _addRibbon(
    List<double> vertices,
    List<int> indices,
    Vector3 start,
    Vector3 end,
    double width,
  ) {
    final direction = end - start;
    if (direction.length2 < 1e-12) return;
    final side = Vector3(0, 1, 0).cross(direction);
    if (side.length2 < 1e-12) {
      side.setValues(1, 0, 0);
    } else {
      side.normalize();
    }
    side.scale(width / 2);

    final first = vertices.length ~/ 3;
    final startPlus = start + side;
    final startMinus = start - side;
    final endPlus = end + side;
    final endMinus = end - side;
    vertices.addAll([
      startPlus.x,
      startPlus.y,
      startPlus.z,
      startMinus.x,
      startMinus.y,
      startMinus.z,
      endMinus.x,
      endMinus.y,
      endMinus.z,
      endPlus.x,
      endPlus.y,
      endPlus.z,
    ]);
    indices.addAll([first, first + 1, first + 2, first, first + 2, first + 3]);
  }

  static void _addFeatheredRibbon(
    List<double> vertices,
    List<int> indices,
    Vector3 start,
    Vector3 end,
    double width,
  ) {
    if (!_isRibbonRenderable(start, end)) return;
    final direction = end - start;
    final side = Vector3(0, 1, 0).cross(direction);
    if (side.length2 < 1e-12) {
      side.setValues(1, 0, 0);
    } else {
      side.normalize();
    }

    final first = vertices.length ~/ 3;
    for (var sample = 0; sample < _haloCrossSection.length; sample++) {
      final offset = side.clone()
        ..scale((sample / (_haloCrossSection.length - 1) * 2 - 1) * width / 2);
      final startPoint = start + offset;
      final endPoint = end + offset;
      vertices.addAll([
        startPoint.x,
        startPoint.y,
        startPoint.z,
        endPoint.x,
        endPoint.y,
        endPoint.z,
      ]);
    }

    for (var sample = 0; sample < _haloCrossSection.length - 1; sample++) {
      final startVertex = first + sample * 2;
      final endVertex = startVertex + 1;
      final nextStartVertex = startVertex + 2;
      final nextEndVertex = startVertex + 3;
      indices.addAll([
        startVertex,
        endVertex,
        nextStartVertex,
        endVertex,
        nextEndVertex,
        nextStartVertex,
      ]);
    }
  }

  static bool _isRibbonRenderable(Vector3 start, Vector3 end) =>
      (end - start).length2 >= 1e-12;

  static Vector3 _point(double longitudeDegrees, double radius, double height) {
    final angle = longitudeDegrees * math.pi / 180;
    return Vector3(math.sin(angle) * radius, height, -math.cos(angle) * radius);
  }
}
