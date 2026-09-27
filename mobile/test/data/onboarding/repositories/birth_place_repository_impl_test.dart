import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/onboarding/apis/birth_place_api.dart';
import 'package:lifelight/data/onboarding/models/birth_place_response.dart';
import 'package:lifelight/data/onboarding/repositories/birth_place_repository_impl.dart';

void main() {
  test('calls the backend birthplace search and maps results', () async {
    final api = _RecordingBirthPlaceApi();
    final repository = BirthPlaceRepositoryImpl(api);

    final results = await repository.searchCities(' Tiên Điền ');

    expect(api.query, 'Tiên Điền');
    expect(results.single.displayName, 'Tiên Điền, Hà Tĩnh, Việt Nam');
    expect(results.single.latitude, 18.6591211);
    expect(results.single.longitude, 105.7951974);
    expect(results.single.city, 'Tiên Điền');
    expect(results.single.country, 'Việt Nam');
  });

  test('wraps transport failures in a typed AppFailure', () async {
    final repository = BirthPlaceRepositoryImpl(
      _RecordingBirthPlaceApi()..error = StateError('offline'),
    );

    await expectLater(
      repository.searchCities('Hà Nội'),
      throwsA(allOf(isA<AppFailure>(), isNot(isA<ApiException>()))),
    );
  });
}

final class _RecordingBirthPlaceApi implements BirthPlaceApi {
  String? query;
  Object? error;

  @override
  Future<ApiResponse<List<BirthPlaceResponse>>> search({
    required String query,
  }) async {
    this.query = query;
    if (error != null) throw error!;

    return ApiResponse(
      success: true,
      message: 'OK',
      data: [
        BirthPlaceResponse.fromJson({
          'placeId': 19446790,
          'displayName': 'Tiên Điền, Hà Tĩnh, Việt Nam',
          'latitude': 18.6591211,
          'longitude': 105.7951974,
          'city': 'Tiên Điền',
          'country': 'Việt Nam',
        }),
      ],
    );
  }
}
