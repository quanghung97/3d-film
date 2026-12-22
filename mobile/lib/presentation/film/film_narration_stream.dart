part of 'film_narration_controller.dart';

typedef _FilmAudioPart = ({
  File file,
  String id,
  double start,
  double duration,
  double speechDuration,
});

/// The exact timing of the Film readings synthesized so far.
final class _FilmNarrationStream {
  _FilmNarrationStream({
    required this.filmId,
    required this.readingCount,
    required this.openingDuration,
    required this.closingDuration,
    required this.engine,
  });

  final String filmId;
  final int readingCount;
  final double openingDuration;
  final double closingDuration;
  final String? engine;
  final parts = <_FilmAudioPart>[];
  bool cacheable = true;
  late final Future<void> Function() generateNext;
  late final Future<void> Function() finish;

  bool get needsMore => parts.length < readingCount;
  double get end =>
      parts.isEmpty ? openingDuration : parts.last.start + parts.last.duration;

  Map<String, Object> get plan => {
    'filmId': filmId,
    if (engine != null && cacheable) 'voiceEngine': engine!,
    if (needsMore) 'streaming': true,
    'openingDuration': openingDuration,
    'closingDuration': needsMore ? 0.0 : closingDuration,
    'totalDuration': end + (needsMore ? 0 : closingDuration),
    'segments': [
      for (final part in parts)
        {
          'id': part.id,
          'start': part.start,
          'speechDuration': part.speechDuration,
          'duration': part.duration,
        },
    ],
  };
}

/// The player's current range of a progressively generated Film.
final class _FilmStreamPlayback {
  _FilmStreamPlayback(
    this.stream, {
    required this.first,
    required this.end,
    this.clip = false,
  });

  final _FilmNarrationStream stream;
  final int first;
  final int end;
  final bool clip;
  int loaded = 0;
  bool wantsPlay = false;

  int get available => min(end, stream.parts.length) - first;
  double get clockOffset => clip ? stream.parts[first].start : 0;

  double startAt(int index) => stream.parts[first + index].start - clockOffset;

  double durationAt(int index) {
    final absolute = index + first;
    return stream.parts[absolute].duration +
        (!clip && absolute == stream.readingCount - 1
            ? stream.closingDuration
            : 0);
  }

  ({int index, Duration position}) locate(double seconds) {
    var index = available - 1;
    while (index > 0 && seconds < startAt(index)) {
      index--;
    }
    final position = (seconds - startAt(index)).clamp(0, durationAt(index));
    return (
      index: index,
      position: Duration(microseconds: (position * 1000000).round()),
    );
  }

  AudioSource sourceAt(int index) {
    final absolute = first + index;
    final source = AudioSource.file(stream.parts[absolute].file.path);
    if (!clip ||
        absolute != stream.readingCount - 1 ||
        stream.closingDuration == 0) {
      return source;
    }
    return ClippingAudioSource(
      child: source,
      end: Duration(microseconds: (durationAt(index) * 1000000).round()),
    );
  }
}
