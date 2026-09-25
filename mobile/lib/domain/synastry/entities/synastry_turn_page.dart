import 'synastry_turn.dart';

/// Offset-paginated Synastry turns, newest first.
final class SynastryTurnPage {
  const SynastryTurnPage({required this.turns, required this.hasNextPage});

  final List<SynastryTurn> turns;
  final bool hasNextPage;
}
