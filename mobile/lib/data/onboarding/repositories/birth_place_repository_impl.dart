import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/data/onboarding/apis/birth_place_api.dart';
import 'package:lifelight/data/onboarding/models/birth_place_response.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/domain/onboarding/i_birth_place_repository.dart';

/// Backend-backed implementation of the birth-place search contract.
@LazySingleton(as: IBirthPlaceRepository)
class BirthPlaceRepositoryImpl implements IBirthPlaceRepository {
  BirthPlaceRepositoryImpl(this._api);

  final BirthPlaceApi _api;

  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) async {
    try {
      final response = (await _api.search(query: query.trim())).requireData();
      return response.map((place) => place.toEntity()).toList();
    } catch (e, st) {
      throw ApiException.error(e, st);
    }
  }
}
