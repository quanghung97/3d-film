import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';

/// One offset-paginated page of Ask turns returned by the repository.
class AskTurnPageEntity {
  const AskTurnPageEntity({required this.turns, required this.hasNextPage});

  /// Turns in newest-first order for the requested page.
  final List<AskTurnEntity> turns;

  /// Whether the server has another page after this one.
  final bool hasNextPage;
}
