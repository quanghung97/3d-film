import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/data/transit/apis/transit_api.dart';
import 'package:lifelight/data/transit/models/responses/transit_news_response.dart';
import 'package:lifelight/domain/transit/entities/transit_feed.dart';
import 'package:lifelight/domain/transit/i_transit_repository.dart';

@LazySingleton(as: ITransitRepository)
class TransitRepositoryImpl implements ITransitRepository {
  TransitRepositoryImpl(this._api);

  final TransitApi _api;

  @override
  Future<TransitFeed> loadLatest(AstrologyMode mode) async {
    try {
      final response = (await _api.getLatest(mode.wireValue)).requireData();
      return TransitFeed(
        events: response.toEntities(),
        aspects: response.toAspects(),
      );
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }
}
