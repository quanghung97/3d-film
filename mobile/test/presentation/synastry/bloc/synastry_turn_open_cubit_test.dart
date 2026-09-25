import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn_page.dart';
import 'package:lifelight/domain/synastry/entities/synastry_wallet.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_turn_open_cubit.dart';

void main() {
  test('open() emits loading then success with the opened turn', () async {
    final cubit = SynastryTurnOpenCubit(_Repository());
    addTearDown(cubit.close);

    final future = cubit.open('t1');
    expect(cubit.state.status, AppBlocStatus.loading);
    await future;

    expect(cubit.state.status, AppBlocStatus.success);
    expect(cubit.state.turn?.id, 't1');
  });

  test('open() emits failure and surfaces the ApiException', () async {
    final cubit = SynastryTurnOpenCubit(_Repository.error());
    addTearDown(cubit.close);

    await cubit.open('t1');

    expect(cubit.state.status, AppBlocStatus.failure);
    expect(cubit.state.error, isNotNull);
    expect(cubit.state.turn, isNull);
  });

  test(
    'a second open() call while the first is in flight is a no-op',
    () async {
      final gate = Completer<SynastryTurn>();
      final repository = _Repository(gate: gate);
      final cubit = SynastryTurnOpenCubit(repository);
      addTearDown(cubit.close);

      final first = cubit.open('t1');
      final second = cubit.open('t1');

      gate.complete(_turn());
      await first;
      await second;

      expect(repository.openCalls, ['t1']);
    },
  );

  test('after a failure, open() can be called again (retry)', () async {
    final repository = _Repository.error();
    final cubit = SynastryTurnOpenCubit(repository);
    addTearDown(cubit.close);

    await cubit.open('t1');
    expect(cubit.state.status, AppBlocStatus.failure);

    repository.stopFailing();
    await cubit.open('t1');

    expect(cubit.state.status, AppBlocStatus.success);
    expect(repository.openCalls, ['t1', 't1']);
  });
}

SynastryTurn _turn() => SynastryTurn(
  id: 't1',
  profileId: 'p1',
  relationshipIntent: SynastryRelationshipIntent.love,
  astrologyMode: AstrologyMode.western,
  dashaWindowPreset: SynastryWindowPreset.threeYears,
  status: SynastryTurnStatus.answeredOpened,
  createdAt: DateTime.utc(2026, 9, 20),
);

final class _Repository implements ISynastryRepository {
  _Repository({this.gate}) : _error = null;
  _Repository.error()
    : gate = null,
      _error = ApiException.customError(errorMessage: 'offline');

  final Completer<SynastryTurn>? gate;
  ApiException? _error;
  final openCalls = <String>[];

  void stopFailing() => _error = null;

  @override
  Future<SynastryTurn> getTurn(String turnId) => throw UnimplementedError();

  @override
  Future<SynastryTurn> openTurn(String turnId) async {
    openCalls.add(turnId);
    if (_error case final error?) throw error;
    final gateFuture = gate;
    if (gateFuture != null) return gateFuture.future;
    return _turn();
  }

  @override
  Future<List<SynastryProfile>> getProfiles() async => const [];

  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) =>
      throw UnimplementedError();

  @override
  Future<SynastryWallet> getWallet() => throw UnimplementedError();

  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) => throw UnimplementedError();
}
