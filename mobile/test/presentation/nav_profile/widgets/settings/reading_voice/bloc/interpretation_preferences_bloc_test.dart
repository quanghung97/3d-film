import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/user/i_interpretation_preferences_repository.dart';
import 'package:lifelight/presentation/nav_profile/widgets/settings/bloc/interpretation_preferences_bloc.dart';

void main() {
  test('initial seeds readingVoice/readingDepth from the current user', () {
    final bloc = InterpretationPreferencesBloc(
      _FakeInterpretationPreferencesRepository(),
      const NoopAnalyticsService(),
    );
    addTearDown(bloc.close);

    bloc.add(
      InterpretationPreferencesInitial(
        readingVoice: ReadingVoiceEnum.classicJyotishi,
        readingDepth: ReadingDepthEnum.deep,
        astrologyMode: AstrologyMode.vedic,
      ),
    );

    expect(
      bloc.stream,
      emits(
        predicate<InterpretationPreferencesState>(
          (state) =>
              state.readingVoice == ReadingVoiceEnum.classicJyotishi &&
              state.readingDepth == ReadingDepthEnum.deep &&
              state.astrologyMode == AstrologyMode.vedic,
        ),
      ),
    );
  });

  test('submitting the reading voice only calls updateReadingVoice', () async {
    final repository = _FakeInterpretationPreferencesRepository();
    final bloc = InterpretationPreferencesBloc(
      repository,
      const NoopAnalyticsService(),
    );
    addTearDown(bloc.close);

    // Changing the value is the only thing the screen dispatches; the bloc
    // chains its own submit, so adding one here would persist twice.
    bloc.add(
      const InterpretationPreferencesReadingVoiceChanged(
        ReadingVoiceEnum.warmFriend,
      ),
    );
    await bloc.stream.firstWhere(
      (state) => state.status == AppBlocStatus.success,
    );

    expect(repository.updateReadingVoiceCallCount, 1);
    expect(repository.lastReadingVoice, ReadingVoiceEnum.warmFriend);
    expect(repository.updateReadingDepthCallCount, 0);
    expect(bloc.state.user, repository.result);
  });

  test('submitting the reading depth only calls updateReadingDepth', () async {
    final repository = _FakeInterpretationPreferencesRepository();
    final bloc = InterpretationPreferencesBloc(
      repository,
      const NoopAnalyticsService(),
    );
    addTearDown(bloc.close);

    bloc.add(
      const InterpretationPreferencesReadingDepthChanged(ReadingDepthEnum.deep),
    );
    await bloc.stream.firstWhere(
      (state) => state.status == AppBlocStatus.success,
    );

    expect(repository.updateReadingDepthCallCount, 1);
    expect(repository.lastReadingDepth, ReadingDepthEnum.deep);
    expect(repository.updateReadingVoiceCallCount, 0);
  });

  test(
    'changing the astrology mode persists it through the old preferences bloc',
    () async {
      final repository = _FakeInterpretationPreferencesRepository();
      final bloc = InterpretationPreferencesBloc(
        repository,
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);

      bloc.add(
        const InterpretationPreferencesEvent.changeAstrologyMode(
          mode: AstrologyMode.vedic,
        ),
      );
      await bloc.stream.firstWhere(
        (state) => state.status == AppBlocStatus.success,
      );

      expect(repository.updateAstrologyModeCallCount, 1);
      expect(repository.lastAstrologyMode, AstrologyMode.vedic);
      expect(bloc.state.user, repository.result);
    },
  );

  test(
    'a failed submission surfaces the typed failure on the shared error field',
    () async {
      const error = AppFailure(AppFailureReason.network);
      final repository = _FakeInterpretationPreferencesRepository(error: error);
      final bloc = InterpretationPreferencesBloc(
        repository,
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);

      bloc.add(const InterpretationPreferencesEvent.onReadingVoiceSubmitted());
      await bloc.stream.firstWhere(
        (state) => state.status == AppBlocStatus.failure,
      );

      expect(bloc.state.error, error);
    },
  );
}

final class _FakeInterpretationPreferencesRepository
    implements IInterpretationPreferencesRepository {
  _FakeInterpretationPreferencesRepository({this.error});

  final AppFailure? error;
  int updateReadingVoiceCallCount = 0;
  int updateReadingDepthCallCount = 0;
  int updateAstrologyModeCallCount = 0;
  ReadingVoiceEnum? lastReadingVoice;
  ReadingDepthEnum? lastReadingDepth;
  AstrologyMode? lastAstrologyMode;
  final UserEntity result = const UserEntity(
    id: 'user-1',
    isNewUser: false,
    hasCompletedOnboarding: true,
    language: 'en',
  );

  @override
  Future<UserEntity> updateReadingVoice(ReadingVoiceEnum readingVoice) async {
    updateReadingVoiceCallCount++;
    lastReadingVoice = readingVoice;
    if (error != null) {
      throw error!;
    }
    return result;
  }

  @override
  Future<UserEntity> updateAstrologyMode(AstrologyMode mode) async {
    updateAstrologyModeCallCount++;
    lastAstrologyMode = mode;
    if (error != null) {
      throw error!;
    }
    return result;
  }

  @override
  Future<UserEntity> updateReadingDepth(ReadingDepthEnum readingDepth) async {
    updateReadingDepthCallCount++;
    lastReadingDepth = readingDepth;
    if (error != null) {
      throw error!;
    }
    return result;
  }
}
