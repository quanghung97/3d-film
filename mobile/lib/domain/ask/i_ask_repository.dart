import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_page_entity.dart';

abstract interface class IAskRepository {
  static const defaultPageSize = 20;

  Future<AskTurnPageEntity> getTurns({
    int page = 1,
    int limit = defaultPageSize,
  });

  Future<AskTurnEntity> openTurn(String turnId);

  Future<AskTurnEntity> submitTurn(String question);
}
