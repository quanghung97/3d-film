import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/onboarding/apis/nominatim_api.dart';
import 'package:lifelight/data/onboarding/models/nominatim_place_response.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/domain/onboarding/i_birth_place_repository.dart';

/// Nominatim-backed implementation of the birth-place search contract.
@LazySingleton(as: IBirthPlaceRepository)
class BirthPlaceRepositoryImpl implements IBirthPlaceRepository {
  BirthPlaceRepositoryImpl(this._api);

  final NominatimApi _api;

  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) async {
    try {
      final responses = await _api.search(
        query: query.trim(),
        format: 'json',
        addressDetails: 1,
        limit: 7,
        featureType: 'city',
        acceptLanguage: 'vi,en',
      );
      return responses.map((response) => response.toEntity()).toList();
    } catch (e, st) {
      throw ApiException.error(e, st);
    }
  }
}
