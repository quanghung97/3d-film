import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/onboarding/models/birth_place_response.dart';

void main() {
  test('parses the backend birthplace result and maps it to the domain', () {
    final response = BirthPlaceResponse.fromJson({
      'placeId': 19446790,
      'displayName': 'Tiên Điền, Hà Tĩnh, Việt Nam',
      'latitude': 18.6591211,
      'longitude': 105.7951974,
      'timezone': 'Asia/Ho_Chi_Minh',
      'city': 'Tiên Điền',
      'country': 'Việt Nam',
    });

    expect(response.toEntity().placeId, 19446790);
    expect(response.toEntity().displayName, 'Tiên Điền, Hà Tĩnh, Việt Nam');
    expect(response.toEntity().latitude, 18.6591211);
    expect(response.toEntity().longitude, 105.7951974);
    expect(response.toEntity().timezone, 'Asia/Ho_Chi_Minh');
    expect(response.toEntity().city, 'Tiên Điền');
  });
}
