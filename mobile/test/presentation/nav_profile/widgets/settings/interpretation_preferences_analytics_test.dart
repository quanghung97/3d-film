import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/analytics/analytics_event.dart';
import 'package:lifelight/core/analytics/analytics_user_property.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/user/i_interpretation_preferences_repository.dart';
import 'package:lifelight/presentation/nav_profile/widgets/settings/bloc/interpretation_preferences_bloc.dart';

import '../../../../core/analytics/fake_analytics_service.dart';

void main() {
  group('interpretation_style_change (Sheet 1 #38)', () {
    test('a saved voice change reports both ends and the source', () async {
      final analytics = FakeAnalyticsService();
      final bloc = _bloc(analytics);
      addTearDown(bloc.close);

      bloc.add(
        InterpretationPreferencesEvent.initial(
          readingVoice: ReadingVoiceEnum.beginnerFriendly,
        ),
      );
      await _settle();
      bloc.add(
        const InterpretationPreferencesEvent.readingVoiceChanged(
          ReadingVoiceEnum.poeticStoryteller,
        ),
      );
      await bloc.stream.firstWhere(
        (state) => state.status == AppBlocStatus.success,
      );

      expect(analytics.parametersOf(AnalyticsEvent.interpretationStyleChange), {
        'from_style': 'beginner_friendly',
        'to_style': 'poetic_storyteller',
        'source': 'settings',
      });
      expect(
        analytics.propertyOf(AnalyticsUserProperty.interpretationStyle),
        'poetic_storyteller',
      );
    });

    test(
      'a rejected save reports neither the event nor the property',
      () async {
        final analytics = FakeAnalyticsService();
        final bloc = InterpretationPreferencesBloc(
          _FailingRepository(),
          analytics,
        );
        addTearDown(bloc.close);

        bloc.add(
          const InterpretationPreferencesEvent.readingVoiceChanged(
            ReadingVoiceEnum.warmFriend,
          ),
        );
        await bloc.stream.firstWhere(
          (state) => state.status == AppBlocStatus.failure,
        );

        expect(
          analytics.logged(AnalyticsEvent.interpretationStyleChange),
          isFalse,
        );
        expect(
          analytics.propertyOf(AnalyticsUserProperty.interpretationStyle),
          isNull,
        );
      },
    );

    test('re-selecting the current voice reports nothing', () async {
      final analytics = FakeAnalyticsService();
      final bloc = _bloc(analytics);
      addTearDown(bloc.close);

      bloc.add(
        InterpretationPreferencesEvent.initial(
          readingVoice: ReadingVoiceEnum.warmFriend,
        ),
      );
      await _settle();
      bloc.add(
        const InterpretationPreferencesEvent.readingVoiceChanged(
          ReadingVoiceEnum.warmFriend,
        ),
      );
      await _settle();

      expect(analytics.names, isEmpty);
    });
  });

  group('interpretation_length_change (Sheet 1 #39)', () {
    test('a saved length change reports both ends and the source', () async {
      final analytics = FakeAnalyticsService();
      final bloc = _bloc(analytics);
      addTearDown(bloc.close);

      bloc.add(
        InterpretationPreferencesEvent.initial(
          readingDepth: ReadingDepthEnum.brief,
        ),
      );
      await _settle();
      bloc.add(
        const InterpretationPreferencesEvent.readingDepthChanged(
          ReadingDepthEnum.deep,
        ),
      );
      await bloc.stream.firstWhere(
        (state) => state.status == AppBlocStatus.success,
      );

      expect(
        analytics.parametersOf(AnalyticsEvent.interpretationLengthChange),
        {'from_length': 'brief', 'to_length': 'deep', 'source': 'settings'},
      );
      expect(
        analytics.propertyOf(AnalyticsUserProperty.interpretationLength),
        'deep',
      );
    });

    test('changing length never reports a style change', () async {
      final analytics = FakeAnalyticsService();
      final bloc = _bloc(analytics);
      addTearDown(bloc.close);

      bloc.add(
        const InterpretationPreferencesEvent.readingDepthChanged(
          ReadingDepthEnum.deep,
        ),
      );
      await bloc.stream.firstWhere(
        (state) => state.status == AppBlocStatus.success,
      );

      expect(
        analytics.logged(AnalyticsEvent.interpretationStyleChange),
        isFalse,
      );
    });
  });

  test(
    'changing the astrology system reports no interpretation change',
    () async {
      final analytics = FakeAnalyticsService();
      final bloc = _bloc(analytics);
      addTearDown(bloc.close);

      bloc.add(
        const InterpretationPreferencesEvent.changeAstrologyMode(
          mode: AstrologyMode.vedic,
        ),
      );
      await bloc.stream.firstWhere(
        (state) => state.status == AppBlocStatus.success,
      );

      expect(analytics.names, isEmpty);
    },
  );
}

InterpretationPreferencesBloc _bloc(FakeAnalyticsService analytics) =>
    InterpretationPreferencesBloc(_StubRepository(), analytics);

Future<void> _settle() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

final class _StubRepository implements IInterpretationPreferencesRepository {
  @override
  Future<UserEntity> updateReadingVoice(ReadingVoiceEnum voice) async =>
      UserEntity.empty().copyWith(readingVoice: voice);

  @override
  Future<UserEntity> updateReadingDepth(ReadingDepthEnum depth) async =>
      UserEntity.empty().copyWith(readingLength: depth);

  @override
  Future<UserEntity> updateAstrologyMode(AstrologyMode mode) async =>
      UserEntity.empty().copyWith(mode: mode);
}

final class _FailingRepository implements IInterpretationPreferencesRepository {
  @override
  Future<UserEntity> updateReadingVoice(ReadingVoiceEnum voice) =>
      throw const AppFailure(AppFailureReason.unknown);

  @override
  Future<UserEntity> updateReadingDepth(ReadingDepthEnum depth) =>
      throw const AppFailure(AppFailureReason.unknown);

  @override
  Future<UserEntity> updateAstrologyMode(AstrologyMode mode) =>
      throw const AppFailure(AppFailureReason.unknown);
}
