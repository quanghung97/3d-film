import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/analytics/analytics_event.dart';
import 'package:lifelight/core/analytics/analytics_user_property.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_time_scope.dart';
import 'package:lifelight/domain/interpretation/i_interpretation_repository.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';

import '../../../core/analytics/fake_analytics_service.dart';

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

      bloc.add(InterpretationDeepDiveEvent.started(user: UserEntity.empty()));
      await bloc.stream.firstWhere(
        (state) => state.status == AppBlocStatus.success,
      );

      expect(analytics.parametersOf(AnalyticsEvent.interpretationView), {
        'domain': 'career',
        'period': 'day',
        'style': 'poetic_storyteller',
      });
    });

    test('the reading style and length become user properties', () async {
      final analytics = FakeAnalyticsService();
      final bloc = InterpretationDeepDiveBloc(
        _StubRepository(),
        InterpretationDomain.love,
        analytics,
      );
      addTearDown(bloc.close);

      bloc.add(InterpretationDeepDiveEvent.started(user: UserEntity.empty()));
      await bloc.stream.firstWhere(
        (state) => state.status == AppBlocStatus.success,
      );

      expect(
        analytics.propertyOf(AnalyticsUserProperty.interpretationStyle),
        'poetic_storyteller',
      );
      expect(
        analytics.propertyOf(AnalyticsUserProperty.interpretationLength),
        'balanced',
      );
    });

    test('a failed stream reports no view', () async {
      final analytics = FakeAnalyticsService();
      final bloc = InterpretationDeepDiveBloc(
        _StubRepository(failure: ApiException.customError()),
        InterpretationDomain.health,
        analytics,
      );
      addTearDown(bloc.close);

      bloc.add(InterpretationDeepDiveEvent.started(user: UserEntity.empty()));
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

      bloc.add(InterpretationDeepDiveEvent.started(user: UserEntity.empty()));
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

      bloc.add(InterpretationDeepDiveEvent.started(user: UserEntity.empty()));
      await bloc.stream.firstWhere(
        (state) => state.status == AppBlocStatus.success,
      );
      bloc.add(InterpretationDeepDiveEvent.refreshed(user: UserEntity.empty()));
      await bloc.stream.firstWhere(
        (state) => state.status == AppBlocStatus.success,
      );

      expect(
        analytics.names.where(
          (name) => name == AnalyticsEvent.interpretationView.wireName,
        ),
        hasLength(2),
      );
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

  final ApiException? failure;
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
