import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/rectification/models/responses/recommended_rectification_response.dart';

void main() {
  test('keeps the optional current birth date in the recommended response', () {
    final response = RecommendedRectificationResponse.fromJson({
      'tier': 'pro',
      'quotaRemaining': 1,
      'quotaLimit': 1,
      'hasAnySession': false,
      'isWithinFreeSwapWindow': false,
      'birthDate': '1990-01-01',
      'proposedTimes': <Object?>[],
    });

    expect(response.toJson(), containsPair('birthDate', '1990-01-01'));
    expect(response.toEntity().birthDate, DateTime.parse('1990-01-01'));
  });
}
