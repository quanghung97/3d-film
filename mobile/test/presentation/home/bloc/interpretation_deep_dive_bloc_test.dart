import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_time_scope.dart';
import 'package:lifelight/domain/interpretation/i_interpretation_repository.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';

void main() {
  group('InterpretationDeepDiveBloc', () {
    test('loads a selected domain and exposes the generated content', () async {
      final bloc = InterpretationDeepDiveBloc(_FakeInterpretationRepository());

      final settled = _waitForSettledState(bloc);
      bloc.add(
        const InterpretationDeepDiveEvent.started(
          domain: InterpretationDomain.career,
        ),
      );
      await settled;

      expect(bloc.state.status, AppBlocStatus.success);
      expect(bloc.state.domain, InterpretationDomain.career);
      expect(bloc.state.interpretation?.content, 'Career reading');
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
          const InterpretationDeepDiveEvent.started(
            domain: InterpretationDomain.health,
          ),
        );
        await settled;

        expect(bloc.state.status, AppBlocStatus.failure);
        expect(bloc.state.interpretation, isNull);
        await bloc.close();
      },
    );

    test('ignores an older response after the user switches domains', () async {
      final firstGate = Completer<void>();
      final repository = _FakeInterpretationRepository()
        ..pendingByDomain[InterpretationDomain.health] = firstGate.future;
      final bloc = InterpretationDeepDiveBloc(repository);

      bloc.add(
        const InterpretationDeepDiveEvent.started(
          domain: InterpretationDomain.health,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      bloc.add(
        const InterpretationDeepDiveEvent.started(
          domain: InterpretationDomain.career,
        ),
      );
      await _waitForSettledState(bloc);

      firstGate.complete();
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.domain, InterpretationDomain.career);
      expect(bloc.state.interpretation?.domain, InterpretationDomain.career);
      await bloc.close();
    });
  });
}

Future<InterpretationDeepDiveState> _waitForSettledState(
  InterpretationDeepDiveBloc bloc,
) => bloc.stream.where((state) => !state.isBusy).first;

final class _FakeInterpretationRepository implements IInterpretationRepository {
  ApiException? failure;
  final pendingByDomain = <InterpretationDomain, Future<void>>{};

  @override
  Future<Interpretation> getDeepDive({
    required InterpretationDomain domain,
  }) async {
    final pending = pendingByDomain[domain];
    if (pending != null) await pending;
    final failure = this.failure;
    if (failure != null) throw failure;
    return Interpretation(
      domain: domain,
      timeScope: InterpretationTimeScope.day,
      scopeDate: DateTime(2026, 9, 22),
      mode: ConversationMode.vedic,
      interpretationStyle: ReadingVoiceEnum.beginnerFriendly,
      interpretationLength: ReadingDepthEnum.brief,
      content: domain == InterpretationDomain.career
          ? 'Career reading'
          : 'Health reading',
      generatedAt: DateTime(2026, 9, 22, 8),
    );
  }
}
