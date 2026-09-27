import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/analytics/analytics_event.dart';
import 'package:lifelight/core/analytics/analytics_param.dart';
import 'package:lifelight/core/analytics/analytics_user_property.dart';

import 'srs_event_registry.dart';

/// Firebase silently drops an event whose name does not match this, so a
/// violating member ships as permanently missing data.
final _firebaseEventName = RegExp(r'^[a-z_][a-z0-9_]*$');

void main() {
  group('AnalyticsEvent wire names', () {
    test('every member matches Firebase\'s accepted name pattern', () {
      for (final event in AnalyticsEvent.values) {
        expect(
          _firebaseEventName.hasMatch(event.wireName),
          isTrue,
          reason:
              '${event.name} has wire name "${event.wireName}", which '
              'Firebase drops silently.',
        );
      }
    });

    test('every member is at most 40 characters', () {
      for (final event in AnalyticsEvent.values) {
        expect(
          event.wireName.length,
          lessThanOrEqualTo(40),
          reason:
              '${event.name} has a ${event.wireName.length}-character wire '
              'name; Firebase truncates at 40 and two members could collide.',
        );
      }
    });

    test('no two members share a wire name', () {
      final seen = <String, AnalyticsEvent>{};
      for (final event in AnalyticsEvent.values) {
        final previous = seen[event.wireName];
        expect(
          previous,
          isNull,
          reason:
              '${event.name} and ${previous?.name} both send '
              '"${event.wireName}".',
        );
        seen[event.wireName] = event;
      }
    });
  });

  group('Sheet 1 coverage', () {
    test('every log_event row of Sheet 1 is declared exactly once', () {
      final logRows = loadSrsSheet1Events().where(
        (row) => row.kind == 'log_event',
      );
      final declared = AnalyticsEvent.values
          .map((event) => event.wireName)
          .toList();

      for (final row in logRows) {
        expect(
          declared.where((name) => name == row.eventName).length,
          1,
          reason:
              'Sheet 1 row ${row.number} (${row.eventName}) must be declared '
              'exactly once in AnalyticsEvent.',
        );
      }
    });

    test('AnalyticsEvent declares nothing outside Sheet 1', () {
      final sheet1Names = loadSrsSheet1Events()
          .map((row) => row.eventName)
          .toSet();

      for (final event in AnalyticsEvent.values) {
        expect(
          sheet1Names,
          contains(event.wireName),
          reason:
              '${event.name} sends "${event.wireName}", which no Sheet 1 row '
              'defines. Add the row to the spec or remove the member.',
        );
      }
    });

    test('Sheet 1 numbers each row uniquely', () {
      final numbers = loadSrsSheet1Events().map((row) => row.number).toList();
      expect(numbers.toSet().length, numbers.length, reason: '$numbers');
    });

    test('subscription_purchase is the only purchase-typed row', () {
      final purchaseRows = loadSrsSheet1Events()
          .where((row) => row.kind == 'purchase')
          .map((row) => row.eventName)
          .toList();
      expect(purchaseRows, ['subscription_purchase']);
      // It therefore must not be reachable as a plain log_event name.
      expect(
        AnalyticsEvent.values.map((event) => event.wireName),
        isNot(contains('subscription_purchase')),
      );
    });
  });

  group('AnalyticsParam wire names', () {
    test('every member matches Firebase\'s accepted name pattern', () {
      for (final param in AnalyticsParam.values) {
        expect(
          _firebaseEventName.hasMatch(param.wireName),
          isTrue,
          reason: '${param.name} sends "${param.wireName}".',
        );
      }
    });

    test('every member is at most 40 characters and unique', () {
      final seen = <String>{};
      for (final param in AnalyticsParam.values) {
        expect(param.wireName.length, lessThanOrEqualTo(40));
        expect(seen.add(param.wireName), isTrue, reason: param.wireName);
      }
    });
  });

  group('AnalyticsUserProperty', () {
    test('every Sheet 3 property is declared exactly once', () {
      final sheet3 = loadSrsSheet3Properties();
      final declared = AnalyticsUserProperty.values
          .map((property) => property.wireName)
          .toList();

      for (final property in sheet3) {
        expect(
          declared.where((name) => name == property).length,
          1,
          reason: 'Sheet 3 property $property is missing or duplicated.',
        );
      }
    });

    test('declares nothing outside Sheet 3', () {
      final sheet3 = loadSrsSheet3Properties().toSet();
      for (final property in AnalyticsUserProperty.values) {
        expect(sheet3, contains(property.wireName));
      }
    });

    test('every member fits Firebase\'s 24-character property-name limit', () {
      for (final property in AnalyticsUserProperty.values) {
        expect(
          property.wireName.length,
          lessThanOrEqualTo(24),
          reason:
              '${property.name} is ${property.wireName.length} characters; '
              'setUserProperty throws above 24 and the error is swallowed.',
        );
        expect(_firebaseEventName.hasMatch(property.wireName), isTrue);
      }
    });
  });
}
