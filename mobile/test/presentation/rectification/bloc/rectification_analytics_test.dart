import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/analytics/analytics_event.dart';
import 'package:lifelight/core/analytics/analytics_user_property.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/rectification/entities/rectification_message.dart';
import 'package:lifelight/domain/rectification/entities/time_window.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_qa_bloc/rectification_qa_bloc.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_swap_bloc/rectification_swap_bloc.dart';
import 'package:lifelight/presentation/rectification/qa/rectification_qa_start_args.dart';

import '../../../core/analytics/fake_analytics_service.dart';
import '../../../support/fake_rectification_repository.dart';

const _args = RectificationQaStartArgs(
  summary: 'Tôi sinh khoảng chiều',
  estimatedWindow: TimeWindow(start: '10:00', end: '14:00'),
);

void main() {
  group('rectification_start (Sheet 1 #14)', () {
    test('a first-ever session reports attempt 1 and quota_only', () async {
      final analytics = FakeAnalyticsService();
      final repository = FakeRectificationRepository();
      final bloc = RectificationQaBloc(repository, analytics);
      addTearDown(bloc.close);

      bloc.add(const RectificationQaEvent.sessionRequested(_args));
      await bloc.stream.firstWhere((state) => state.sessionId.isNotEmpty);

      expect(analytics.parametersOf(AnalyticsEvent.rectificationStart), {
        'attempt': '1',
        'billed_by': 'quota_only',
      });
    });

    test('a repeat session reports attempt 2+', () async {
      final analytics = FakeAnalyticsService();
      final repository = FakeRectificationRepository();
      await repository.applyFirstProposal();
      final bloc = RectificationQaBloc(repository, analytics);
      addTearDown(bloc.close);

      bloc.add(const RectificationQaEvent.sessionRequested(_args));
      await bloc.stream.firstWhere((state) => state.sessionId.isNotEmpty);

      expect(
        analytics.parametersOf(AnalyticsEvent.rectificationStart)?['attempt'],
        '2+',
      );
    });
  });

  group('rectification_options_ready (Sheet 1 #15)', () {
    test('the terminal turn reports the candidate count', () async {
      final analytics = FakeAnalyticsService();
      final repository = FakeRectificationRepository();
      final bloc = RectificationQaBloc(repository, analytics);
      addTearDown(bloc.close);

      final sessionId = await _driveToProposals(bloc, repository, analytics);

      expect(analytics.parametersOf(AnalyticsEvent.rectificationOptionsReady), {
        'option_count': 3,
        'session_id': sessionId,
      });
    });

    test('a session with no terminal turn yet reports nothing', () async {
      final analytics = FakeAnalyticsService();
      final repository = FakeRectificationRepository();
      final bloc = RectificationQaBloc(repository, analytics);
      addTearDown(bloc.close);

      bloc.add(const RectificationQaEvent.sessionRequested(_args));
      await bloc.stream.firstWhere((state) => state.sessionId.isNotEmpty);

      expect(
        analytics.logged(AnalyticsEvent.rectificationOptionsReady),
        isFalse,
      );
    });
  });

  group('rectification_apply (Sheet 1 #16) and life_map_unlock (#18)', () {
    test('applying reports the session, window and unlock', () async {
      final analytics = FakeAnalyticsService();
      final repository = FakeRectificationRepository();
      final bloc = RectificationQaBloc(repository, analytics);
      addTearDown(bloc.close);

      final sessionId = await _driveToProposals(bloc, repository, analytics);
      bloc.add(const RectificationQaEvent.applyRequested('proposal-1'));
      await bloc.stream.firstWhere(
        (state) => state.applyStatus == AppBlocStatus.success,
      );

      final applied = analytics.parametersOf(AnalyticsEvent.rectificationApply);
      expect(applied?['session_id'], sessionId);
      expect(
        applied?['free_swap_until'],
        isA<String>(),
        reason: 'a DateTime would be rejected by Firebase',
      );
      expect(analytics.parametersOf(AnalyticsEvent.lifeMapUnlock), {
        'source': 'rectify',
      });
      expect(
        analytics.propertyOf(AnalyticsUserProperty.freeSwapUntil),
        applied?['free_swap_until'],
      );
      expect(analytics.propertyOf(AnalyticsUserProperty.appMode), 'life_map');
    });

    test('a failed apply reports neither', () async {
      final analytics = FakeAnalyticsService();
      final repository = FakeRectificationRepository();
      final bloc = RectificationQaBloc(repository, analytics);
      addTearDown(bloc.close);

      bloc.add(const RectificationQaEvent.sessionRequested(_args));
      await bloc.stream.firstWhere((state) => state.sessionId.isNotEmpty);
      // Nothing is proposed yet, so the backend refuses the apply.
      bloc.add(const RectificationQaEvent.applyRequested('proposal-1'));
      await bloc.stream.firstWhere(
        (state) => state.applyStatus == AppBlocStatus.failure,
      );

      expect(analytics.logged(AnalyticsEvent.rectificationApply), isFalse);
      expect(analytics.logged(AnalyticsEvent.lifeMapUnlock), isFalse);
    });
  });

  group('rectification_swap (Sheet 1 #17)', () {
    test('a swap inside the window reports within_window true', () async {
      final analytics = FakeAnalyticsService();
      final repository = FakeRectificationRepository();
      final sessionId = await repository.applyFirstProposal();
      final bloc = RectificationSwapBloc(repository, analytics);
      addTearDown(bloc.close);

      bloc.add(const RectificationSwapEvent.started());
      await bloc.stream.firstWhere(
        (state) => state.status == AppBlocStatus.success,
      );
      bloc.add(const RectificationSwapEvent.optionSelected('proposal-2'));
      bloc.add(const RectificationSwapEvent.applyRequested());
      await bloc.stream.firstWhere(
        (state) => state.applyStatus == AppBlocStatus.success,
      );

      expect(analytics.parametersOf(AnalyticsEvent.rectificationSwap), {
        'session_id': sessionId,
        'within_window': 'true',
      });
    });

    test('a failed swap reports nothing', () async {
      final analytics = FakeAnalyticsService();
      final repository = FakeRectificationRepository();
      await repository.applyFirstProposal();
      final bloc = RectificationSwapBloc(repository, analytics);
      addTearDown(bloc.close);

      bloc.add(const RectificationSwapEvent.started());
      await bloc.stream.firstWhere(
        (state) => state.status == AppBlocStatus.success,
      );
      // Move past the free-swap window so the backend refuses the swap.
      repository.clock = () => DateTime.now().add(const Duration(days: 30));
      bloc.add(const RectificationSwapEvent.optionSelected('proposal-2'));
      bloc.add(const RectificationSwapEvent.applyRequested());
      await bloc.stream.firstWhere(
        (state) => state.applyStatus == AppBlocStatus.failure,
      );

      expect(analytics.logged(AnalyticsEvent.rectificationSwap), isFalse);
    });
  });

  group('never reports a free plan as billed', () {
    test('a free-plan first session is still quota_only', () async {
      final analytics = FakeAnalyticsService();
      final repository = FakeRectificationRepository()..plan = PaymentPlan.free;
      final bloc = RectificationQaBloc(repository, analytics);
      addTearDown(bloc.close);

      bloc.add(const RectificationQaEvent.sessionRequested(_args));
      await bloc.stream.firstWhere((state) => state.sessionId.isNotEmpty);

      expect(
        analytics.parametersOf(AnalyticsEvent.rectificationStart)?['billed_by'],
        'quota_only',
      );
    });
  });
}

/// Drives a bloc-owned session all the way to its terminal proposals and
/// returns its id.
Future<String> _driveToProposals(
  RectificationQaBloc bloc,
  FakeRectificationRepository repository,
  FakeAnalyticsService analytics,
) async {
  bloc.add(const RectificationQaEvent.sessionRequested(_args));
  await bloc.stream.firstWhere((state) => state.sessionId.isNotEmpty);
  while (bloc.state.proposedTimes.isEmpty) {
    bloc.add(const RectificationQaEvent.answerSubmitted('answer'));
    await bloc.stream.firstWhere(
      (state) =>
          state.sendStatus != AppBlocStatus.loading &&
          state.messages.last.deliveryStatus != MessageDeliveryStatus.sending,
    );
  }
  return bloc.state.sessionId;
}
