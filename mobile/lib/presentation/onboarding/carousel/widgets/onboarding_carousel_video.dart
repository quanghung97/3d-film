import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Decorative, muted artwork with at most one native player per visible slide.
class OnboardingCarouselVideo extends StatefulWidget {
  const OnboardingCarouselVideo({
    required this.asset,
    required this.active,
    this.scale = 1,
    this.alignment = Alignment.center,
    this.videoReadyKey,
    super.key,
  });

  final String asset;
  final bool active;
  final double scale;
  final Alignment alignment;
  final Key? videoReadyKey;

  @override
  State<OnboardingCarouselVideo> createState() =>
      _OnboardingCarouselVideoState();
}

class _OnboardingCarouselVideoState extends State<OnboardingCarouselVideo>
    with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  Future<void> _operations = Future<void>.value();
  bool _disposed = false;
  AppLifecycleState? _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = WidgetsBinding.instance.lifecycleState;
    WidgetsBinding.instance.addObserver(this);
    _scheduleSync();
  }

  // Serialize initialization, commands and release. A swipe during native
  // initialization must release that player before a replacement is created.
  void _scheduleSync() {
    _operations = _operations.then((_) => _sync()).catchError((Object error) {
      // Artwork is decorative: a platform failure must not break onboarding.
      if (!_disposed && mounted) setState(() {});
    });
  }

  bool get _shouldPlay =>
      !_disposed &&
      widget.active &&
      (_lifecycle == null || _lifecycle == AppLifecycleState.resumed);

  Future<void> _release() async {
    final controller = _controller;
    _controller = null;
    if (controller != null) {
      await controller.dispose();
    }
  }

  Future<void> _sync() async {
    if (_disposed || !widget.active) {
      await _release();
      return;
    }
    if (_controller != null && _controller!.dataSource != widget.asset) {
      await _release();
    }
    var controller = _controller;
    if (controller == null) {
      controller = VideoPlayerController.asset(
        widget.asset,
        videoPlayerOptions: VideoPlayerOptions(
          mixWithOthers: true,
          preventsDisplaySleepDuringVideoPlayback: false,
        ),
      );
      _controller = controller;
      try {
        await controller.initialize();
        if (_disposed ||
            !widget.active ||
            controller.dataSource != widget.asset) {
          await _release();
          return;
        }
        await controller.setVolume(0);
        await controller.setLooping(true);
        if (mounted && !_disposed) setState(() {});
      } catch (_) {
        await _release();
        rethrow;
      }
    }
    if (_shouldPlay) {
      await controller.play();
    } else {
      await controller.pause();
    }
  }

  @override
  void didUpdateWidget(covariant OnboardingCarouselVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active != oldWidget.active || widget.asset != oldWidget.asset) {
      _scheduleSync();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycle = state;
    _scheduleSync();
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _scheduleSync();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (!widget.active ||
        controller == null ||
        !controller.value.isInitialized) {
      return const SizedBox.expand();
    }
    // Decoded media dimensions are measured pixels, not design-space values.
    // Scale the cover crop within the frame; the fade uses the original bounds.
    return ExcludeSemantics(
      child: ClipRect(
        child: Transform.scale(
          scale: widget.scale,
          alignment: widget.alignment,
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: controller.value.size.width,
              height: controller.value.size.height,
              child: VideoPlayer(controller, key: widget.videoReadyKey),
            ),
          ),
        ),
      ),
    );
  }
}
