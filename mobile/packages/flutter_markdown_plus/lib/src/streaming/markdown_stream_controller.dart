// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// Paces the reveal of streamed markdown text.
///
/// Network chunks arrive in bursts — forty characters, a pause, then a hundred
/// and twenty. Rendering each burst on arrival makes the text lurch in time
/// with the connection. This controller decouples the two: chunks land in a
/// buffer, and a ticker reveals them at a steady cadence, so the reader sees an
/// even flow regardless of how the bytes actually arrived.
///
/// Feed it either delta chunks ([append] or [attach]) or a full text that grows
/// between builds ([setText]). Listen for reveal progress via [visibleText].
class MarkdownStreamController extends ChangeNotifier {
  /// Creates a controller that reveals text on a steady cadence.
  ///
  /// [charsPerTick] and [tickInterval] set the base speed; the reveal
  /// accelerates on its own when the buffer runs far ahead.
  MarkdownStreamController({
    required TickerProvider vsync,
    int charsPerTick = 2,
    Duration tickInterval = const Duration(milliseconds: 100),
  })  : assert(charsPerTick > 0, 'charsPerTick must be positive'),
        assert(tickInterval > Duration.zero, 'tickInterval must be positive'),
        _charsPerTick = charsPerTick,
        _tickInterval = tickInterval {
    _ticker = vsync.createTicker(_onTick);
  }

  /// Characters revealed per tick at the base cadence.
  int get charsPerTick => _charsPerTick;
  int _charsPerTick;

  /// Delay between two reveals.
  Duration get tickInterval => _tickInterval;
  Duration _tickInterval;

  late final Ticker _ticker;
  StreamSubscription<String>? _subscription;

  /// Everything received so far, revealed or not.
  String _buffer = '';

  /// How much of [_buffer] is currently visible.
  int _revealed = 0;

  /// Reveal steps already applied since the ticker started. Counting steps
  /// rather than comparing timestamps keeps the cadence correct when the frame
  /// rate differs from [tickInterval], and lets a long frame catch up in one go
  /// instead of silently dropping the reveals it slept through.
  int _stepsApplied = 0;

  /// Elapsed time at the ticker's first callback.
  ///
  /// A ticker started outside a frame reports zero there, while one started
  /// during a frame — from `initState`, say — already reports a full interval.
  /// Anchoring to whatever the first callback says makes the opening reveal one
  /// step in both cases instead of two.
  Duration? _origin;

  /// The portion of the buffer revealed so far.
  String get visibleText => _buffer.substring(0, _revealed);

  /// Whether text is still being revealed.
  bool get isStreaming => _ticker.isActive;

  /// Whether everything received so far has been revealed.
  bool get isComplete => _revealed >= _buffer.length;

  /// Adds a chunk to the pending buffer and resumes revealing.
  void append(String chunk) {
    if (chunk.isEmpty) {
      return;
    }
    _buffer += chunk;
    _start();
  }

  /// Replaces the full target text.
  ///
  /// When [text] extends what was already received — the usual case for a
  /// BLoC that re-emits a growing answer — the revealed prefix is kept and
  /// only the new tail is queued. Any other change is treated as a new
  /// message and restarts the reveal.
  void setText(String text) {
    if (text == _buffer) {
      return;
    }
    if (text.startsWith(_buffer)) {
      _buffer = text;
      _start();
      return;
    }

    _stop();
    _buffer = text;
    _revealed = 0;
    _stepsApplied = 0;
    _origin = null;
    notifyListeners();
    _start();
  }

  /// Updates the reveal pace without changing its text buffer or subscription.
  void updatePacing({required int charsPerTick, required Duration tickInterval}) {
    assert(charsPerTick > 0, 'charsPerTick must be positive');
    assert(tickInterval > Duration.zero, 'tickInterval must be positive');
    _charsPerTick = charsPerTick;
    _tickInterval = tickInterval;
    _stepsApplied = 0;
    _origin = null;
  }

  /// Clears the current message and detaches any active chunk source.
  void reset() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    _stop();
    _buffer = '';
    _revealed = 0;
    _stepsApplied = 0;
    _origin = null;
    notifyListeners();
  }

  /// Consumes chunks from [source], replacing any previously attached stream.
  ///
  /// [onDone] is called after the source closes, even when all buffered text was
  /// revealed before the transport completed.
  void attach(Stream<String> source, {VoidCallback? onDone}) {
    unawaited(_subscription?.cancel());
    _subscription = source.listen(append, onDone: onDone);
  }

  /// Reveals all pending text immediately.
  ///
  /// Used when the reader taps to skip ahead, and when a screen needs the
  /// final text without waiting out the animation.
  void skipToEnd() {
    _stop();
    if (isComplete) {
      return;
    }
    _revealed = _buffer.length;
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    _ticker.dispose();
    super.dispose();
  }

  void _start() {
    if (isComplete || _ticker.isActive) {
      return;
    }
    // Ticker elapsed time restarts, so the step count and anchor must too.
    _stepsApplied = 0;
    _origin = null;
    _ticker.start();
  }

  void _stop() {
    if (_ticker.isActive) {
      _ticker.stop();
    }
  }

  void _onTick(Duration elapsed) {
    final Duration origin = _origin ??= elapsed;
    // The first callback already owes one reveal, hence the +1.
    final int due = (elapsed - origin).inMicroseconds ~/ tickInterval.inMicroseconds + 1;
    final int steps = due - _stepsApplied;
    if (steps <= 0) {
      return;
    }
    _stepsApplied = due;

    int revealed = _revealed;
    for (int i = 0; i < steps && revealed < _buffer.length; i++) {
      revealed = math.min(_buffer.length, revealed + _revealStep(revealed));
    }
    _revealed = revealed;

    if (isComplete) {
      _stop();
    }
    notifyListeners();
  }

  /// How many characters to reveal this tick.
  ///
  /// A long answer can arrive faster than the base cadence drains it, leaving
  /// the reader watching a typewriter minutes behind a response that already
  /// finished. Scaling the step by the backlog keeps the delay bounded while
  /// preserving the character-by-character feel.
  int _revealStep(int revealed) {
    final int pending = _buffer.length - revealed;
    final int catchUp = (pending / _catchUpDivisor).ceil();
    return math.max(charsPerTick, catchUp);
  }

  /// Backlog is drained over roughly this many ticks when running behind.
  static const int _catchUpDivisor = 24;
}
