import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_time_scope.dart';
import 'package:lifelight/domain/interpretation/i_interpretation_repository.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';

void main() {
  group('InterpretationDeepDiveBloc', () {
    test(
      'a delayed cancellation cannot overwrite the newest domain stream',
      () async {
        final cancelGate = Completer<void>();
        final first = StreamController<InterpretationStreamEvent>(
          onCancel: () => cancelGate.future,
        );
        final latest = StreamController<InterpretationStreamEvent>();
        final repository = _FakeInterpretationRepository()
          ..streamFactory = (domain) => domain == InterpretationDomain.summary
              ? first.stream
              : latest.stream;
        final bloc = InterpretationDeepDiveBloc(repository);
        bloc.add(
          InterpretationDeepDiveEvent.started(
            domain: InterpretationDomain.summary,
            user: UserEntity.empty(),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          InterpretationDeepDiveEvent.domainChanged(
            domain: InterpretationDomain.health,
            user: UserEntity.empty(),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          InterpretationDeepDiveEvent.domainChanged(
            domain: InterpretationDomain.career,
            user: UserEntity.empty(),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        cancelGate.complete();
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.domain, InterpretationDomain.career);
        await bloc.close();
        await first.close();
        await latest.close();
      },
    );
    test('loads a selected domain and exposes the generated content', () async {
      final bloc = InterpretationDeepDiveBloc(_FakeInterpretationRepository());

      final settled = _waitForSettledState(bloc);
      bloc.add(
        const InterpretationDeepDiveEvent.started(
          domain: InterpretationDomain.career,
          user: UserEntity(
            readingVoice: ReadingVoiceEnum.beginnerFriendly,
            readingLength: ReadingDepthEnum.brief,
            id: '',
            isNewUser: false,
            hasCompletedOnboarding: true,
            language: '',
          ),
        ),
      );
      await settled;

      expect(bloc.state.status, AppBlocStatus.success);
      expect(bloc.state.domain, InterpretationDomain.career);
      await bloc.close();
    });

    test(
      'reports a repository failure without leaking transport errors',
      () async {
        final bloc = InterpretationDeepDiveBloc(
          _FakeInterpretationRepository()
            ..failure = ApiException.customError(errorMessage: 'boom'),
        );

        final settled = _waitForSettledState(bloc);
        bloc.add(
          InterpretationDeepDiveEvent.started(
            domain: InterpretationDomain.health,
            user: UserEntity.empty(),
          ),
        );
        await settled;

        expect(bloc.state.status, AppBlocStatus.failure);
        await bloc.close();
      },
    );

    test('ignores an older response after the user switches domains', () async {
      final firstGate = Completer<void>();
      final repository = _FakeInterpretationRepository()
        ..pendingByDomain[InterpretationDomain.health] = firstGate.future;
      final bloc = InterpretationDeepDiveBloc(repository);

      bloc.add(
        InterpretationDeepDiveEvent.started(
          domain: InterpretationDomain.health,
          user: UserEntity.empty(),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      bloc.add(
        InterpretationDeepDiveEvent.started(
          domain: InterpretationDomain.career,
          user: UserEntity.empty(),
        ),
      );
      await _waitForSettledState(bloc);

      firstGate.complete();
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.domain, InterpretationDomain.career);
      await bloc.close();
    });

    test('renders text deltas before the stream completes', () async {
      final streamController = StreamController<InterpretationStreamEvent>();
      final repository = _FakeInterpretationRepository()
        ..streamController = streamController;
      final bloc = InterpretationDeepDiveBloc(repository);
      addTearDown(() async {
        await streamController.close();
        await bloc.close();
      });

      bloc.add(
        InterpretationDeepDiveEvent.started(
          domain: InterpretationDomain.summary,
          user: UserEntity.empty(),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.isBusy, isTrue);

      streamController.add(
        const InterpretationTextDeltaStreamEvent(
          sequence: 1,
          content: 'First chunk',
        ),
      );
      await bloc.stream.firstWhere(
        (state) => state.currentContent == 'First chunk',
      );
      expect(bloc.state.status, AppBlocStatus.loading);

      streamController.add(
        InterpretationDoneStreamEvent(
          sequence: 2,
          interpretation: _interpretation(InterpretationDomain.summary),
        ),
      );
      await _waitForSettledState(bloc);

      expect(bloc.state.status, AppBlocStatus.success);
      expect(bloc.state.currentContent, 'Summary reading');
    });
  });
}

Future<InterpretationDeepDiveState> _waitForSettledState(
  InterpretationDeepDiveBloc bloc,
) => bloc.stream.where((state) => !state.isBusy).first;

final class _FakeInterpretationRepository implements IInterpretationRepository {
  ApiException? failure;
  final pendingByDomain = <InterpretationDomain, Future<void>>{};
  StreamController<InterpretationStreamEvent>? streamController;
  Stream<InterpretationStreamEvent> Function(InterpretationDomain)?
  streamFactory;

  @override
  Future<Interpretation> getDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) async {
    final pending = pendingByDomain[domain];
    if (pending != null) await pending;
    final failure = this.failure;
    if (failure != null) throw failure;
    return _interpretation(domain);
  }

  @override
  Stream<InterpretationStreamEvent> streamDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) {
    if (streamFactory != null) return streamFactory!(domain);
    final failure = this.failure;
    if (failure != null) {
      return Stream<InterpretationStreamEvent>.error(failure);
    }
    final controller = streamController;
    if (controller != null) return controller.stream;
    return Stream.value(
      InterpretationDoneStreamEvent(
        sequence: 1,
        interpretation: _interpretation(domain),
      ),
    );
  }
}

Interpretation _interpretation(InterpretationDomain domain) => Interpretation(
  domain: domain,
  timeScope: InterpretationTimeScope.day,
  scopeDate: DateTime(2026, 9, 22),
  mode: ConversationMode.vedic,
  interpretationStyle: ReadingVoiceEnum.beginnerFriendly,
  interpretationLength: ReadingDepthEnum.brief,
  content: switch (domain) {
    InterpretationDomain.career => 'Career reading',
    InterpretationDomain.summary => 'Summary reading',
    _ => 'Health reading',
  },
  generatedAt: DateTime(2026, 9, 22, 8),
);
