import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_stream_event.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn_page.dart';
import 'package:lifelight/domain/synastry/entities/synastry_wallet.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_reading_flow_bloc.dart';

/// F-06 → F-07: the one bloc that spans the envelope and the reading, so the
/// narrative subscription survives the `pushReplacement` between them.
void main() {
  test('opening a Pro turn streams the narrative into state', () async {
    final repository = _SynastryRepository()
      ..frames = [
        const SynastryTextDeltaStreamEvent(
          sequence: 1,
          turnId: 't1',
          content: 'You two ',
        ),
        const SynastryTextDeltaStreamEvent(
          sequence: 2,
          turnId: 't1',
          content: 'meet well.',
        ),
        const SynastryDoneStreamEvent(sequence: 3, turnId: 't1'),
      ];
    final bloc = SynastryReadingFlowBloc(repository);

    bloc.add(const SynastryReadingFlowEvent.openRequested('t1'));
    final done = await bloc.stream.firstWhere(
      (state) => state.streamStatus == SynastryStreamStatus.completed,
    );

    expect(done.status, AppBlocStatus.success);
    expect(done.turn?.id, 't1');
    expect(done.streamedText, 'You two meet well.');
    expect(done.lastSequence, 3);
    expect(done.isStreaming, isFalse);
    await bloc.close();
  });

  test('a replayed frame cannot append the same text twice', () async {
    final repository = _SynastryRepository()
      ..frames = [
        const SynastryTextDeltaStreamEvent(
          sequence: 1,
          turnId: 't1',
          content: 'once',
        ),
        // Same sequence again — a resumed stream may overlap.
        const SynastryTextDeltaStreamEvent(
          sequence: 1,
          turnId: 't1',
          content: 'once',
        ),
        const SynastryDoneStreamEvent(sequence: 2, turnId: 't1'),
      ];
    final bloc = SynastryReadingFlowBloc(repository);

    bloc.add(const SynastryReadingFlowEvent.openRequested('t1'));
    final done = await bloc.stream.firstWhere(
      (state) => state.streamStatus == SynastryStreamStatus.completed,
    );

    expect(done.streamedText, 'once');
    await bloc.close();
  });

  test('a teaser opens a narrative stream', () async {
    final repository = _SynastryRepository()
      ..contentAccess = SynastryContentAccess.teaser
      ..frames = [
        const SynastryTextDeltaStreamEvent(
          sequence: 1,
          turnId: 't1',
          content: 'streamed teaser',
        ),
        const SynastryDoneStreamEvent(sequence: 2, turnId: 't1'),
      ];
    final bloc = SynastryReadingFlowBloc(repository);

    bloc.add(const SynastryReadingFlowEvent.openRequested('t1'));
    final completed = await bloc.stream.firstWhere(
      (state) => state.streamStatus == SynastryStreamStatus.completed,
    );

    expect(completed.turn?.contentAccess, SynastryContentAccess.teaser);
    expect(repository.streamCalls, 1);
    expect(completed.streamedText, 'streamed teaser');
    await bloc.close();
  });

  test('a locked turn opens without opening a stream', () async {
    final repository = _SynastryRepository()
      ..contentAccess = SynastryContentAccess.locked;
    final bloc = SynastryReadingFlowBloc(repository);

    bloc.add(const SynastryReadingFlowEvent.openRequested('t1'));
    await bloc.stream.firstWhere((state) => state.status.isSuccess);
    await Future<void>.delayed(Duration.zero);

    expect(repository.streamCalls, 0);
    await bloc.close();
  });

  test('a dropped stream marks failure but keeps the revealed text', () async {
    final repository = _SynastryRepository()
      ..frames = [
        const SynastryTextDeltaStreamEvent(
          sequence: 1,
          turnId: 't1',
          content: 'half a rea',
        ),
      ]
      ..failAfterFrames = true;
    final bloc = SynastryReadingFlowBloc(repository);

    bloc.add(const SynastryReadingFlowEvent.openRequested('t1'));
    final failed = await bloc.stream.firstWhere(
      (state) => state.streamStatus == SynastryStreamStatus.failed,
    );

    expect(failed.streamedText, 'half a rea');
    // The reading itself did not fail: `resultText` still holds it all.
    expect(failed.status, AppBlocStatus.success);
    expect(failed.turn?.resultText, isNotNull);
    await bloc.close();
  });

  test('a stream closing with no terminal frame counts as a drop', () async {
    final repository = _SynastryRepository()
      ..frames = [
        const SynastryTextDeltaStreamEvent(
          sequence: 1,
          turnId: 't1',
          content: 'cut short',
        ),
      ];
    final bloc = SynastryReadingFlowBloc(repository);

    bloc.add(const SynastryReadingFlowEvent.openRequested('t1'));
    final ended = await bloc.stream.firstWhere(
      (state) => state.streamStatus == SynastryStreamStatus.failed,
    );

    expect(ended.streamedText, 'cut short');
    await bloc.close();
  });

  test('a double tap sends only one open request', () async {
    final repository = _SynastryRepository();
    final gate = Completer<SynastryTurn>();
    repository.openFuture = gate.future;
    final bloc = SynastryReadingFlowBloc(repository);

    bloc
      ..add(const SynastryReadingFlowEvent.openRequested('t1'))
      ..add(const SynastryReadingFlowEvent.openRequested('t1'));
    await bloc.stream.firstWhere((state) => state.isOpening);
    gate.complete(repository.turn());
    await bloc.stream.firstWhere((state) => state.status.isSuccess);

    expect(repository.openCalls, 1);
    await bloc.close();
  });

  test('a failed open surfaces the error and starts no stream', () async {
    final repository = _SynastryRepository()..openThrows = true;
    final bloc = SynastryReadingFlowBloc(repository);

    bloc.add(const SynastryReadingFlowEvent.openRequested('t1'));
    final failed = await bloc.stream.firstWhere(
      (state) => state.status.isFailure,
    );

    expect(failed.error, isNotNull);
    expect(repository.streamCalls, 0);
    await bloc.close();
  });

  test('closing the bloc cancels the narrative subscription', () async {
    final repository = _SynastryRepository()
      ..neverEnding = true
      ..frames = [
        const SynastryTextDeltaStreamEvent(
          sequence: 1,
          turnId: 't1',
          content: 'mid-narrative',
        ),
      ];
    final bloc = SynastryReadingFlowBloc(repository);

    bloc.add(const SynastryReadingFlowEvent.openRequested('t1'));
    await bloc.stream.firstWhere(
      (state) => state.streamStatus == SynastryStreamStatus.streaming,
    );
    await bloc.close();

    expect(repository.streamCancelled, isTrue);
  });
}

final class _SynastryRepository implements ISynastryRepository {
  int openCalls = 0;
  int streamCalls = 0;
  bool streamCancelled = false;
  bool openThrows = false;
  bool failAfterFrames = false;
  bool neverEnding = false;
  Future<SynastryTurn>? openFuture;
  SynastryContentAccess contentAccess = SynastryContentAccess.full;
  List<SynastryStreamEvent> frames = const [];

  SynastryTurn turn() => SynastryTurn(
    id: 't1',
    profileId: 'p1',
    relationshipIntent: SynastryRelationshipIntent.love,
    astrologyMode: AstrologyMode.western,
    dashaWindowPreset: SynastryWindowPreset.threeYears,
    status: SynastryTurnStatus.answeredOpened,
    createdAt: DateTime.utc(2026, 9, 23),
    contentAccess: contentAccess,
    resultText: 'the whole settled reading',
  );

  @override
  Future<SynastryTurn> openTurn(String turnId) async {
    openCalls++;
    if (openThrows) throw ApiException.customError(errorMessage: 'nope');
    return openFuture ?? turn();
  }

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) {
    streamCalls++;
    late StreamController<SynastryStreamEvent> controller;
    controller = StreamController<SynastryStreamEvent>(
      onListen: () async {
        for (final frame in frames) {
          if (controller.isClosed) return;
          controller.add(frame);
          await Future<void>.delayed(Duration.zero);
        }
        if (controller.isClosed) return;
        if (failAfterFrames) {
          controller.addError(const SynastryStreamException('dropped'));
        }
        if (!neverEnding) await controller.close();
      },
      onCancel: () => streamCancelled = true,
    );
    return controller.stream;
  }

  @override
  Future<List<SynastryProfile>> getProfiles() => throw UnimplementedError();
  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) =>
      throw UnimplementedError();
  @override
  Future<SynastryWallet> getWallet() => throw UnimplementedError();
  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) =>
      throw UnimplementedError();
  @override
  Future<SynastryTurn> getTurn(String turnId) => throw UnimplementedError();
  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) => throw UnimplementedError();
}
