import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/onboarding/entities/onboarding_signature.dart';
import 'package:astara/domain/onboarding/i_first_glimpse_repository.dart';
import 'package:astara/presentation/aha_moment/cubit/first_glimpse_cubit.dart';

class _Repository implements IFirstGlimpseRepository {
  int calls = 0;
  Completer<List<OnboardingSignature>> pending = Completer();
  @override
  Future<List<OnboardingSignature>> getSignatures() {
    calls++;
    return pending.future;
  }
}

void main() {
  test(
    'repeated loads share one request; empty success remains retryable',
    () async {
      final repository = _Repository();
      final cubit = FirstGlimpseCubit(repository);
      final load = cubit.load();
      await cubit.load();
      expect(repository.calls, 1);
      expect(cubit.state.status, AppBlocStatus.loading);
      repository.pending.complete([]);
      await load;
      expect(cubit.state.status, AppBlocStatus.success);
      expect(cubit.state.signatures, isEmpty);
      repository.pending = Completer();
      final retry = cubit.load();
      repository.pending.complete(const [
        OnboardingSignature(id: 's', insight: 'Saved', question: '?'),
      ]);
      await retry;
      expect(repository.calls, 2);
      expect(cubit.state.signatures.single.insight, 'Saved');
      await cubit.close();
    },
  );
  test('a typed network failure can retry', () async {
    final repository = _Repository();
    final cubit = FirstGlimpseCubit(repository);
    final load = cubit.load();
    repository.pending.completeError(
      const AppFailure(AppFailureReason.unknown),
    );
    await load;
    expect(cubit.state.status, AppBlocStatus.failure);
    repository.pending = Completer();
    final retry = cubit.load();
    repository.pending.complete([]);
    await retry;
    expect(cubit.state.status, AppBlocStatus.success);
    await cubit.close();
  });
  test('closing an account route discards its pending response', () async {
    final repository = _Repository();
    final cubit = FirstGlimpseCubit(repository);
    final load = cubit.load();
    await cubit.close();
    repository.pending.complete(const [
      OnboardingSignature(id: 'old-account', insight: 'Private', question: '?'),
    ]);
    await load;
    expect(cubit.state.signatures, isEmpty);
  });
}
