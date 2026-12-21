import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/analytics/analytics_event.dart';
import 'package:astara/core/analytics/analytics_user_property.dart';
import 'package:astara/core/analytics/analytics_value.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/core/analytics/event_tracking_manager.dart';

import 'fake_analytics_service.dart';

void main() {
  group('EventTrackingManager', () {
    test('the first free view is reported once per account', () async {
      final analytics = FakeAnalyticsService();
      final manager = EventTrackingManager(analytics);
      const user = UserEntity(
        id: 'account-1',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'vi',
      );
      await manager.reportAhaMomentViewed(user, firstFreeView: true);
      await manager.reportAhaMomentViewed(user, firstFreeView: true);
      expect(
        analytics.names.where(
          (name) => name == AnalyticsEvent.ahaMomentViewed.wireName,
        ),
        hasLength(1),
      );
    });

    test('only writes a user property when its value changes', () async {
      final analytics = FakeAnalyticsService();
      final manager = EventTrackingManager(analytics);
      await manager.setUserPropertyIfChanged(
        AnalyticsUserProperty.interpretationStyle,
        const AnalyticsValue.text('warm_friend'),
      );
      await manager.setUserPropertyIfChanged(
        AnalyticsUserProperty.interpretationStyle,
        const AnalyticsValue.text('warm_friend'),
      );
      await manager.setUserPropertyIfChanged(
        AnalyticsUserProperty.interpretationStyle,
        const AnalyticsValue.text('poetic_storyteller'),
      );
      expect(analytics.userProperties, hasLength(2));
    });

    test(
      'reports a submitted question through the common event method',
      () async {
        final analytics = FakeAnalyticsService();
        final manager = EventTrackingManager(analytics);

        await manager.reportQuestionSubmitted(length: 125);

        expect(analytics.parametersOf(AnalyticsEvent.askQuestionSubmit), {
          'length': 125,
          'structure_ok': 'true',
        });
      },
    );

    test('phase 2 report methods send the specified parameters', () async {
      final analytics = FakeAnalyticsService();
      final manager = EventTrackingManager(analytics);
      await manager.reportProfileSlotPurchased(amount: 2, balanceAfter: 4);
      await manager.reportSynastryExtraPurchased(amount: 1);
      await manager.reportLifestyleViewed(personalized: false);
      expect(analytics.names, [
        'profile_slot_purchase',
        'synastry_purchase_extra',
        'lifestyle_view',
      ]);
      expect(analytics.events.map((e) => e.parameters), [
        {'amount': 2, 'balance_after': 4},
        {'amount': 1},
        {'personalized': 'false'},
      ]);
    });

    test('reports a rejected question with no answer content', () async {
      final analytics = FakeAnalyticsService();
      final manager = EventTrackingManager(analytics);

      await manager.reportQuestionRejected(
        const AppFailure(AppFailureReason.invalidResourceState),
      );

      expect(analytics.parametersOf(AnalyticsEvent.askQuestionRejected), {
        'reason': 'invalidResourceState',
      });
    });
  });
}
