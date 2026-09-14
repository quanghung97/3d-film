import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';

abstract interface class IAskRepository {
  Future<List<AskTurnEntity>> getTurns();

  Future<AskTurnEntity> submitTurn(String question);
}
