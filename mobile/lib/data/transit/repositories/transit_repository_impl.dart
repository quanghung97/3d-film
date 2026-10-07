import 'package:lifelight/data/core/failures/repository_failure_guard.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/data/transit/apis/transit_api.dart';
import 'package:lifelight/data/transit/models/responses/transit_news_response.dart';
import 'package:lifelight/data/transit/models/responses/upcoming_transits_response.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/entities/transit_feed.dart';
import 'package:lifelight/domain/transit/i_transit_repository.dart';

@LazySingleton(as: ITransitRepository)
class TransitRepositoryImpl implements ITransitRepository {
  TransitRepositoryImpl(this._api);

  final TransitApi _api;

  @override
  Future<TransitFeed> loadLatest(AstrologyMode mode) async =>
      guardFailure(() async {
        final response = (await _api.getLatest(mode.wireValue)).requireData();
        return TransitFeed(
          events: response.toEntities(),
          aspects: response.toAspects(),
        );
      });

  @override
  Future<List<TransitEvent>> loadUpcoming({required String languageCode}) =>
      guardFailure(
        () async => (await _api.getUpcomingTransits(
          languageCode,
        )).requireData().toEntities(),
      );
}
