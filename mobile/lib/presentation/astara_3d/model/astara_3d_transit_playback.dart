import 'dart:async';

import 'package:astara/presentation/astara_3d/model/astara_3d_transit_snapshots.dart';
import 'package:flutter/foundation.dart';

/// Playback state for the demo's bounded transit snapshot timeline.
final class Astara3dTransitPlayback extends ChangeNotifier {
  Astara3dTransitPlayback({
    required this.snapshots,
    required DateTime initial,
    Duration Function()? timeSource,
  }) : _timeSource = timeSource ?? _monotonicTimeSource(),
       _position = initial.toUtc() {
    if (snapshots.start == null || snapshots.end == null) {
      throw ArgumentError.value(snapshots, 'snapshots', 'must not be empty');
    }
    _position = _clamp(_position);
    _anchor = _position;
  }

  final Astara3dTransitSnapshots snapshots;
  final Duration Function() _timeSource;
  late DateTime _anchor;
  late Duration _anchorTime;
  DateTime _position;
  int _daysPerSecond = 7;
  Timer? _timer;

  DateTime get position => _position;
  int get daysPerSecond => _daysPerSecond;
  bool get playing => _timer != null;

  void play() {
    if (playing) return;
    if (!_position.isBefore(snapshots.end!)) _position = snapshots.start!;
    _reanchor();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
    notifyListeners();
  }

  void pause() {
    if (!playing) return;
    _tick();
    _timer?.cancel();
    _timer = null;
    notifyListeners();
  }

  void seek(DateTime instant) {
    _position = _clamp(instant.toUtc());
    if (playing) _reanchor();
    notifyListeners();
  }

  void setSpeed(int daysPerSecond) {
    if (!const {1, 7, 30}.contains(daysPerSecond)) {
      throw ArgumentError.value(daysPerSecond, 'daysPerSecond');
    }
    if (playing) _tick();
    _daysPerSecond = daysPerSecond;
    if (playing) _reanchor();
    notifyListeners();
  }

  void _tick() {
    if (!playing) return;
    final elapsed = _timeSource() - _anchorTime;
    final elapsedMicros = elapsed.isNegative ? 0 : elapsed.inMicroseconds;
    final remaining = snapshots.end!.difference(_anchor).inMicroseconds;
    final elapsedDays =
        elapsedMicros / Duration.microsecondsPerSecond * _daysPerSecond;
    if (elapsedDays >= remaining / Duration.microsecondsPerDay) {
      _position = snapshots.end!;
      _timer?.cancel();
      _timer = null;
    } else {
      _position = _anchor.add(
        Duration(
          microseconds: (elapsedDays * Duration.microsecondsPerDay).round(),
        ),
      );
    }
    notifyListeners();
  }

  void _reanchor() {
    _anchor = _position;
    _anchorTime = _timeSource();
  }

  DateTime _clamp(DateTime instant) {
    if (instant.isBefore(snapshots.start!)) return snapshots.start!;
    if (instant.isAfter(snapshots.end!)) return snapshots.end!;
    return instant;
  }

  static Duration Function() _monotonicTimeSource() {
    final watch = Stopwatch()..start();
    return () => watch.elapsed;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }
}
