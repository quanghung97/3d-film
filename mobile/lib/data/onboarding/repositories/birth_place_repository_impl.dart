import 'package:injectable/injectable.dart';
import 'package:astara/data/core/failures/repository_failure_guard.dart';
import 'package:astara/data/onboarding/apis/birth_place_api.dart';
import 'package:astara/data/onboarding/models/birth_place_response.dart';
import 'package:astara/domain/onboarding/entities/birth_place_entity.dart';
import 'package:astara/domain/onboarding/i_birth_place_repository.dart';

/// Searches the public geocoder and returns normalized birthplace candidates.
@LazySingleton(as: IBirthPlaceRepository)
class BirthPlaceRepositoryImpl implements IBirthPlaceRepository {
  BirthPlaceRepositoryImpl(this._api);

  final BirthPlaceApi _api;

  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) async =>
      guardFailure(() async {
        final response = await _api.search(query: query.trim());
        return response.features.map((place) => place.toEntity()).toList();
      });
}
