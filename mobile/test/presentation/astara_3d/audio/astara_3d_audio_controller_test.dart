import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/presentation/astara_3d/audio/astara_3d_audio_controller.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('does not allocate a native player while the tab is inactive', (
    tester,
  ) async {
    final platform = _AudioVideoPlatform();
    VideoPlayerPlatform.instance = platform;
    final audio = Astara3dAudioController();
    await audio.setActive(false);
    await audio.play();
    await audio.playOpeningCue();

    expect(platform.created, 0);
    await audio.close();
    await audio.playOpeningCue();
    expect(platform.created, 0);
  });

  testWidgets('loops soundtrack, supports playback and bounded seeking', (
    tester,
  ) async {
    final platform = _AudioVideoPlatform();
    VideoPlayerPlatform.instance = platform;
    final audio = Astara3dAudioController();

    await audio.setActive(true);
    expect(audio.isInitialized, isTrue);
    expect(platform.looping, isTrue);
    expect(platform.volume, 0.45);

    await audio.play();
    expect(audio.isPlaying, isTrue);
    await audio.seekTo(const Duration(seconds: 20));
    expect(platform.lastSeek, const Duration(seconds: 8));
    await audio.pause();
    expect(audio.isPlaying, isFalse);
    await audio.close();
  });

  testWidgets('opening cue follows playback and seeking cancels the one-shot', (
    tester,
  ) async {
    final platform = _AudioVideoPlatform();
    VideoPlayerPlatform.instance = platform;
    final audio = Astara3dAudioController();

    await audio.setActive(true);
    await audio.playOpeningCue();
    expect(
      platform.created,
      1,
      reason: 'a paused cue request should be ignored',
    );

    await audio.play();
    await audio.playOpeningCue();
    expect(platform.created, 2);
    expect(platform.playingPlayers, {1, 2});

    await audio.pause();
    expect(platform.playingPlayers, isEmpty);

    await audio.play();
    expect(platform.playingPlayers, {1, 2});

    await audio.seekTo(const Duration(seconds: 20));
    expect(platform.lastSeekByPlayer[1], const Duration(seconds: 8));
    expect(platform.playingPlayers, {
      1,
    }, reason: 'the one-shot must stop on film seek');

    await audio.close();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    expect(platform.disposed, 2);
  });

  testWidgets('ignores opening cue requests while the app is backgrounded', (
    tester,
  ) async {
    final platform = _AudioVideoPlatform();
    VideoPlayerPlatform.instance = platform;
    final audio = Astara3dAudioController();

    await audio.setActive(true);
    await audio.play();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    expect(platform.playingPlayers, isEmpty);

    await audio.playOpeningCue();
    expect(platform.created, 1);

    await audio.close();
  });

  testWidgets('pauses in background, resumes, then stops off-tab', (
    tester,
  ) async {
    final platform = _AudioVideoPlatform();
    VideoPlayerPlatform.instance = platform;
    final audio = Astara3dAudioController();

    await audio.setActive(true);
    await audio.play();
    await audio.playOpeningCue();
    expect(platform.playingPlayers, {1, 2});

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(platform.playingPlayers, isEmpty);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(platform.playingPlayers, {1, 2});

    await audio.setActive(false);
    expect(audio.isInitialized, isTrue);
    expect(platform.playingPlayers, isEmpty);
    expect(platform.disposed, 0);

    tester.binding.handleMemoryPressure();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    expect(audio.isInitialized, isFalse);
    expect(platform.disposed, 2);
    await audio.close();
  });
}

class _AudioVideoPlatform extends VideoPlayerPlatform {
  int created = 0;
  int disposed = 0;
  final playingByPlayer = <int, bool>{};
  final loopingByPlayer = <int, bool>{};
  final volumeByPlayer = <int, double>{};
  final lastSeekByPlayer = <int, Duration>{};

  Set<int> get playingPlayers => {
    for (final entry in playingByPlayer.entries)
      if (entry.value) entry.key,
  };

  bool get playing => playingPlayers.isNotEmpty;
  bool get looping => loopingByPlayer[1] ?? false;
  double get volume => volumeByPlayer[1] ?? 1;
  Duration? get lastSeek => lastSeekByPlayer[1];

  @override
  Future<void> init() async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    final playerId = ++created;
    playingByPlayer[playerId] = false;
    return playerId;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => Stream.value(
    VideoEvent(
      eventType: VideoEventType.initialized,
      duration: const Duration(seconds: 12),
      size: Size.zero,
    ),
  );

  @override
  Future<void> dispose(int playerId) async {
    disposed++;
    playingByPlayer[playerId] = false;
  }

  @override
  Future<void> play(int playerId) async {
    playingByPlayer[playerId] = true;
  }

  @override
  Future<void> pause(int playerId) async {
    playingByPlayer[playerId] = false;
  }

  @override
  Future<void> setLooping(int playerId, bool looping) async {
    loopingByPlayer[playerId] = looping;
  }

  @override
  Future<void> setVolume(int playerId, double volume) async {
    volumeByPlayer[playerId] = volume;
  }

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Future<void> setAllowBackgroundPlayback(bool value) async {}

  @override
  Future<void> setMixWithOthers(bool value) async {}

  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;

  @override
  Future<void> seekTo(int playerId, Duration position) async {
    lastSeekByPlayer[playerId] = position;
  }

  @override
  Widget buildViewWithOptions(VideoViewOptions options) => const SizedBox();
}
