import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/interpretation/models/requests/interpretation_deep_dive_request.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';

void main() {
  test('serializes the fixed day scope and local calendar date', () {
    final request = InterpretationDeepDiveRequest.forDomain(
      InterpretationDomain.career,
      now: DateTime(2026, 9, 22, 23, 59),
    );

    expect(request.toJson(), {
      'domain': 'career',
      'scope': 'day',
      'date': '2026-09-22',
    });
  });
}
