import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/user/models/update_interpretation_preferences_request.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';

void main() {
  test('serializes astrology mode under the mode wire key', () {
    final request = UpdateInterpretationPreferencesRequest(
      mode: AstrologyMode.vedic,
    );

    expect(request.toJson(), {'mode': 'vedic'});
  });
}
