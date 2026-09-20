import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/rectification/entities/rectification_confidence_tier.dart';

void main() {
  group('RectificationConfidenceTierWire', () {
    test('serializes every value to its exact backend wire string', () {
      expect(RectificationConfidenceTier.veryHigh.wireValue, 'Very High');
      expect(RectificationConfidenceTier.high.wireValue, 'High');
      expect(RectificationConfidenceTier.moderate.wireValue, 'Moderate');
      expect(RectificationConfidenceTier.low.wireValue, 'Low');
    });
  });

  group('RectificationConfidenceTierParsing', () {
    test('parses every backend wire string back to its enum value', () {
      expect(
        'Very High'.toRectificationConfidenceTier(),
        RectificationConfidenceTier.veryHigh,
      );
      expect(
        'High'.toRectificationConfidenceTier(),
        RectificationConfidenceTier.high,
      );
      expect(
        'Moderate'.toRectificationConfidenceTier(),
        RectificationConfidenceTier.moderate,
      );
      expect(
        'Low'.toRectificationConfidenceTier(),
        RectificationConfidenceTier.low,
      );
    });

    test('throws on an unknown wire value', () {
      expect(
        () => 'bogus'.toRectificationConfidenceTier(),
        throwsArgumentError,
      );
    });
  });
}
