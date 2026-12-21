import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/analytics/analytics_event.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/interpretation/entities/interpretation.dart';
import 'package:astara/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:astara/domain/interpretation/entities/interpretation_time_scope.dart';
import 'package:astara/domain/interpretation/i_interpretation_repository.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';

import '../../../core/analytics/fake_analytics_service.dart';

const _verifiedUser = UserEntity(
  id: 'reading-owner',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
  accessMode: AccessMode.lifeMap,
  birthHour: 10,
  birthMinute: 30,
);

void main() {
  group('interpretation_view (Sheet 1 #19)', () {
    test('a completed reading reports domain, period and style', () async {
      final analytics = FakeAnalyticsService();
      final bloc = InterpretationDeepDiveBloc(
        _StubRepository(),
        InterpretationDomain.career,
        analytics,
      );
      addTearDown(bloc.close);

      bloc.add(const InterpretationDeepDiveEvent.started(user: _verifiedUser));
      await bloc.stream.firstWhere(
        (state) => state.status == AppBlocStatus.success,
      );

      expect(analytics.logged(AnalyticsEvent.careerFinanceView), isTrue);
      expect(analytics.parametersOf(AnalyticsEvent.interpretationView), {
        'domain': 'career',
        'period': 'day',
        'style': 'poetic_storyteller',
      });
    });

    test('viewing a reading does not change user preferences', () async {
      final analytics = FakeAnalyticsService();
      final bloc = InterpretationDeepDiveBloc(
        _StubRepository(),
        InterpretationDomain.love,
        analytics,
      );
      addTearDown(bloc.close);

      bloc.add(const InterpretationDeepDiveEvent.started(user: _verifiedUser));
      await bloc.stream.firstWhere(
        (state) => state.status == AppBlocStatus.success,
      );

      expect(analytics.logged(AnalyticsEvent.careerFinanceView), isFalse);
      expect(analytics.userProperties, isEmpty);
    });

    test('a failed stream reports no view', () async {
      final analytics = FakeAnalyticsService();
      final bloc = InterpretationDeepDiveBloc(
        _StubRepository(failure: const AppFailure(AppFailureReason.unknown)),
        InterpretationDomain.health,
        analytics,
      );
      addTearDown(bloc.close);

      bloc.add(const InterpretationDeepDiveEvent.started(user: _verifiedUser));
      await bloc.stream.firstWhere(
        (state) => state.status == AppBlocStatus.failure,
      );

      expect(analytics.logged(AnalyticsEvent.interpretationView), isFalse);
    });

    test('a streaming delta alone is not a view', () async {
      final analytics = FakeAnalyticsService();
      final controller = StreamController<InterpretationStreamEvent>();
      addTearDown(controller.close);
      final bloc = InterpretationDeepDiveBloc(
        _StubRepository(stream: controller.stream),
        InterpretationDomain.summary,
        analytics,
      );
      addTearDown(bloc.close);

      bloc.add(const InterpretationDeepDiveEvent.started(user: _verifiedUser));
      await Future<void>.delayed(Duration.zero);
      controller.add(
        const InterpretationTextDeltaStreamEvent(sequence: 1, content: 'Hôm'),
      );
      await bloc.stream.firstWhere(
        (state) => state.streamingContent.isNotEmpty,
      );

      expect(analytics.logged(AnalyticsEvent.interpretationView), isFalse);
    });

    test('a refresh reports a second view', () async {
      final analytics = FakeAnalyticsService();
      final bloc = InterpretationDeepDiveBloc(
        _StubRepository(),
        InterpretationDomain.finance,
        analytics,
      );
      addTearDown(bloc.close);

      bloc.add(const InterpretationDeepDiveEvent.started(user: _verifiedUser));
      await bloc.stream.firstWhere(
        (state) => state.status == AppBlocStatus.success,
      );
      bloc.add(
        const InterpretationDeepDiveEvent.refreshed(user: _verifiedUser),
      );
      await bloc.stream.firstWhere(
        (state) => state.status == AppBlocStatus.success,
      );

      expect(
        analytics.names.where(
          (name) => name == AnalyticsEvent.interpretationView.wireName,
        ),
        hasLength(2),
      );
      expect(
        analytics.names.where((name) => name == 'career_finance_view'),
        hasLength(1),
      );
      bloc.add(const InterpretationDeepDiveEvent.started(user: _verifiedUser));
      await Future<void>.delayed(Duration.zero);
      expect(
        analytics.names.where((name) => name == 'career_finance_view'),
        hasLength(2),
      );
      expect(analytics.userProperties, isEmpty);
    });
  });
}

Interpretation _interpretation(InterpretationDomain domain) => Interpretation(
  domain: domain,
  timeScope: InterpretationTimeScope.day,
  scopeDate: DateTime(2026, 9, 22),
  mode: AstrologyMode.vedic,
  interpretationStyle: ReadingVoiceEnum.poeticStoryteller,
  interpretationLength: ReadingDepthEnum.balanced,
  content: 'Nội dung luận giải.',
  generatedAt: DateTime.utc(2026, 9, 22, 6),
);

final class _StubRepository implements IInterpretationRepository {
  _StubRepository({this.failure, this.stream});

  final AppFailure? failure;
  final Stream<InterpretationStreamEvent>? stream;

  @override
  Future<Interpretation> getDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) async {
    if (failure != null) throw failure!;
    return _interpretation(domain);
  }

  @override
  Stream<InterpretationStreamEvent> streamDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) {
    if (failure != null) {
      return Stream<InterpretationStreamEvent>.error(failure!);
    }
    return stream ??
        Stream.value(
          InterpretationDoneStreamEvent(
            sequence: 1,
            interpretation: _interpretation(domain),
          ),
        );
  }
}
