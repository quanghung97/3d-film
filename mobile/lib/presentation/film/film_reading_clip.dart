part of 'film_narration_controller.dart';

/// One Explore script. During the first pass the player advances between
/// sentence WAVs; subsequent passes use their joined WAV and the same offsets.
final class _ReadingClip {
  _ReadingClip(this.file, this.plan, {this.sentences = const []});

  final File file;
  final Map<String, Object> plan;
  final List<String> sentences;
  final parts = <File>[];
  final starts = <double>[];
  double speech = 0;
  bool cacheable = true;
  bool joined = false;
  late final Future<void> Function() generateNext;
  late final Future<void> Function() finish;

  bool get needsMore => parts.length < sentences.length;
  bool get streaming => sentences.isNotEmpty && !joined;
  File get first => streaming ? parts.first : file;

  void add(File part, double duration) {
    starts.add(speech);
    parts.add(part);
    speech += duration;
  }

  int? sentenceAt(double seconds) {
    final offsets = plan['sentenceStarts'] as List?;
    return offsets?.lastIndexWhere((start) => (start as num) <= seconds);
  }

  Future<void> removeExcept(Uri? playing) async {
    for (final item in [file, ...parts]) {
      if (item.uri != playing) await item.delete().catchError((_) => item);
    }
  }
}
