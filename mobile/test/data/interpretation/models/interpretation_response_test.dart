import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/analytics/analytics_value.dart';
import 'package:lifelight/core/analytics/analytics_reporting.dart';
import 'package:lifelight/data/interpretation/models/responses/interpretation_response.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_time_scope.dart';

void main() {
  test(
    'maps all-time history metadata without treating it as a daily scope',
    () {
      final response = InterpretationResponse.fromJson({
        'domain': 'health',
        'timeScope': 'all_time',
        'scopeDate': '2026-09-22',
        'mode': 'western',
        'interpretationStyle': 'beginner_friendly',
        'interpretationLength': 'brief',
        'content': 'Persisted annual reading',
        'generatedAt': '2026-09-22T08:00:00Z',
      });
      final entity = response.toEntity();
      expect(entity.timeScope, InterpretationTimeScope.allTime);
      expect(entity.generatedAt, DateTime.utc(2026, 9, 22, 8));
      expect(response.toJson()['timeScope'], 'all_time');
      expect(
        entity.timeScope.analyticsValue,
        const AnalyticsValue.text('all_time'),
      );
    },
  );
}
