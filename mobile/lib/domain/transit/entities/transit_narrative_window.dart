import 'package:meta/meta.dart';

/// The period described by a card's reading, distinct from its sort milestone.
@immutable
final class TransitNarrativeWindow {
  const TransitNarrativeWindow({
    this.startAtUtc,
    this.startAtLocal,
    this.endAtUtc,
    this.endAtLocal,
    this.precision,
    this.role,
  });

  final DateTime? startAtUtc;
  final String? startAtLocal;
  final DateTime? endAtUtc;
  final String? endAtLocal;
  final String? precision;
  final String? role;

  @override
  bool operator ==(Object other) =>
      other is TransitNarrativeWindow &&
      startAtUtc == other.startAtUtc &&
      startAtLocal == other.startAtLocal &&
      endAtUtc == other.endAtUtc &&
      endAtLocal == other.endAtLocal &&
      precision == other.precision &&
      role == other.role;

  @override
  int get hashCode => Object.hash(
    startAtUtc,
    startAtLocal,
    endAtUtc,
    endAtLocal,
    precision,
    role,
  );
}
