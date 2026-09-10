import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/onboarding/apis/nominatim_api.dart';
import 'package:lifelight/data/onboarding/models/nominatim_place_response.dart';
import 'package:lifelight/data/onboarding/repositories/birth_place_repository_impl.dart';

void main() {
  test(
    'sends the exact Nominatim city-search contract and maps results',
    () async {
      final api = _RecordingNominatimApi();
      final repository = BirthPlaceRepositoryImpl(api);

      final results = await repository.searchCities(' Ho Chi Minh ');

      expect(api.query, 'Ho Chi Minh');
      expect(api.format, 'json');
      expect(api.addressDetails, 1);
      expect(api.limit, 7);
      expect(api.featureType, 'city');
      expect(api.acceptLanguage, 'vi,en');
      expect(results.single.displayName, 'Ho Chi Minh, Vietnam');
    },
  );

  test('wraps transport failures in ApiException', () async {
    final repository = BirthPlaceRepositoryImpl(
      _RecordingNominatimApi()..error = StateError('offline'),
    );

    await expectLater(
      repository.searchCities('Hanoi'),
      throwsA(isA<ApiException>()),
    );
  });
}

final class _RecordingNominatimApi implements NominatimApi {
  String? query;
  String? format;
  int? addressDetails;
  int? limit;
  String? featureType;
  String? acceptLanguage;
  Object? error;

  @override
  Future<List<NominatimPlaceResponse>> search({
    required String query,
    required String format,
    required int addressDetails,
    required int limit,
    required String featureType,
    required String acceptLanguage,
  }) async {
    this.query = query;
    this.format = format;
    this.addressDetails = addressDetails;
    this.limit = limit;
    this.featureType = featureType;
    this.acceptLanguage = acceptLanguage;
    if (error != null) throw error!;

    return [
      NominatimPlaceResponse.fromJson({
        'place_id': 1,
        'display_name': 'Ho Chi Minh, Vietnam',
        'lat': '10.8231',
        'lon': '106.6297',
        'address': {'city': 'Ho Chi Minh City', 'country': 'Vietnam'},
      }),
    ];
  }
}
