import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/onboarding/models/nominatim_place_response.dart';

void main() {
  test('parses a Nominatim city result and maps it to the domain place', () {
    final response = NominatimPlaceResponse.fromJson({
      'place_id': 123456,
      'display_name': 'Ho Chi Minh, Vietnam',
      'lat': '10.8231',
      'lon': '106.6297',
      'address': {'city': 'Ho Chi Minh City', 'country': 'Vietnam'},
    });

    final place = response.toEntity();

    expect(place.placeId, 123456);
    expect(place.displayName, 'Ho Chi Minh, Vietnam');
    expect(place.latitude, 10.8231);
    expect(place.longitude, 106.6297);
    expect(place.city, 'Ho Chi Minh City');
    expect(place.country, 'Vietnam');
  });

  test('uses town and village when a city is absent', () {
    final town = NominatimPlaceResponse.fromJson({
      'place_id': 1,
      'display_name': 'Vargarda, Sweden',
      'lat': '58.0333',
      'lon': '12.8092',
      'address': {'town': 'Vargarda'},
    });
    final village = NominatimPlaceResponse.fromJson({
      'place_id': 2,
      'display_name': 'Varadero, Cuba',
      'lat': '23.1547',
      'lon': '-81.2514',
      'address': {'village': 'Varadero'},
    });

    expect(town.toEntity().city, 'Vargarda');
    expect(village.toEntity().city, 'Varadero');
  });
}
