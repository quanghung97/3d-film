import 'dart:math' as math;
import 'dart:ui';

import 'package:astara/presentation/astara_3d/scene/astara_3d_demo_camera.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_demo_layout.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_nakshatra_geometry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thermion_dart/thermion_dart.dart';

void main() {
  test('each sign is viewed obliquely from its own outward side', () {
    for (var index = 0; index < 12; index++) {
      final direction = Astara3dDemoCamera.signViewDirection(index);
      final angle = (index + 0.5) * 2 * math.pi / 12;
      final radial = Vector3(math.sin(angle), 0, -math.cos(angle));
      expect(direction.length, closeTo(1, 0.00001));
      expect(direction.y, inInclusiveRange(0.8, 0.9));
      expect(direction.dot(radial), inInclusiveRange(0.45, 0.55));
    }
  });

  test(
    'all signs and their catalog stars fit portrait and landscape safe areas',
    () {
      for (var sign = 0; sign < 12; sign++) {
        final subjects = <({Vector3 position, double radius})>[];
        for (var step = 0; step <= 6; step++) {
          final angle = (sign * 30 + step * 5) * math.pi / 180;
          for (final radius in [
            Astara3dDemoLayout.zodiacInnerRadius,
            Astara3dDemoLayout.zodiacOuterRadius,
          ]) {
            subjects.add((
              position: Vector3(
                math.sin(angle) * radius,
                0,
                -math.cos(angle) * radius,
              ),
              radius: 0.06,
            ));
          }
        }
        for (final index in Astara3dNakshatraGeometry.nakshatraIndicesForSign(
          sign,
        )) {
          final pattern = Astara3dNakshatraGeometry.patternForIndex(index);
          for (var star = 0; star < pattern.points.length; star++) {
            final p = Astara3dNakshatraGeometry.overviewStarPosition(
              index,
              star,
            );
            subjects.add((position: Vector3(p.$1, p.$2, p.$3), radius: 0.04));
          }
        }
        for (final viewport in [
          (
            horizontalFov: 24.0,
            verticalFov: 48.0,
            safe: const Rect.fromLTRB(0.06, 0.25, 0.94, 0.72),
          ),
          (
            horizontalFov: 70.0,
            verticalFov: 40.0,
            safe: const Rect.fromLTRB(0.1, 0.16, 0.85, 0.85),
          ),
        ]) {
          final pose = Astara3dDemoCamera.frame(
            subjects: subjects,
            horizontalFovDegrees: viewport.horizontalFov,
            verticalFovDegrees: viewport.verticalFov,
            safeRect: viewport.safe,
            viewDirection: Astara3dDemoCamera.signViewDirection(sign),
            cameraUp: Vector3(0, 0, 1),
          );
          final toward = (pose.position - pose.focus)..normalize();
          final right = pose.up.cross(toward)..normalize();
          final up = toward.cross(right)..normalize();
          final tanH = math.tan(viewport.horizontalFov * math.pi / 360);
          final tanV = math.tan(viewport.verticalFov * math.pi / 360);
          for (final subject in subjects) {
            for (final offset in [
              right * subject.radius,
              -right * subject.radius,
              up * subject.radius,
              -up * subject.radius,
            ]) {
              final relative = subject.position + offset - pose.position;
              final depth = -relative.dot(toward);
              final x = (relative.dot(right) / (depth * tanH) + 1) / 2;
              final y = (1 - relative.dot(up) / (depth * tanV)) / 2;
              expect(depth, greaterThan(0), reason: 'sign $sign');
              expect(
                x,
                inInclusiveRange(viewport.safe.left, viewport.safe.right),
                reason: 'sign $sign',
              );
              expect(
                y,
                inInclusiveRange(viewport.safe.top, viewport.safe.bottom),
                reason: 'sign $sign',
              );
            }
          }
        }
      }
    },
  );

  test('Nakshatra focus reveals height from the sector outward', () {
    for (var index = 0; index < 27; index++) {
      final direction = Astara3dDemoCamera.nakshatraViewDirection(index);
      final angle = (index + 0.5) * 2 * math.pi / 27;
      final radial = Vector3(math.sin(angle), 0, -math.cos(angle));
      expect(direction.length, closeTo(1, 0.00001));
      expect(direction.y, inInclusiveRange(0.8, 0.9));
      expect(direction.dot(radial), inInclusiveRange(0.45, 0.55));
    }
  });

  test('keeps both conjunction bodies within the unobscured portrait area', () {
    final subjects = [
      (position: Vector3(1.8, 0.23, -3), radius: 0.35),
      (position: Vector3(1.1, 0.57, -1.9), radius: 0.4),
    ];
    const safe = Rect.fromLTRB(0.06, 0.25, 0.94, 0.72);
    final pose = Astara3dDemoCamera.frame(
      subjects: subjects,
      horizontalFovDegrees: 24,
      verticalFovDegrees: 48,
      safeRect: safe,
    );
    final toward = (pose.position - pose.focus)..normalize();
    final right = pose.up.cross(toward)..normalize();
    final up = toward.cross(right)..normalize();
    final tanH = math.tan(24 * math.pi / 360);
    final tanV = math.tan(48 * math.pi / 360);
    for (final subject in subjects) {
      for (final offset in [
        right * subject.radius,
        -right * subject.radius,
        up * subject.radius,
        -up * subject.radius,
      ]) {
        final fromCamera = subject.position + offset - pose.position;
        final depth = -fromCamera.dot(toward);
        final x = (fromCamera.dot(right) / (depth * tanH) + 1) / 2;
        final y = (1 - fromCamera.dot(up) / (depth * tanV)) / 2;
        expect(depth, greaterThan(0));
        expect(x, inInclusiveRange(safe.left, safe.right));
        expect(y, inInclusiveRange(safe.top, safe.bottom));
      }
    }
  });

  test(
    'keeps a user-selected overhead direction while framing chart subjects',
    () {
      final direction = Vector3(0.2, 0.97, -0.13)..normalize();
      final pose = Astara3dDemoCamera.frame(
        subjects: [
          (position: Vector3(3, 0, -2), radius: 0.25),
          (position: Vector3(4, 0.3, -3), radius: 0.4),
        ],
        horizontalFovDegrees: 24,
        verticalFovDegrees: 48,
        safeRect: const Rect.fromLTRB(0.06, 0.25, 0.94, 0.72),
        viewDirection: direction,
        cameraUp: Vector3(0, 0, 1),
      );
      final actual = (pose.position - pose.focus)..normalize();
      expect(actual.dot(direction), greaterThan(0.99999));
      expect(pose.up.z, closeTo(1, 0.00001));
    },
  );

  test(
    'centers the selected planet while keeping its constellation in view',
    () {
      final planet = Vector3(1.4, 0.3, -3.3);
      final constellation = Vector3(2.1, 0.2, -5.1);
      const safe = Rect.fromLTRB(0.06, 0.25, 0.94, 0.72);
      final pose = Astara3dDemoCamera.frame(
        subjects: [
          (position: planet, radius: 0.4),
          (position: constellation, radius: 0.5),
        ],
        horizontalFovDegrees: 24,
        verticalFovDegrees: 48,
        safeRect: safe,
        focusPoint: planet,
      );
      final toward = (pose.position - pose.focus)..normalize();
      final right = pose.up.cross(toward)..normalize();
      final up = toward.cross(right)..normalize();

      Offset project(Vector3 point) {
        final relative = point - pose.position;
        final depth = -relative.dot(toward);
        return Offset(
          (relative.dot(right) / (depth * math.tan(24 * math.pi / 360)) + 1) /
              2,
          (1 - relative.dot(up) / (depth * math.tan(48 * math.pi / 360))) / 2,
        );
      }

      final planetScreen = project(planet);
      final constellationScreen = project(constellation);
      expect(planetScreen.dx, closeTo(safe.center.dx, 0.001));
      expect(planetScreen.dy, closeTo(safe.center.dy, 0.001));
      expect(safe.contains(constellationScreen), isTrue);
    },
  );
}
