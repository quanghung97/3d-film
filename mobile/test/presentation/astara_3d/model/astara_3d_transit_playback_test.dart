import 'package:astara/presentation/astara_3d/model/astara_3d_transit_playback.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_transit_snapshots.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final snapshots = Astara3dTransitSnapshots.fromJson({
    'snapshots': [
      {'at': '2026-01-01T00:00:00.000Z', 'planets': <String, dynamic>{}},
      {'at': '2026-02-01T00:00:00.000Z', 'planets': <String, dynamic>{}},
    ],
  });

  testWidgets('plays at the selected speed, pauses and seeks within bounds', (
    tester,
  ) async {
    var elapsed = Duration.zero;
    final playback = Astara3dTransitPlayback(
      snapshots: snapshots,
      initial: DateTime.utc(2026),
      timeSource: () => elapsed,
    );
    playback.play();
    elapsed += const Duration(seconds: 1);
    await tester.pump(const Duration(seconds: 1));
    expect(playback.position, DateTime.utc(2026, 1, 8));
    playback.setSpeed(1);
    elapsed += const Duration(seconds: 1);
    await tester.pump(const Duration(seconds: 1));
    playback.pause();
    expect(playback.position, DateTime.utc(2026, 1, 9));
    await tester.pump(const Duration(seconds: 1));
    expect(playback.position, DateTime.utc(2026, 1, 9));
    playback.seek(DateTime.utc(2027));
    expect(playback.position, DateTime.utc(2026, 2));
    playback.dispose();
  });

  testWidgets('stops at the end and restarts from the beginning', (
    tester,
  ) async {
    var elapsed = Duration.zero;
    final playback = Astara3dTransitPlayback(
      snapshots: snapshots,
      initial: DateTime.utc(2026, 1, 31),
      timeSource: () => elapsed,
    );
    playback.play();
    elapsed += const Duration(seconds: 1);
    await tester.pump(const Duration(seconds: 1));
    expect(playback.position, DateTime.utc(2026, 2));
    expect(playback.playing, isFalse);
    playback.play();
    expect(playback.position, DateTime.utc(2026));
    playback.dispose();
  });
}
