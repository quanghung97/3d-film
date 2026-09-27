import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';

/// Searches geocoded cities for the onboarding birth chart.
abstract interface class IBirthPlaceRepository {
  /// Returns city candidates for [query], or throws an `AppFailure` on failure.
  Future<List<BirthPlaceEntity>> searchCities(String query);
}
