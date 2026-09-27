import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_stream_event.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn_page.dart';
import 'package:lifelight/domain/synastry/entities/synastry_wallet.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_letters_bloc.dart';

void main() {
  group('loading the inbox', () {
    test('lists only turns that already have a result', () async {
      final bloc = SynastryLettersBloc(
        _Repository(
          pages: [
            _page([
              _turn('sealed', SynastryTurnStatus.answeredSealed),
              _turn('pending', SynastryTurnStatus.pending),
              _turn('opened', SynastryTurnStatus.answeredOpened),
              _turn('locked', SynastryTurnStatus.answeredLocked),
              _turn('failed', SynastryTurnStatus.failed),
            ]),
          ],
        ),
      );
      addTearDown(bloc.close);

      bloc.add(const SynastryLettersEvent.started());
      await bloc.stream.firstWhere((state) => state.status.isSuccess);

      expect(
        bloc.state.turns.map((t) => t.id),
        containsAll(['sealed', 'opened', 'locked']),
      );
      expect(bloc.state.turns.map((t) => t.id), isNot(contains('pending')));
      expect(bloc.state.turns.map((t) => t.id), isNot(contains('failed')));
    });

    test('surfaces a failure when the first page fails to load', () async {
      final bloc = SynastryLettersBloc(_Repository.error());
      addTearDown(bloc.close);

      bloc.add(const SynastryLettersEvent.started());
      await bloc.stream.firstWhere((state) => state.status.isFailure);

      expect(bloc.state.error, isNotNull);
      expect(bloc.state.turns, isEmpty);
    });
  });

  group('pagination', () {
    test('appends the next page without duplicating known ids', () async {
      final repository = _Repository(
        pages: [
          _page([
            _turn('t1', SynastryTurnStatus.answeredSealed),
          ], hasNextPage: true),
          _page([
            _turn('t1', SynastryTurnStatus.answeredSealed),
            _turn('t2', SynastryTurnStatus.answeredOpened),
          ]),
        ],
      );
      final bloc = SynastryLettersBloc(repository);
      addTearDown(bloc.close);

      bloc.add(const SynastryLettersEvent.started());
      await bloc.stream.firstWhere((state) => state.status.isSuccess);
      bloc.add(const SynastryLettersEvent.loadMoreRequested());
      await bloc.stream.firstWhere((state) => !state.isLoadingMore);

      expect(bloc.state.turns.map((t) => t.id), ['t1', 't2']);
      expect(repository.requestedPages, [1, 2]);
    });

    test('ignores a load-more request when no further page exists', () async {
      final repository = _Repository(
        pages: [
          _page([_turn('t1', SynastryTurnStatus.answeredSealed)]),
        ],
      );
      final bloc = SynastryLettersBloc(repository);
      addTearDown(bloc.close);

      bloc.add(const SynastryLettersEvent.started());
      await bloc.stream.firstWhere((state) => state.status.isSuccess);
      bloc.add(const SynastryLettersEvent.loadMoreRequested());
      await Future<void>.delayed(Duration.zero);

      expect(repository.requestedPages, [1]);
    });
  });

  group('notified-turn focus', () {
    test('finds a focused turn beyond the first page', () async {
      final repository = _Repository(
        pages: [
          _page([
            _turn('t1', SynastryTurnStatus.answeredSealed),
          ], hasNextPage: true),
          _page([
            _turn('t2', SynastryTurnStatus.answeredOpened),
          ], hasNextPage: true),
          _page([_turn('t3', SynastryTurnStatus.answeredLocked)]),
        ],
      );
      final bloc = SynastryLettersBloc(repository);
      addTearDown(bloc.close);

      bloc.add(const SynastryLettersEvent.started(turnId: 't3'));
      await bloc.stream.firstWhere((state) => state.status.isSuccess);

      expect(bloc.state.focusedTurnId, 't3');
      expect(bloc.state.turns.map((t) => t.id), ['t1', 't2', 't3']);
      expect(repository.requestedPages, [1, 2, 3]);
    });

    test(
      'an unknown turnId leaves the list usable with nothing focused',
      () async {
        final repository = _Repository(
          pages: [
            _page([_turn('t1', SynastryTurnStatus.answeredSealed)]),
          ],
        );
        final bloc = SynastryLettersBloc(repository);
        addTearDown(bloc.close);

        bloc.add(const SynastryLettersEvent.started(turnId: 'does-not-exist'));
        await bloc.stream.firstWhere((state) => state.status.isSuccess);

        expect(bloc.state.focusedTurnId, isNull);
        expect(bloc.state.turns.map((t) => t.id), ['t1']);
      },
    );

    test('a focus search beyond the bound stops without finding it', () async {
      final pages = [
        for (var i = 1; i <= 6; i++)
          _page([
            _turn('page$i', SynastryTurnStatus.answeredSealed),
          ], hasNextPage: true),
      ];
      final repository = _Repository(pages: pages);
      final bloc = SynastryLettersBloc(repository);
      addTearDown(bloc.close);

      bloc.add(
        const SynastryLettersEvent.started(turnId: 'never-found-beyond-cap'),
      );
      await bloc.stream.firstWhere((state) => state.status.isSuccess);

      expect(bloc.state.focusedTurnId, isNull);
      // Bounded like `SynastryWorkflowBloc._maxPairingPages`: stops scanning
      // rather than draining every page.
      expect(repository.requestedPages.length, lessThan(6));
    });
  });
}

SynastryTurnPage _page(List<SynastryTurn> turns, {bool hasNextPage = false}) =>
    SynastryTurnPage(turns: turns, hasNextPage: hasNextPage);

SynastryTurn _turn(String id, SynastryTurnStatus status) => SynastryTurn(
  id: id,
  profileId: 'p1',
  relationshipIntent: SynastryRelationshipIntent.love,
  astrologyMode: AstrologyMode.western,
  dashaWindowPreset: SynastryWindowPreset.threeYears,
  status: status,
  createdAt: DateTime.utc(2026, 9, 20),
);

final class _Repository implements ISynastryRepository {
  _Repository({required this.pages}) : _error = null;
  _Repository.error()
    : pages = const [],
      _error = const AppFailure(AppFailureReason.network);

  final List<SynastryTurnPage> pages;
  final AppFailure? _error;
  final requestedPages = <int>[];

  @override
  Future<List<SynastryProfile>> getProfiles() async => const [];

  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) =>
      throw UnimplementedError();

  @override
  Future<SynastryWallet> getWallet() => throw UnimplementedError();

  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) async {
    if (_error case final error?) throw error;
    requestedPages.add(page);
    return pages[page - 1];
  }

  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) => throw UnimplementedError();

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> getTurn(String turnId) => throw UnimplementedError();

  @override
  Future<SynastryTurn> openTurn(String turnId) => throw UnimplementedError();
}
