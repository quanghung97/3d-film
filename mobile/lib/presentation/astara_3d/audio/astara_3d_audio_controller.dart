import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:video_player/video_player.dart';

/// Owns the ambient audio used by the Astara 3D film.
///
/// The existing `video_player` plugin can play an audio-only M4A asset, so the
/// 3D feature does not need a second native media dependency.
class Astara3dAudioController extends ChangeNotifier
    with WidgetsBindingObserver {
  Astara3dAudioController({this.assetPath = soundtrackAsset}) {
    WidgetsBinding.instance.addObserver(this);
    _observingLifecycle = true;
  }

  /// Synthesized, bundled ambience shared by film playback and exploration.
  static const soundtrackAsset = 'assets/astara_3d/cosmic-ambience.m4a';

  /// Short original chime for the first film shot.
  static const openingCueAsset = 'assets/astara_3d/opening-chime.wav';

  static const _openingCueVolume = 0.24;

  /// Bundled M4A/AAC soundtrack asset path.
  final String assetPath;

  VideoPlayerController? _player;
  VideoPlayerController? _openingCuePlayer;
  Future<void> _operations = Future<void>.value();
  Duration _savedPosition = Duration.zero;
  Object? _error;
  bool _active = false;
  bool _wantsPlayback = false;
  bool _openingCueRequested = false;
  bool _disposed = false;
  bool _observingLifecycle = false;
  double _volume = 0.45;

  bool get _isForeground {
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    return lifecycleState == null ||
        lifecycleState == AppLifecycleState.resumed;
  }

  bool get _canPlay => _active && _wantsPlayback && _isForeground && !_disposed;

  /// Whether the native audio stream is initialized.
  bool get isInitialized => _player?.value.isInitialized ?? false;

  /// Whether the soundtrack is currently playing.
  bool get isPlaying => _player?.value.isPlaying ?? false;

  /// Soundtrack duration, or zero until the asset is initialized.
  Duration get duration => _player?.value.duration ?? Duration.zero;

  /// Current soundtrack position, including while its player is released.
  Duration get position => _player?.value.position ?? _savedPosition;

  /// Last native media error, if the player could not initialize or update.
  Object? get error => _error;

  /// Keeps audio initialized while selected and pauses it off-tab.
  Future<void> setActive(bool active) {
    if (_disposed || _active == active) return _operations;
    _active = active;
    return _enqueue(_sync);
  }

  /// Starts playback when the tab and app are both active.
  Future<void> play() {
    if (_disposed) return _operations;
    _wantsPlayback = true;
    return _enqueue(_sync);
  }

  /// Pauses playback and prevents automatic resume until [play] is called.
  Future<void> pause() {
    if (_disposed) return _operations;
    _wantsPlayback = false;
    return _enqueue(_sync);
  }

  /// Seeks within the ambient loop; long film timestamps wrap around it.
  Future<void> seekTo(Duration position) {
    if (_disposed) return _operations;
    _openingCueRequested = false;
    return _enqueue(() async {
      final player = _player;
      final target = _loopPosition(position, player?.value.duration);
      _savedPosition = target;
      if (player != null && player.value.isInitialized) {
        await player.seekTo(target);
      }
      final cuePlayer = _openingCuePlayer;
      if (cuePlayer != null && cuePlayer.value.isPlaying) {
        await cuePlayer.pause();
      }
      _notifyListeners();
    });
  }

  /// Sets the soundtrack volume from silent to full volume.
  Future<void> setVolume(double volume) {
    if (_disposed) return _operations;
    _volume = volume.clamp(0.0, 1.0);
    return _enqueue(() async {
      final player = _player;
      if (player != null && player.value.isInitialized) {
        await player.setVolume(_volume);
      }
      _notifyListeners();
    });
  }

  /// Plays the short opening chime during active film playback.
  Future<void> playOpeningCue() {
    if (!_canPlay || _openingCueRequested) return _operations;
    return _enqueue(_playOpeningCue);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_disposed) _enqueue(_sync);
  }

  @override
  void didHaveMemoryPressure() {
    if (_disposed) return;
    _wantsPlayback = false;
    _openingCueRequested = false;
    _enqueue(_release);
  }

  /// Requests release of the native player and its platform resources.
  Future<void> close() {
    if (_disposed) return _operations;
    _disposed = true;
    if (_observingLifecycle) {
      WidgetsBinding.instance.removeObserver(this);
      _observingLifecycle = false;
    }
    return _enqueue(_release);
  }

  @override
  void dispose() {
    unawaited(close());
    super.dispose();
  }

  Future<void> _sync() async {
    if (_disposed) return;
    if (!_active) {
      await _pausePlayers();
      _notifyListeners();
      return;
    }

    if (!_isForeground) {
      await _pausePlayers();
      _notifyListeners();
      return;
    }

    var player = _player;
    if (player == null) {
      player = VideoPlayerController.asset(
        assetPath,
        videoPlayerOptions: VideoPlayerOptions(
          mixWithOthers: true,
          allowBackgroundPlayback: true,
          preventsDisplaySleepDuringVideoPlayback: false,
        ),
      );
      _player = player;
      player.addListener(_onPlayerChanged);
      try {
        await player.initialize();
        if (_disposed || !_active || !identical(player, _player)) {
          await _release();
          return;
        }
        await player.setLooping(true);
        await player.setVolume(_volume);
        if (_savedPosition > Duration.zero) {
          await player.seekTo(
            _loopPosition(_savedPosition, player.value.duration),
          );
        }
      } catch (error) {
        if (identical(player, _player)) await _release();
        _error = error;
        _notifyListeners();
        return;
      }
    }

    if (_wantsPlayback) {
      await player.play();
      await _syncOpeningCuePlayback();
    } else {
      if (player.value.isPlaying) await player.pause();
      final cuePlayer = _openingCuePlayer;
      if (cuePlayer != null && cuePlayer.value.isPlaying) {
        await cuePlayer.pause();
      }
    }
    _error = null;
    _notifyListeners();
  }

  Future<void> _release() async {
    final player = _player;
    _player = null;
    if (player != null) {
      _savedPosition = player.value.position;
      player.removeListener(_onPlayerChanged);
      unawaited(
        player.dispose().catchError((Object error) {
          _error = error;
          _notifyListeners();
        }),
      );
    }
    _releaseOpeningCuePlayer();
    _notifyListeners();
  }

  Future<void> _playOpeningCue() async {
    if (!_canPlay || _openingCueRequested) return;
    var player = _openingCuePlayer;
    if (player == null) {
      player = VideoPlayerController.asset(
        openingCueAsset,
        videoPlayerOptions: VideoPlayerOptions(
          mixWithOthers: true,
          allowBackgroundPlayback: true,
          preventsDisplaySleepDuringVideoPlayback: false,
        ),
      );
      _openingCuePlayer = player;
      player.addListener(_onOpeningCueChanged);
      try {
        await player.initialize();
        if (!_canPlay || !identical(player, _openingCuePlayer)) {
          _releaseOpeningCuePlayer();
          return;
        }
        await player.setLooping(false);
        await player.setVolume(_openingCueVolume);
      } catch (error) {
        _releaseOpeningCuePlayer();
        _error = error;
        _notifyListeners();
        return;
      }
    }

    if (!_canPlay || !player.value.isInitialized) return;
    await player.seekTo(Duration.zero);
    _openingCueRequested = true;
    await player.play();
    _notifyListeners();
  }

  Future<void> _syncOpeningCuePlayback() async {
    final player = _openingCuePlayer;
    if (!_openingCueRequested ||
        player == null ||
        !player.value.isInitialized) {
      return;
    }
    if (player.value.isCompleted) {
      _openingCueRequested = false;
      return;
    }
    await player.play();
  }

  Future<void> _pausePlayers() async {
    final player = _player;
    if (player != null && player.value.isPlaying) await player.pause();
    final cuePlayer = _openingCuePlayer;
    if (cuePlayer != null && cuePlayer.value.isPlaying) await cuePlayer.pause();
  }

  void _releaseOpeningCuePlayer() {
    final player = _openingCuePlayer;
    _openingCuePlayer = null;
    _openingCueRequested = false;
    if (player == null) return;
    player.removeListener(_onOpeningCueChanged);
    unawaited(
      player.dispose().catchError((Object error) {
        _error = error;
        _notifyListeners();
      }),
    );
  }

  Future<void> _enqueue(Future<void> Function() operation) {
    return _operations = _operations.then((_) async {
      try {
        await operation();
      } catch (error) {
        _error = error;
        _notifyListeners();
      }
    });
  }

  void _onPlayerChanged() {
    if (!_disposed) {
      _savedPosition = _player?.value.position ?? _savedPosition;
      _notifyListeners();
    }
  }

  void _onOpeningCueChanged() {
    if (_openingCuePlayer?.value.isCompleted ?? false) {
      _openingCueRequested = false;
    }
  }

  void _notifyListeners() {
    if (!_disposed) notifyListeners();
  }
}

Duration _loopPosition(Duration position, Duration? duration) {
  if (position <= Duration.zero) return Duration.zero;
  if (duration == null || duration <= Duration.zero) return position;
  return Duration(
    milliseconds: position.inMilliseconds % duration.inMilliseconds,
  );
}
