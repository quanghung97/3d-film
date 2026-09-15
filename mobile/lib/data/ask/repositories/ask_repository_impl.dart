import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/ask/apis/ask_api.dart';
import 'package:lifelight/data/ask/models/requests/create_ask_turn_request.dart';
import 'package:lifelight/data/ask/models/responses/ask_turn_response.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_page_entity.dart';
import 'package:lifelight/domain/ask/i_ask_repository.dart';

@LazySingleton(as: IAskRepository)
class AskRepositoryImpl implements IAskRepository {
  AskRepositoryImpl(this._api);

  final AskApi _api;

  @override
  Future<AskTurnPageEntity> getTurns({
    int page = 1,
    int limit = IAskRepository.defaultPageSize,
  }) async {
    try {
      final response = await _api.getTurns(page: page, limit: limit);
      return AskTurnPageEntity(
        turns: response
            .requireData()
            .map((turn) => turn.toEntity())
            .toList(growable: false),
        hasNextPage: response.meta?.hasNextPage ?? false,
      );
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<AskTurnEntity> openTurn(String turnId) async {
    try {
      return (await _api.openTurn(turnId)).requireData().toEntity();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<AskTurnEntity> submitTurn(String question) async {
    try {
      return (await _api.submitTurn(
        CreateAskTurnRequest(question: question),
      )).requireData().toEntity();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }
}
