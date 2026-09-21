import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/rectification/entities/rectification_recommendation.dart';
import 'package:lifelight/domain/rectification/entities/rectification_session.dart';
import 'package:lifelight/domain/rectification/entities/rectification_turn_event.dart';
import 'package:lifelight/domain/rectification/entities/time_window.dart';
import 'package:lifelight/domain/rectification/i_rectification_repository.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_entry_cubit/rectification_entry_cubit.dart';

import '../../../support/fake_rectification_repository.dart';

void main() {
  group('RectificationEntryCubit', () {
    test('resolves a destination from the repository', () async {
      final repository = FakeRectificationRepository();
      final cubit = RectificationEntryCubit(repository);

      await cubit.entryRequested();

      expect(cubit.state.status, AppBlocStatus.success);
      // No session yet, so the always-free first one is still available.
      expect(cubit.state.target, RectificationEntryTarget.intro);
      await cubit.close();
    });

    test('routes a spent free tier to the paywall, reading the rule from the '
        'recommendation rather than restating it here', () async {
      final repository = FakeRectificationRepository()
        ..plan = PaymentPlan.free;
      // Burn the free first session so quota starts to apply.
      await repository.startSession(knownTime: '14:00').toList();
      final cubit = RectificationEntryCubit(repository);

      await cubit.entryRequested();

      expect(cubit.state.target, RectificationEntryTarget.paywall);
      await cubit.close();
    });

    test('surfaces a repository failure as a typed error, with no '
        'destination to act on', () async {
      final cubit = RectificationEntryCubit(_FailingRepository());

      await cubit.entryRequested();

      expect(cubit.state.status, AppBlocStatus.failure);
      expect(cubit.state.error, isA<ApiException>());
      expect(cubit.state.target, isNull);
      await cubit.close();
    });

    test('a rapid double tap resolves once', () async {
      final gate = Completer<void>();
      final repository = _GatedRecommendationRepository(
        FakeRectificationRepository(),
        gate.future,
      );
      final cubit = RectificationEntryCubit(repository);

      final first = cubit.entryRequested();
      final second = cubit.entryRequested();
      gate.complete();
      await Future.wait([first, second]);

      expect(repository.callCount, 1);
      await cubit.close();
    });

    test('re-reads before navigating, since the swap window and allowance '
        'move server-side between taps', () async {
      final repository = _CountingRecommendationRepository(
        FakeRectificationRepository(),
      );
      final cubit = RectificationEntryCubit(repository);

      await cubit.entryRequested();
      cubit.destinationHandled();
      await cubit.entryRequested();

      expect(repository.callCount, 2);
      expect(cubit.state.target, RectificationEntryTarget.intro);
      await cubit.close();
    });

    test('answers a second tap from the cached refusal, since a refusal '
        'sends the user nowhere and cannot go stale in their favour without '
        'their plan changing', () async {
      final fake = FakeRectificationRepository()..plan = PaymentPlan.free;
      await fake.startSession(knownTime: '14:00').toList();
      final repository = _CountingRecommendationRepository(fake);
      final cubit = RectificationEntryCubit(repository);

      await cubit.entryRequested(currentPlan: PaymentPlan.free);
      expect(cubit.state.target, RectificationEntryTarget.paywall);
      cubit.destinationHandled();
      await cubit.entryRequested(currentPlan: PaymentPlan.free);

      expect(repository.callCount, 1);
      expect(cubit.state.target, RectificationEntryTarget.paywall);
      await cubit.close();
    });

    test('re-reads a cached refusal once the plan has changed under it, '
        'so a fresh subscriber is not sent back to the paywall', () async {
      final fake = FakeRectificationRepository()..plan = PaymentPlan.free;
      await fake.startSession(knownTime: '14:00').toList();
      final repository = _CountingRecommendationRepository(fake);
      final cubit = RectificationEntryCubit(repository);

      await cubit.entryRequested(currentPlan: PaymentPlan.free);
      cubit.destinationHandled();
      fake.plan = PaymentPlan.pro;
      await cubit.entryRequested(currentPlan: PaymentPlan.pro);

      expect(repository.callCount, 2);
      expect(cubit.state.target, RectificationEntryTarget.intro);
      await cubit.close();
    });

    test('cacheInvalidated drops the cached refusal, so returning to Home '
        'starts the next tap from the server again', () async {
      final fake = FakeRectificationRepository()..plan = PaymentPlan.free;
      await fake.startSession(knownTime: '14:00').toList();
      final repository = _CountingRecommendationRepository(fake);
      final cubit = RectificationEntryCubit(repository);

      await cubit.entryRequested(currentPlan: PaymentPlan.free);
      cubit.cacheInvalidated();
      await cubit.entryRequested(currentPlan: PaymentPlan.free);

      expect(repository.callCount, 2);
      await cubit.close();
    });

    test('destinationHandled clears the resolved destination so the next tap '
        'emits a fresh one instead of replaying it', () async {
      final cubit = RectificationEntryCubit(FakeRectificationRepository());
      await cubit.entryRequested();
      expect(cubit.state.target, isNotNull);

      cubit.destinationHandled();

      expect(cubit.state.target, isNull);
      expect(cubit.state.status, AppBlocStatus.initial);
      await cubit.close();
    });
  });
}

/// Fails `loadRecommendation` with a typed [ApiException].
final class _FailingRepository extends _DelegatingRepository {
  _FailingRepository() : super(FakeRectificationRepository());

  @override
  Future<RectificationRecommendation> loadRecommendation() async =>
      throw ApiException.customError(errorMessage: 'boom');
}

/// Holds `loadRecommendation` open until [_gate] completes and counts calls,
/// so a double tap can be observed mid-flight.
final class _GatedRecommendationRepository extends _DelegatingRepository {
  _GatedRecommendationRepository(super.delegate, this._gate);

  final Future<void> _gate;
  int callCount = 0;

  @override
  Future<RectificationRecommendation> loadRecommendation() async {
    callCount++;
    await _gate;
    return super.loadRecommendation();
  }
}

/// Counts `loadRecommendation` calls without delaying them.
final class _CountingRecommendationRepository extends _DelegatingRepository {
  _CountingRecommendationRepository(super.delegate);

  int callCount = 0;

  @override
  Future<RectificationRecommendation> loadRecommendation() {
    callCount++;
    return super.loadRecommendation();
  }
}

/// Forwards every contract member to a delegate, so each fixture above only
/// overrides the one method it is about.
base class _DelegatingRepository implements IRectificationRepository {
  _DelegatingRepository(this._delegate);

  final IRectificationRepository _delegate;

  @override
  Future<RectificationRecommendation> loadRecommendation() =>
      _delegate.loadRecommendation();

  @override
  Future<RectificationSession?> loadCurrentSession() =>
      _delegate.loadCurrentSession();

  @override
  Stream<RectificationTurnEvent> startSession({
    String? knownTime,
    TimeWindow? estimatedWindow,
  }) => _delegate.startSession(
    knownTime: knownTime,
    estimatedWindow: estimatedWindow,
  );

  @override
  Stream<RectificationTurnEvent> sendAnswer({
    required String sessionId,
    required String message,
  }) => _delegate.sendAnswer(sessionId: sessionId, message: message);

  @override
  Future<RectificationSession> apply({
    required String sessionId,
    required String proposedTimeId,
  }) => _delegate.apply(sessionId: sessionId, proposedTimeId: proposedTimeId);

  @override
  Future<RectificationSession> swap({
    required String sessionId,
    required String proposedTimeId,
  }) => _delegate.swap(sessionId: sessionId, proposedTimeId: proposedTimeId);
}
