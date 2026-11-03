import 'package:astara/data/core/failures/repository_failure_guard.dart';
import 'package:injectable/injectable.dart';
import 'package:astara/data/core/api_response_extensions.dart';
import 'package:astara/data/transit/apis/transit_api.dart';
import 'package:astara/data/transit/models/responses/upcoming_transits_response.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/domain/transit/i_transit_repository.dart';

@LazySingleton(as: ITransitRepository)
class TransitRepositoryImpl implements ITransitRepository {
  TransitRepositoryImpl(this._api);

  final TransitApi _api;

  @override
  Future<List<TransitEvent>> loadUpcoming({required String languageCode}) =>
      guardFailure(
        () async => (await _api.getUpcomingTransits(
          languageCode,
        )).requireData().toEntities(),
      );
}
