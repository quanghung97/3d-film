import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/presentation/onboarding/carousel/widgets/onboarding_carousel_video.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

void main() {
  for (final unmount in [false, true]) {
    testWidgets(
      'pending initialization releases without play on unmount $unmount',
      (tester) async {
        final platform = _DelayedVideoPlatform();
        VideoPlayerPlatform.instance = platform;
        Future<void> mount(bool active) async {
          await tester.pumpWidget(
            MaterialApp(
              home: OnboardingCarouselVideo(
                key: OnboardingKey.carouselArtwork(0),
                videoReadyKey: OnboardingKey.carouselVideoReady(0),
                asset: 'assets/videos/onboarding_carousel_priest.mp4',
                active: active,
              ),
            ),
          );
          await tester.pump();
        }

        await mount(true);
        expect(platform.created, 1);
        expect(find.byKey(OnboardingKey.carouselVideoReady(0)), findsNothing);
        if (unmount) {
          await tester.pumpWidget(const SizedBox());
        } else {
          await mount(false);
        }
        platform.ready.complete();
        await tester.pump();
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump();
        expect(platform.playing, isFalse);
        expect(platform.disposed, 1);
        expect(find.byKey(OnboardingKey.carouselVideoReady(0)), findsNothing);
        if (!unmount) {
          await mount(true);
          await tester.pump();
          expect(platform.created, 2);
          expect(platform.playing, isTrue);
          expect(
            find.byKey(OnboardingKey.carouselVideoReady(0)),
            findsOneWidget,
          );
          await tester.pumpWidget(const SizedBox());
          await tester.runAsync(() => Future<void>.delayed(Duration.zero));
          expect(platform.disposed, 2);
        }
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('plays only active video, pauses background and disposes', (
    tester,
  ) async {
    final platform = _VideoPlatform();
    VideoPlayerPlatform.instance = platform;
    Future<void> mount(bool active) async {
      await tester.pumpWidget(
        MaterialApp(
          home: OnboardingCarouselVideo(
            key: OnboardingKey.carouselArtwork(0),
            asset: 'assets/videos/onboarding_carousel_priest.mp4',
            active: active,
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    await mount(false);
    expect(platform.created, 0);
    await mount(true);
    expect(platform.created, 1);
    expect(platform.playing, isTrue);
    expect(platform.looping, isTrue);
    expect(platform.volume, 0);
    expect(find.byKey(OnboardingKey.carouselArtwork(0)), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(platform.playing, isFalse);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(platform.playing, isTrue);
    await mount(false);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    expect(platform.playing, isFalse);
    expect(platform.disposed, 1);
    await tester.pumpWidget(const SizedBox());
  });
}

class _DelayedVideoPlatform extends _VideoPlatform {
  final ready = Completer<void>();

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) async* {
    await ready.future;
    yield VideoEvent(
      eventType: VideoEventType.initialized,
      duration: const Duration(seconds: 12),
      size: const Size(720, 1280),
    );
  }
}

class _VideoPlatform extends VideoPlayerPlatform {
  int created = 0;
  int disposed = 0;
  bool playing = false;
  bool looping = false;
  double volume = 1;
  @override
  Future<void> init() async {}
  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async =>
      ++created;
  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => Stream.value(
    VideoEvent(
      eventType: VideoEventType.initialized,
      duration: const Duration(seconds: 12),
      size: const Size(540, 960),
    ),
  );
  @override
  Future<void> dispose(int playerId) async {
    disposed++;
    playing = false;
  }

  @override
  Future<void> play(int playerId) async {
    playing = true;
  }

  @override
  Future<void> pause(int playerId) async {
    playing = false;
  }

  @override
  Future<void> setLooping(int playerId, bool looping) async {
    this.looping = looping;
  }

  @override
  Future<void> setVolume(int playerId, double volume) async {
    this.volume = volume;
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
  Widget buildViewWithOptions(VideoViewOptions options) => const SizedBox();
}
