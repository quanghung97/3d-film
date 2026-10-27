import 'package:flutter_test/flutter_test.dart';
import 'package:astara/data/user/models/update_interpretation_preferences_request.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';

void main() {
  test('serializes astrology mode under the mode wire key', () {
    final request = UpdateInterpretationPreferencesRequest(
      mode: AstrologyMode.vedic,
    );

    expect(request.toJson(), {'mode': 'vedic'});
  });
}
