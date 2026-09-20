import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/rectification/entities/rectification_status.dart';

void main() {
  group('RectificationStatusWire', () {
    test('serializes every value to its exact backend wire string', () {
      expect(RectificationStatus.collecting.wireValue, 'collecting');
      expect(RectificationStatus.processing.wireValue, 'processing');
      expect(RectificationStatus.proposed.wireValue, 'proposed');
      expect(RectificationStatus.applied.wireValue, 'applied');
      expect(RectificationStatus.abandoned.wireValue, 'abandoned');
    });
  });

  group('RectificationStatusParsing', () {
    test('parses every backend wire string back to its enum value', () {
      expect(
        'collecting'.toRectificationStatus(),
        RectificationStatus.collecting,
      );
      expect(
        'processing'.toRectificationStatus(),
        RectificationStatus.processing,
      );
      expect('proposed'.toRectificationStatus(), RectificationStatus.proposed);
      expect('applied'.toRectificationStatus(), RectificationStatus.applied);
      expect(
        'abandoned'.toRectificationStatus(),
        RectificationStatus.abandoned,
      );
    });

    test('throws on an unknown wire value', () {
      expect(() => 'bogus'.toRectificationStatus(), throwsArgumentError);
    });
  });
}
