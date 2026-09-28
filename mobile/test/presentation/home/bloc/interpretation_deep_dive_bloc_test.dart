import 'dart:async';

import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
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
        final summaryBloc = InterpretationDeepDiveBloc(
          repository,
          InterpretationDomain.summary,
          const NoopAnalyticsService(),
        );
        final healthBloc = InterpretationDeepDiveBloc(
          repository,
          InterpretationDomain.health,
          const NoopAnalyticsService(),
        );
        addTearDown(() async {
          await summaryBloc.close();
          await healthBloc.close();
          for (final controller in streams) {
            await controller.close();
          }
        });
        Future<void> dispatch(
          InterpretationDeepDiveBloc bloc,
          InterpretationDeepDiveEvent event,
        ) async {
          bloc.add(event);
          await Future<void>.delayed(Duration.zero);
        }

        final user = UserEntity.empty();
        await dispatch(
          summaryBloc,
          InterpretationDeepDiveEvent.started(user: user),
        );
        await dispatch(
          healthBloc,
          InterpretationDeepDiveEvent.started(user: user),
        );
        streams[0].addError(const InterpretationStreamException('transport'));
        await Future<void>.delayed(Duration.zero);
        expect(summaryBloc.state.status, AppBlocStatus.failure);
        expect(healthBloc.state.isBusy, isTrue);
        expect(streams[1].hasListener, isTrue);
        await dispatch(
          summaryBloc,
          InterpretationDeepDiveEvent.started(user: user, isRetry: true),
        );
        expect(summaryBloc.state.status, AppBlocStatus.loading);
        expect(streams, hasLength(3));
        await dispatch(
          summaryBloc,
          InterpretationDeepDiveEvent.refreshed(user: user),
        );
        expect(streams, hasLength(4));
        await dispatch(
          summaryBloc,
          InterpretationDeepDiveEvent.refreshed(user: user),
        );
        expect(streams[2].hasListener, isFalse);
        expect(streams[1].hasListener, isTrue);
        expect(streams[3].hasListener, isFalse);
        expect(streams[4].hasListener, isTrue);
        await summaryBloc.close();
        await healthBloc.close();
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
        final summaryBloc = InterpretationDeepDiveBloc(
          repository,
          InterpretationDomain.summary,
          const NoopAnalyticsService(),
        );
        final careerBloc = InterpretationDeepDiveBloc(
          repository,
          InterpretationDomain.career,
          const NoopAnalyticsService(),
        );
        addTearDown(() async {
          await summaryBloc.close();
          await careerBloc.close();
          for (final controller in controllers.values) {
            await controller.close();
          }
        });
        Future<void> load(InterpretationDeepDiveBloc bloc) async {
          bloc.add(
            InterpretationDeepDiveEvent.started(user: UserEntity.empty()),
          );
          await Future<void>.delayed(Duration.zero);
        }

        await load(summaryBloc);
        controllers[InterpretationDomain.summary]!.add(
          const InterpretationTextDeltaStreamEvent(
            sequence: 1,
            content: 'Partial',
          ),
        );
        await Future<void>.delayed(Duration.zero);
        await load(careerBloc);
        expect(controllers[InterpretationDomain.summary]!.hasListener, isTrue);
        controllers[InterpretationDomain.summary]!.add(
          const InterpretationTextDeltaStreamEvent(
            sequence: 2,
            content: ' reading',
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(careerBloc.state.streamingContent, isEmpty);
        expect(summaryBloc.state.streamingContent, 'Partial reading');
        expect(summaryBloc.state.isBusy, isTrue);
        controllers[InterpretationDomain.summary]!.add(
          InterpretationDoneStreamEvent(
            sequence: 3,
            interpretation: _interpretation(InterpretationDomain.summary),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(careerBloc.state.isBusy, isTrue);
        expect(controllers[InterpretationDomain.career]!.hasListener, isTrue);
        expect(summaryBloc.state.content, 'Summary reading');
        expect(summaryBloc.state.status, AppBlocStatus.success);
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
        final summaryBloc = InterpretationDeepDiveBloc(
          repository,
          InterpretationDomain.summary,
          const NoopAnalyticsService(),
        );
        final healthBloc = InterpretationDeepDiveBloc(
          repository,
          InterpretationDomain.health,
          const NoopAnalyticsService(),
        );
        final careerBloc = InterpretationDeepDiveBloc(
          repository,
          InterpretationDomain.career,
          const NoopAnalyticsService(),
        );
        summaryBloc.add(
          InterpretationDeepDiveEvent.started(user: UserEntity.empty()),
        );
        await Future<void>.delayed(Duration.zero);
        healthBloc.add(
          InterpretationDeepDiveEvent.started(user: UserEntity.empty()),
        );
        await Future<void>.delayed(Duration.zero);
        careerBloc.add(
          InterpretationDeepDiveEvent.started(user: UserEntity.empty()),
        );
        await Future<void>.delayed(Duration.zero);
        cancelGate.complete();
        await Future<void>.delayed(Duration.zero);
        expect(careerBloc.state.isBusy, isTrue);
        await summaryBloc.close();
        await healthBloc.close();
        await careerBloc.close();
        await first.close();
        await latest.close();
      },
    );
    test('loads a selected domain and exposes the generated content', () async {
      final bloc = InterpretationDeepDiveBloc(
        _FakeInterpretationRepository(),
        InterpretationDomain.career,
        const NoopAnalyticsService(),
      );

      final settled = _waitForSettledState(bloc);
      bloc.add(
        const InterpretationDeepDiveEvent.started(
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
      expect(bloc.state.interpretation?.domain, InterpretationDomain.career);
      await bloc.close();
    });

    test(
      'reports a repository failure without leaking transport errors',
      () async {
        final bloc = InterpretationDeepDiveBloc(
          _FakeInterpretationRepository()
            ..failure = ApiException.customError(errorMessage: 'boom'),
          InterpretationDomain.health,
          const NoopAnalyticsService(),
        );

        final settled = _waitForSettledState(bloc);
        bloc.add(InterpretationDeepDiveEvent.started(user: UserEntity.empty()));
        await settled;

        expect(bloc.state.status, AppBlocStatus.failure);
        await bloc.close();
      },
    );

    test('does not log a cancelled interpretation stream', () async {
      appTalker.cleanHistory();
      final stream = StreamController<InterpretationStreamEvent>();
      final repository = _FakeInterpretationRepository()
        ..streamController = stream;
      final bloc = InterpretationDeepDiveBloc(
        repository,
        InterpretationDomain.health,
        const NoopAnalyticsService(),
      );

      bloc.add(InterpretationDeepDiveEvent.started(user: UserEntity.empty()));
      await Future<void>.delayed(Duration.zero);

      stream.addError(const AppFailure(AppFailureReason.cancelled));
      await _waitForSettledState(bloc);

      expect(bloc.state.status, AppBlocStatus.failure);
      expect(appTalker.history, isEmpty);
      await bloc.close();
      await stream.close();
    });

    test('ignores an older response after a retry starts', () async {
      final streams = <StreamController<InterpretationStreamEvent>>[];
      final repository = _FakeInterpretationRepository()
        ..streamFactory = (_) {
          final controller = StreamController<InterpretationStreamEvent>();
          streams.add(controller);
          return controller.stream;
        };
      final bloc = InterpretationDeepDiveBloc(
        repository,
        InterpretationDomain.health,
        const NoopAnalyticsService(),
      );
      addTearDown(() async {
        await bloc.close();
        for (final stream in streams) {
          await stream.close();
        }
      });

      bloc.add(InterpretationDeepDiveEvent.started(user: UserEntity.empty()));
      await Future<void>.delayed(Duration.zero);
      bloc.add(
        InterpretationDeepDiveEvent.started(
          user: UserEntity.empty(),
          isRetry: true,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      streams.first.add(
        InterpretationDoneStreamEvent(
          sequence: 1,
          interpretation: _interpretation(InterpretationDomain.career),
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.isBusy, isTrue);
      expect(bloc.state.interpretation, isNull);
    });

    test('renders text deltas before the stream completes', () async {
      final streamController = StreamController<InterpretationStreamEvent>();
      final repository = _FakeInterpretationRepository()
        ..streamController = streamController;
      final bloc = InterpretationDeepDiveBloc(
        repository,
        InterpretationDomain.summary,
        const NoopAnalyticsService(),
      );
      addTearDown(() async {
        await streamController.close();
        await bloc.close();
      });

      bloc.add(InterpretationDeepDiveEvent.started(user: UserEntity.empty()));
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
      expect(bloc.state.content, 'Summary reading');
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
