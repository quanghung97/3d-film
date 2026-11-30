import 'package:astara/presentation/astara_3d/model/astara_3d_timeline.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_camera_flight.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const flight = Astara3dCameraFlight(
    from: Astara3dScenePoint(0, 0, 10),
    controlPoint: Astara3dScenePoint(0, 0, 5),
    to: Astara3dScenePoint(0, 0, 0),
    focusFrom: Astara3dScenePoint(0, 0, 0),
    focusTo: Astara3dScenePoint(0, 2, 0),
    durationMilliseconds: 1000,
  );

  test('resolves the camera pose from the cue-relative timeline position', () {
    final pose = flight.poseAtTimelinePosition(
      positionMilliseconds: 1700,
      cueStartMilliseconds: 1200,
    );

    expect(pose.position.z, 5);
    expect(pose.focus.y, 1);
  });

  test('seeking backward and forward resolves each authored shot position', () {
    final before = flight.poseAtTimelinePosition(
      positionMilliseconds: 1450,
      cueStartMilliseconds: 1200,
    );
    final after = flight.poseAtTimelinePosition(
      positionMilliseconds: 1950,
      cueStartMilliseconds: 1200,
    );

    expect(before.position.z, greaterThan(after.position.z));
  });

  test('clamps positions outside the shot to its authored endpoints', () {
    final before = flight.poseAtTimelinePosition(
      positionMilliseconds: 1199,
      cueStartMilliseconds: 1200,
    );
    final after = flight.poseAtTimelinePosition(
      positionMilliseconds: 2400,
      cueStartMilliseconds: 1200,
    );

    expect(before.position.z, 10);
    expect(after.position.z, 0);
  });
}
