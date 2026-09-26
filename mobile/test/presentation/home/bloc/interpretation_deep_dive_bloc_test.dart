import 'dart:async';

import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_time_scope.dart';
import 'package:lifelight/domain/interpretation/i_interpretation_repository.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';

void main() {
  group('InterpretationDeepDiveBloc', () {
    test(
      'background failure stays local and refresh cancels only its own stream',
      () async {
        final streams = <StreamController<InterpretationStreamEvent>>[];
        final repository = _FakeInterpretationRepository()
          ..streamFactory = (_) {
            final controller = StreamController<InterpretationStreamEvent>();
            streams.add(controller);
            return controller.stream;
          };
        final bloc = InterpretationDeepDiveBloc(repository);
        addTearDown(() async {
          await bloc.close();
          for (final controller in streams) {
            await controller.close();
          }
        });
        Future<void> dispatch(InterpretationDeepDiveEvent event) async {
          bloc.add(event);
          await Future<void>.delayed(Duration.zero);
        }

        final user = UserEntity.empty();
        await dispatch(
          InterpretationDeepDiveEvent.started(
            domain: InterpretationDomain.summary,
            user: user,
          ),
        );
        await dispatch(
          InterpretationDeepDiveEvent.domainChanged(
            domain: InterpretationDomain.health,
            user: user,
          ),
        );
        streams[0].addError(const InterpretationStreamException('transport'));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.domain, InterpretationDomain.health);
        expect(bloc.state.isBusy, isTrue);
        expect(streams[1].hasListener, isTrue);
        await dispatch(
          InterpretationDeepDiveEvent.domainChanged(
            domain: InterpretationDomain.summary,
            user: user,
          ),
        );
        expect(bloc.state.status, AppBlocStatus.loading);
        expect(streams, hasLength(3));
        await dispatch(
          InterpretationDeepDiveEvent.refreshed(
            domain: InterpretationDomain.summary,
            user: user,
          ),
        );
        expect(streams, hasLength(4));
        await dispatch(
          InterpretationDeepDiveEvent.refreshed(
            domain: InterpretationDomain.summary,
            user: user,
          ),
        );
        expect(streams[2].hasListener, isFalse);
        expect(streams[1].hasListener, isTrue);
        expect(streams[3].hasListener, isFalse);
        expect(streams[4].hasListener, isTrue);
        await bloc.close();
        expect(streams.every((controller) => !controller.hasListener), isTrue);
      },
    );

    test(
      'keeps background streams and reuses partial and completed readings',
      () async {
        final controllers =
            <
              InterpretationDomain,
              StreamController<InterpretationStreamEvent>
            >{};
        final calls = <InterpretationDomain>[];
        final repository = _FakeInterpretationRepository()
          ..streamFactory = (domain) {
            calls.add(domain);
            return (controllers[domain] ??=
                    StreamController<InterpretationStreamEvent>())
                .stream;
          };
        final bloc = InterpretationDeepDiveBloc(repository);
        addTearDown(() async {
          await bloc.close();
          for (final controller in controllers.values) {
            await controller.close();
          }
        });
        Future<void> select(InterpretationDomain domain) async {
          bloc.add(
            InterpretationDeepDiveEvent.domainChanged(
              domain: domain,
              user: UserEntity.empty(),
            ),
          );
          await Future<void>.delayed(Duration.zero);
        }

        await select(InterpretationDomain.summary);
        controllers[InterpretationDomain.summary]!.add(
          const InterpretationTextDeltaStreamEvent(
            sequence: 1,
            content: 'Partial',
          ),
        );
        await Future<void>.delayed(Duration.zero);
        await select(InterpretationDomain.career);
        expect(controllers[InterpretationDomain.summary]!.hasListener, isTrue);
        controllers[InterpretationDomain.summary]!.add(
          const InterpretationTextDeltaStreamEvent(
            sequence: 2,
            content: ' reading',
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.domain, InterpretationDomain.career);
        expect(bloc.state.streamingContent, isEmpty);
        await select(InterpretationDomain.summary);
        expect(bloc.state.streamingContent, 'Partial reading');
        expect(bloc.state.isBusy, isTrue);
        await select(InterpretationDomain.career);
        controllers[InterpretationDomain.summary]!.add(
          InterpretationDoneStreamEvent(
            sequence: 3,
            interpretation: _interpretation(InterpretationDomain.summary),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.domain, InterpretationDomain.career);
        expect(bloc.state.isBusy, isTrue);
        expect(controllers[InterpretationDomain.career]!.hasListener, isTrue);
        await select(InterpretationDomain.summary);
        expect(bloc.state.streamingContent, 'Summary reading');
        expect(bloc.state.status, AppBlocStatus.success);
        expect(calls, [
          InterpretationDomain.summary,
          InterpretationDomain.career,
        ]);
      },
    );

    test(
      'a delayed cancellation cannot overwrite the newest domain stream',
      () async {
        final cancelGate = Completer<void>();
        final first = StreamController<InterpretationStreamEvent>(
          onCancel: () => cancelGate.future,
        );
        final latest = StreamController<InterpretationStreamEvent>.broadcast();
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
        (state) => state.streamingContent == 'First chunk',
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
      expect(bloc.state.streamingContent, 'Summary reading');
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
  mode: AstrologyMode.vedic,
  interpretationStyle: ReadingVoiceEnum.beginnerFriendly,
  interpretationLength: ReadingDepthEnum.brief,
  content: switch (domain) {
    InterpretationDomain.career => 'Career reading',
    InterpretationDomain.summary => 'Summary reading',
    _ => 'Health reading',
  },
  generatedAt: DateTime(2026, 9, 22, 8),
);
