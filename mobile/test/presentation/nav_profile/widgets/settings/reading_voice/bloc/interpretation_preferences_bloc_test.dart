import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/user/i_interpretation_preferences_repository.dart';
import 'package:lifelight/presentation/nav_profile/widgets/settings/reading_voice/bloc/interpretation_preferences_bloc.dart';

void main() {
  test('initial seeds readingVoice/readingDepth from the current user', () {
    final bloc = InterpretationPreferencesBloc(
      _FakeInterpretationPreferencesRepository(),
    );
    addTearDown(bloc.close);

    bloc.add(
      InterpretationPreferencesInitial(
        readingVoice: ReadingVoiceEnum.classicJyotishi,
        readingDepth: ReadingLengthEnum.deep,
      ),
    );

    expect(
      bloc.stream,
      emits(
        predicate<InterpretationPreferencesState>(
          (state) =>
              state.readingVoice == ReadingVoiceEnum.classicJyotishi &&
              state.readingDepth == ReadingLengthEnum.deep,
        ),
      ),
    );
  });

  test('submitting the reading voice only calls updateReadingVoice', () async {
    final repository = _FakeInterpretationPreferencesRepository();
    final bloc = InterpretationPreferencesBloc(repository);
    addTearDown(bloc.close);

    bloc.add(
      const InterpretationPreferencesReadingVoiceChanged(
        ReadingVoiceEnum.warmFriend,
      ),
    );
    bloc.add(const InterpretationPreferencesEvent.onReadingVoiceSubmitted());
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
    final bloc = InterpretationPreferencesBloc(repository);
    addTearDown(bloc.close);

    bloc.add(
      const InterpretationPreferencesReadingDepthChanged(
        ReadingLengthEnum.deep,
      ),
    );
    bloc.add(const InterpretationPreferencesEvent.onReadingDepthSubmitted());
    await bloc.stream.firstWhere(
      (state) => state.status == AppBlocStatus.success,
    );

    expect(repository.updateReadingDepthCallCount, 1);
    expect(repository.lastReadingDepth, ReadingLengthEnum.deep);
    expect(repository.updateReadingVoiceCallCount, 0);
  });

  test(
    'a failed submission surfaces the ApiException on the shared error field',
    () async {
      final error = ApiException.customError(errorMessage: 'boom');
      final repository = _FakeInterpretationPreferencesRepository(error: error);
      final bloc = InterpretationPreferencesBloc(repository);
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

  final ApiException? error;
  int updateReadingVoiceCallCount = 0;
  int updateReadingDepthCallCount = 0;
  ReadingVoiceEnum? lastReadingVoice;
  ReadingLengthEnum? lastReadingDepth;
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
  Future<UserEntity> updateReadingDepth(ReadingLengthEnum readingDepth) async {
    updateReadingDepthCallCount++;
    lastReadingDepth = readingDepth;
    if (error != null) {
      throw error!;
    }
    return result;
  }
}
