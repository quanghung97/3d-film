import 'dart:math' as math;

import 'package:thermion_dart/thermion_dart.dart';

typedef Astara3dLatitudeBandColor = ({double r, double g, double b, double a});

typedef Astara3dLatitudeBandColorCallback =
    Astara3dLatitudeBandColor Function(double latitudeDegrees);

typedef _LatitudeBandVertex = ({
  double x,
  double y,
  double z,
  double nx,
  double ny,
  double nz,
  double latitudeDegrees,
});

/// Procedural beveled annular-sector geometry for the celestial bands.
abstract final class Astara3dCelestialBandGeometry {
  static const _maxSegmentsPerSector = 12;
  static const _latitudeCurveStepDegrees = 2.0;

  /// Creates one continuous ring mesh from equally sized longitude sectors.
  ///
  /// Sector end caps are omitted so neighboring faces share one continuous
  /// band surface. Use [createSector] when separate closed selectable meshes
  /// are needed.
  static Geometry createRing({
    required int sectorCount,
    required double innerRadius,
    required double outerRadius,
    required double thickness,
  }) {
    if (sectorCount < 1) {
      throw ArgumentError.value(
        sectorCount,
        'sectorCount',
        'Must be positive.',
      );
    }
    final vertices = <double>[];
    final normals = <double>[];
    final indices = <int>[];

    for (var index = 0; index < sectorCount; index++) {
      final sector = _createSector(
        index: index,
        sectorCount: sectorCount,
        innerRadius: innerRadius,
        outerRadius: outerRadius,
        thickness: thickness,
        includeEndCaps: false,
      );
      final vertexOffset = vertices.length ~/ 3;
      vertices.addAll(sector.vertices);
      normals.addAll(sector.normals);
      indices.addAll(sector.indices.map((value) => value + vertexOffset));
    }

    return Geometry(
      Float32List.fromList(vertices),
      indices,
      normals: Float32List.fromList(normals),
    );
  }

  /// Creates one closed, beveled sector in the XZ plane with Y as its up axis.
  ///
  /// Longitude starts at negative Z and increases toward positive X. Radii and
  /// thickness use Filament world units. The bevel is kept subtle relative to
  /// both the radial band width and the band's vertical thickness.
  static Geometry createSector({
    required int index,
    required int sectorCount,
    required double innerRadius,
    required double outerRadius,
    required double thickness,
  }) => _createSector(
    index: index,
    sectorCount: sectorCount,
    innerRadius: innerRadius,
    outerRadius: outerRadius,
    thickness: thickness,
    includeEndCaps: true,
  );

  /// Creates a curved zodiac wedge on a spherical latitude band.
  ///
  /// Latitude is measured from the XZ plane toward positive Y. The shell is
  /// centered on the origin and spans [minLatitudeDegrees] through
  /// [maxLatitudeDegrees]. When provided, [vertexColorAtLatitude] supplies
  /// normalized RGBA colors that multiply the material color.
  static Geometry createLatitudeSector({
    required int index,
    required int sectorCount,
    required double radius,
    required double minLatitudeDegrees,
    required double maxLatitudeDegrees,
    required double thickness,
    Astara3dLatitudeBandColorCallback? vertexColorAtLatitude,
  }) {
    _validateLatitudeBand(
      radius: radius,
      minLatitudeDegrees: minLatitudeDegrees,
      maxLatitudeDegrees: maxLatitudeDegrees,
      thickness: thickness,
    );
    if (sectorCount < 1) {
      throw ArgumentError.value(
        sectorCount,
        'sectorCount',
        'Must be positive.',
      );
    }
    if (index < 0 || index >= sectorCount) {
      throw RangeError.range(index, 0, sectorCount - 1, 'index');
    }
    final sectorSpan = math.pi * 2 / sectorCount;
    return _createLatitudeBand(
      radius: radius,
      minLatitudeDegrees: minLatitudeDegrees,
      maxLatitudeDegrees: maxLatitudeDegrees,
      thickness: thickness,
      startLongitude: index * sectorSpan,
      endLongitude: (index + 1) * sectorSpan,
      longitudeSegments: math.max(
        1,
        (sectorSpan * 180 / math.pi / _latitudeCurveStepDegrees).ceil(),
      ),
      includeLongitudeCaps: true,
      vertexColorAtLatitude: vertexColorAtLatitude,
    );
  }

  /// Creates a curved, closed longitude ring between two latitudes.
  ///
  /// The latitude boundaries are closed, while the longitude seam is left
  /// open so the geometry forms a continuous ring without an internal wall.
  static Geometry createLatitudeRing({
    required int sectorCount,
    required double radius,
    required double minLatitudeDegrees,
    required double maxLatitudeDegrees,
    required double thickness,
    Astara3dLatitudeBandColorCallback? vertexColorAtLatitude,
  }) {
    _validateLatitudeBand(
      radius: radius,
      minLatitudeDegrees: minLatitudeDegrees,
      maxLatitudeDegrees: maxLatitudeDegrees,
      thickness: thickness,
    );
    if (sectorCount < 1) {
      throw ArgumentError.value(
        sectorCount,
        'sectorCount',
        'Must be positive.',
      );
    }
    return _createLatitudeBand(
      radius: radius,
      minLatitudeDegrees: minLatitudeDegrees,
      maxLatitudeDegrees: maxLatitudeDegrees,
      thickness: thickness,
      startLongitude: 0,
      endLongitude: math.pi * 2,
      longitudeSegments: math.max(
        sectorCount,
        (360 / _latitudeCurveStepDegrees).ceil(),
      ),
      includeLongitudeCaps: false,
      vertexColorAtLatitude: vertexColorAtLatitude,
    );
  }

  /// Returns the nearest sphere-shell hit when its latitude is inside the band.
  ///
  /// [direction] need not be normalized. Longitude sectors start at negative Z
  /// and increase toward positive X, matching [createLatitudeSector]. The
  /// returned distance is the ray parameter, which is a world distance when
  /// [direction] is normalized.
  static ({int index, double distance, double latitudeDegrees})?
  hitTestLatitudeBand({
    required Vector3 origin,
    required Vector3 direction,
    required double radius,
    required double minLatitudeDegrees,
    required double maxLatitudeDegrees,
    required double thickness,
    required int sectorCount,
  }) {
    if (sectorCount < 1 ||
        !_validLatitudeBand(
          radius: radius,
          minLatitudeDegrees: minLatitudeDegrees,
          maxLatitudeDegrees: maxLatitudeDegrees,
          thickness: thickness,
        )) {
      return null;
    }
    final directionLengthSquared =
        direction.x * direction.x +
        direction.y * direction.y +
        direction.z * direction.z;
    if (directionLengthSquared <= 0.000001) return null;

    final candidates =
        <({int index, double distance, double latitudeDegrees})>[];
    final originDotDirection =
        origin.x * direction.x +
        origin.y * direction.y +
        origin.z * direction.z;
    final originLengthSquared =
        origin.x * origin.x + origin.y * origin.y + origin.z * origin.z;
    for (final shellRadius in [
      radius + thickness / 2,
      radius - thickness / 2,
    ]) {
      final b = 2 * originDotDirection;
      final c = originLengthSquared - shellRadius * shellRadius;
      final discriminant = b * b - 4 * directionLengthSquared * c;
      if (discriminant < 0) continue;
      final squareRoot = math.sqrt(discriminant);
      for (final distance in [
        (-b - squareRoot) / (2 * directionLengthSquared),
        (-b + squareRoot) / (2 * directionLengthSquared),
      ]) {
        if (distance < 0 || !distance.isFinite) continue;
        final hit = origin + direction * distance;
        final hitRadius = math.sqrt(
          hit.x * hit.x + hit.y * hit.y + hit.z * hit.z,
        );
        if (hitRadius <= 0) continue;
        final latitudeDegrees =
            math.asin((hit.y / hitRadius).clamp(-1.0, 1.0)) * 180 / math.pi;
        if (latitudeDegrees < minLatitudeDegrees - 0.001 ||
            latitudeDegrees > maxLatitudeDegrees + 0.001) {
          continue;
        }
        var longitude = math.atan2(hit.x, -hit.z);
        if (longitude < 0) longitude += math.pi * 2;
        candidates.add((
          index:
              (longitude * sectorCount / (math.pi * 2)).floor() % sectorCount,
          distance: distance,
          latitudeDegrees: latitudeDegrees,
        ));
      }
    }
    if (candidates.isEmpty) return null;
    candidates.sort((left, right) => left.distance.compareTo(right.distance));
    return candidates.first;
  }

  static Geometry _createLatitudeBand({
    required double radius,
    required double minLatitudeDegrees,
    required double maxLatitudeDegrees,
    required double thickness,
    required double startLongitude,
    required double endLongitude,
    required int longitudeSegments,
    required bool includeLongitudeCaps,
    required Astara3dLatitudeBandColorCallback? vertexColorAtLatitude,
  }) {
    final latitudeSpan = maxLatitudeDegrees - minLatitudeDegrees;
    final latitudeSegments = math.max(
      1,
      (latitudeSpan / _latitudeCurveStepDegrees).ceil(),
    );
    final innerRadius = radius - thickness / 2;
    final outerRadius = radius + thickness / 2;
    final minLatitude = minLatitudeDegrees * math.pi / 180;
    final latitudeStep = latitudeSpan * math.pi / 180 / latitudeSegments;
    final longitudeStep = (endLongitude - startLongitude) / longitudeSegments;
    final vertices = <double>[];
    final normals = <double>[];
    final colors = vertexColorAtLatitude == null ? null : <double>[];
    final indices = <int>[];

    _LatitudeBandVertex vertex({
      required double shellRadius,
      required double latitude,
      required double longitude,
      required double normalSign,
      required String normalAxis,
    }) {
      final sinLatitude = math.sin(latitude);
      final cosLatitude = math.cos(latitude);
      final sinLongitude = math.sin(longitude);
      final cosLongitude = math.cos(longitude);
      final x = shellRadius * cosLatitude * sinLongitude;
      final y = shellRadius * sinLatitude;
      final z = -shellRadius * cosLatitude * cosLongitude;
      final normal = switch (normalAxis) {
        'latitude' => (
          x: -sinLatitude * sinLongitude,
          y: cosLatitude,
          z: sinLatitude * cosLongitude,
        ),
        'longitude' => (
          x: cosLatitude * cosLongitude,
          y: 0.0,
          z: cosLatitude * sinLongitude,
        ),
        _ => (
          x: cosLatitude * sinLongitude,
          y: sinLatitude,
          z: -cosLatitude * cosLongitude,
        ),
      };
      return (
        x: x,
        y: y,
        z: z,
        nx: normal.x * normalSign,
        ny: normal.y * normalSign,
        nz: normal.z * normalSign,
        latitudeDegrees: latitude * 180 / math.pi,
      );
    }

    void addQuad(
      _LatitudeBandVertex a,
      _LatitudeBandVertex b,
      _LatitudeBandVertex c,
      _LatitudeBandVertex d,
    ) {
      final start = vertices.length ~/ 3;
      for (final item in [a, b, c, d]) {
        vertices.addAll([item.x, item.y, item.z]);
        normals.addAll([item.nx, item.ny, item.nz]);
        final vertexColors = colors;
        if (vertexColors != null) {
          final color = vertexColorAtLatitude!(item.latitudeDegrees);
          for (final component in [color.r, color.g, color.b, color.a]) {
            if (!component.isFinite || component < 0 || component > 1) {
              throw ArgumentError.value(
                color,
                'vertexColorAtLatitude',
                'RGBA components must be finite values from 0 to 1.',
              );
            }
            vertexColors.add(component);
          }
        }
      }
      final ab = [b.x - a.x, b.y - a.y, b.z - a.z];
      final ac = [c.x - a.x, c.y - a.y, c.z - a.z];
      final winding = [
        ab[1] * ac[2] - ab[2] * ac[1],
        ab[2] * ac[0] - ab[0] * ac[2],
        ab[0] * ac[1] - ab[1] * ac[0],
      ];
      final normal = [
        (a.nx + b.nx + c.nx + d.nx) / 4,
        (a.ny + b.ny + c.ny + d.ny) / 4,
        (a.nz + b.nz + c.nz + d.nz) / 4,
      ];
      final aligned =
          winding[0] * normal[0] +
              winding[1] * normal[1] +
              winding[2] * normal[2] >=
          0;
      if (aligned) {
        indices.addAll([
          start,
          start + 1,
          start + 2,
          start,
          start + 2,
          start + 3,
        ]);
      } else {
        indices.addAll([
          start,
          start + 2,
          start + 1,
          start,
          start + 3,
          start + 2,
        ]);
      }
    }

    for (
      var longitudeSegment = 0;
      longitudeSegment < longitudeSegments;
      longitudeSegment++
    ) {
      final longitude0 = startLongitude + longitudeStep * longitudeSegment;
      final longitude1 = longitude0 + longitudeStep;
      for (
        var latitudeSegment = 0;
        latitudeSegment < latitudeSegments;
        latitudeSegment++
      ) {
        final latitude0 = minLatitude + latitudeStep * latitudeSegment;
        final latitude1 = latitude0 + latitudeStep;
        addQuad(
          vertex(
            shellRadius: outerRadius,
            latitude: latitude0,
            longitude: longitude0,
            normalSign: 1,
            normalAxis: 'radial',
          ),
          vertex(
            shellRadius: outerRadius,
            latitude: latitude0,
            longitude: longitude1,
            normalSign: 1,
            normalAxis: 'radial',
          ),
          vertex(
            shellRadius: outerRadius,
            latitude: latitude1,
            longitude: longitude1,
            normalSign: 1,
            normalAxis: 'radial',
          ),
          vertex(
            shellRadius: outerRadius,
            latitude: latitude1,
            longitude: longitude0,
            normalSign: 1,
            normalAxis: 'radial',
          ),
        );
        addQuad(
          vertex(
            shellRadius: innerRadius,
            latitude: latitude0,
            longitude: longitude0,
            normalSign: -1,
            normalAxis: 'radial',
          ),
          vertex(
            shellRadius: innerRadius,
            latitude: latitude0,
            longitude: longitude1,
            normalSign: -1,
            normalAxis: 'radial',
          ),
          vertex(
            shellRadius: innerRadius,
            latitude: latitude1,
            longitude: longitude1,
            normalSign: -1,
            normalAxis: 'radial',
          ),
          vertex(
            shellRadius: innerRadius,
            latitude: latitude1,
            longitude: longitude0,
            normalSign: -1,
            normalAxis: 'radial',
          ),
        );
        if (includeLongitudeCaps) {
          for (final (longitude, sign) in [
            (startLongitude, -1.0),
            (endLongitude, 1.0),
          ]) {
            addQuad(
              vertex(
                shellRadius: innerRadius,
                latitude: latitude0,
                longitude: longitude,
                normalSign: sign,
                normalAxis: 'longitude',
              ),
              vertex(
                shellRadius: innerRadius,
                latitude: latitude1,
                longitude: longitude,
                normalSign: sign,
                normalAxis: 'longitude',
              ),
              vertex(
                shellRadius: outerRadius,
                latitude: latitude1,
                longitude: longitude,
                normalSign: sign,
                normalAxis: 'longitude',
              ),
              vertex(
                shellRadius: outerRadius,
                latitude: latitude0,
                longitude: longitude,
                normalSign: sign,
                normalAxis: 'longitude',
              ),
            );
          }
        }
      }
      addQuad(
        vertex(
          shellRadius: innerRadius,
          latitude: minLatitude,
          longitude: longitude0,
          normalSign: -1,
          normalAxis: 'latitude',
        ),
        vertex(
          shellRadius: innerRadius,
          latitude: minLatitude,
          longitude: longitude1,
          normalSign: -1,
          normalAxis: 'latitude',
        ),
        vertex(
          shellRadius: outerRadius,
          latitude: minLatitude,
          longitude: longitude1,
          normalSign: -1,
          normalAxis: 'latitude',
        ),
        vertex(
          shellRadius: outerRadius,
          latitude: minLatitude,
          longitude: longitude0,
          normalSign: -1,
          normalAxis: 'latitude',
        ),
      );
      final maxLatitude = minLatitude + latitudeStep * latitudeSegments;
      addQuad(
        vertex(
          shellRadius: innerRadius,
          latitude: maxLatitude,
          longitude: longitude0,
          normalSign: 1,
          normalAxis: 'latitude',
        ),
        vertex(
          shellRadius: innerRadius,
          latitude: maxLatitude,
          longitude: longitude1,
          normalSign: 1,
          normalAxis: 'latitude',
        ),
        vertex(
          shellRadius: outerRadius,
          latitude: maxLatitude,
          longitude: longitude1,
          normalSign: 1,
          normalAxis: 'latitude',
        ),
        vertex(
          shellRadius: outerRadius,
          latitude: maxLatitude,
          longitude: longitude0,
          normalSign: 1,
          normalAxis: 'latitude',
        ),
      );
    }

    return Geometry(
      Float32List.fromList(vertices),
      indices,
      normals: Float32List.fromList(normals),
      colors: colors == null ? null : Float32List.fromList(colors),
    );
  }

  static void _validateLatitudeBand({
    required double radius,
    required double minLatitudeDegrees,
    required double maxLatitudeDegrees,
    required double thickness,
  }) {
    if (!_validLatitudeBand(
      radius: radius,
      minLatitudeDegrees: minLatitudeDegrees,
      maxLatitudeDegrees: maxLatitudeDegrees,
      thickness: thickness,
    )) {
      throw ArgumentError('Latitude band dimensions are invalid.');
    }
  }

  static bool _validLatitudeBand({
    required double radius,
    required double minLatitudeDegrees,
    required double maxLatitudeDegrees,
    required double thickness,
  }) =>
      radius.isFinite &&
      thickness.isFinite &&
      radius > thickness / 2 &&
      thickness > 0 &&
      minLatitudeDegrees.isFinite &&
      maxLatitudeDegrees.isFinite &&
      minLatitudeDegrees >= -90 &&
      maxLatitudeDegrees <= 90 &&
      maxLatitudeDegrees > minLatitudeDegrees;

  static Geometry _createSector({
    required int index,
    required int sectorCount,
    required double innerRadius,
    required double outerRadius,
    required double thickness,
    required bool includeEndCaps,
  }) {
    if (sectorCount < 1) {
      throw ArgumentError.value(
        sectorCount,
        'sectorCount',
        'Must be positive.',
      );
    }
    if (index < 0 || index >= sectorCount) {
      throw RangeError.range(index, 0, sectorCount - 1, 'index');
    }
    if (!innerRadius.isFinite || innerRadius <= 0) {
      throw ArgumentError.value(
        innerRadius,
        'innerRadius',
        'Must be finite and positive.',
      );
    }
    if (!outerRadius.isFinite || outerRadius <= innerRadius) {
      throw ArgumentError.value(
        outerRadius,
        'outerRadius',
        'Must exceed innerRadius.',
      );
    }
    if (!thickness.isFinite || thickness <= 0) {
      throw ArgumentError.value(
        thickness,
        'thickness',
        'Must be finite and positive.',
      );
    }

    final radialWidth = outerRadius - innerRadius;
    final halfThickness = thickness / 2;
    final bevel = math.min(thickness * 0.18, radialWidth * 0.08);
    final profile = <({double radius, double y})>[
      (radius: innerRadius + bevel, y: halfThickness),
      (radius: outerRadius - bevel, y: halfThickness),
      (radius: outerRadius, y: halfThickness - bevel),
      (radius: outerRadius, y: -halfThickness + bevel),
      (radius: outerRadius - bevel, y: -halfThickness),
      (radius: innerRadius + bevel, y: -halfThickness),
      (radius: innerRadius, y: -halfThickness + bevel),
      (radius: innerRadius, y: halfThickness - bevel),
    ];

    final vertices = <double>[];
    final normals = <double>[];
    final indices = <int>[];

    void addVertex(
      ({double x, double y, double z, double nx, double ny, double nz}) vertex,
    ) {
      vertices.addAll([vertex.x, vertex.y, vertex.z]);
      normals.addAll([vertex.nx, vertex.ny, vertex.nz]);
    }

    ({double x, double y, double z, double nx, double ny, double nz})
    surfaceVertex({
      required ({double radius, double y}) section,
      required double angle,
      required double radialNormal,
      required double verticalNormal,
    }) {
      final sinAngle = math.sin(angle);
      final cosAngle = math.cos(angle);
      return (
        x: section.radius * sinAngle,
        y: section.y,
        z: -section.radius * cosAngle,
        nx: radialNormal * sinAngle,
        ny: verticalNormal,
        nz: -radialNormal * cosAngle,
      );
    }

    void addQuad(
      ({double x, double y, double z, double nx, double ny, double nz}) a,
      ({double x, double y, double z, double nx, double ny, double nz}) b,
      ({double x, double y, double z, double nx, double ny, double nz}) c,
      ({double x, double y, double z, double nx, double ny, double nz}) d,
    ) {
      final start = vertices.length ~/ 3;
      addVertex(a);
      addVertex(b);
      addVertex(c);
      addVertex(d);
      indices.addAll([
        start,
        start + 1,
        start + 2,
        start,
        start + 2,
        start + 3,
      ]);
    }

    final sectorSpan = math.pi * 2 / sectorCount;
    final startAngle = index * sectorSpan;
    final endAngle = startAngle + sectorSpan;
    final segments = math.min(
      _maxSegmentsPerSector,
      math.max(2, (360 / sectorCount / 3).ceil()),
    );

    // Sweep the octagonal cross section so each longitudinal face has its own
    // normal. This preserves the metallic edge highlight without smoothing the
    // small bevel into the broad top and inner-facing surfaces.
    for (var side = 0; side < profile.length; side++) {
      final from = profile[side];
      final to = profile[(side + 1) % profile.length];
      final radialDelta = to.radius - from.radius;
      final verticalDelta = to.y - from.y;
      final normalLength = math.sqrt(
        radialDelta * radialDelta + verticalDelta * verticalDelta,
      );
      final radialNormal = -verticalDelta / normalLength;
      final verticalNormal = radialDelta / normalLength;

      for (var segment = 0; segment < segments; segment++) {
        final fromAngle = startAngle + sectorSpan * segment / segments;
        final toAngle = startAngle + sectorSpan * (segment + 1) / segments;
        addQuad(
          surfaceVertex(
            section: from,
            angle: fromAngle,
            radialNormal: radialNormal,
            verticalNormal: verticalNormal,
          ),
          surfaceVertex(
            section: from,
            angle: toAngle,
            radialNormal: radialNormal,
            verticalNormal: verticalNormal,
          ),
          surfaceVertex(
            section: to,
            angle: toAngle,
            radialNormal: radialNormal,
            verticalNormal: verticalNormal,
          ),
          surfaceVertex(
            section: to,
            angle: fromAngle,
            radialNormal: radialNormal,
            verticalNormal: verticalNormal,
          ),
        );
      }
    }

    if (includeEndCaps) {
      final startTangent = (x: math.cos(startAngle), z: math.sin(startAngle));
      final endTangent = (x: math.cos(endAngle), z: math.sin(endAngle));
      final startCapNormal = (x: -startTangent.x, z: -startTangent.z);

      // Cap vertices are emitted separately to keep their normals flat and
      // perpendicular to the sector's radial end planes.
      for (var point = 1; point < profile.length - 1; point++) {
        final start = vertices.length ~/ 3;
        for (final pointIndex in [0, point, point + 1]) {
          final section = profile[pointIndex];
          vertices.addAll([
            section.radius * math.sin(startAngle),
            section.y,
            -section.radius * math.cos(startAngle),
          ]);
          normals.addAll([startCapNormal.x, 0, startCapNormal.z]);
        }
        indices.addAll([start, start + 1, start + 2]);

        final end = vertices.length ~/ 3;
        for (final pointIndex in [0, point + 1, point]) {
          final section = profile[pointIndex];
          vertices.addAll([
            section.radius * math.sin(endAngle),
            section.y,
            -section.radius * math.cos(endAngle),
          ]);
          normals.addAll([endTangent.x, 0, endTangent.z]);
        }
        indices.addAll([end, end + 1, end + 2]);
      }
    }

    return Geometry(
      Float32List.fromList(vertices),
      indices,
      normals: Float32List.fromList(normals),
    );
  }
}
