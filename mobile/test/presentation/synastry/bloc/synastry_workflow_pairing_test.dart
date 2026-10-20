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
import 'package:lifelight/presentation/synastry/bloc/synastry_workflow_bloc.dart';

/// F-03 pairs each saved partner with its own most recent reading, and the
/// one-step sheet must stay open until creation actually succeeds.
void main() {
  test('pairs every saved partner with its newest reading', () async {
    final repository = _SynastryRepository();
    final bloc = SynastryWorkflowBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const SynastryWorkflowEvent.started());
    final ready = await bloc.stream.firstWhere(
      (state) => state.status.isSuccess,
    );

    expect(ready.latestTurnFor('p1')?.id, 't-new');
    expect(ready.latestTurnFor('p2')?.id, 't-p2');
    expect(ready.latestTurnFor('p3'), isNull);
  });

  test(
    'a partner whose only reading is pending reports a pending pairing',
    () async {
      final repository = _SynastryRepository();
      final bloc = SynastryWorkflowBloc(repository);
      addTearDown(bloc.close);

      bloc.add(const SynastryWorkflowEvent.started());
      final ready = await bloc.stream.firstWhere(
        (state) => state.status.isSuccess,
      );

      expect(ready.latestTurnFor('p2')?.status, SynastryTurnStatus.pending);
    },
  );

  for (final (profileId, expectedWindow) in [
    ('p1', SynastryWindowPreset.sevenYears),
    ('p2', SynastryWindowPreset.oneYear),
    ('p3', SynastryWindowPreset.threeYears),
  ]) {
    test(
      'fresh workflow reopens $profileId with its saved range or default',
      () async {
        final repository = _SynastryRepository()
          ..savedTurns = [
            _turn(
              't-seven',
              'p1',
              SynastryTurnStatus.answeredOpened,
              DateTime.utc(2026, 9, 23),
              window: SynastryWindowPreset.sevenYears,
            ),
            _turn(
              't-one',
              'p2',
              SynastryTurnStatus.answeredOpened,
              DateTime.utc(2026, 9, 23),
              window: SynastryWindowPreset.oneYear,
            ),
          ];
        final bloc = SynastryWorkflowBloc(repository);
        addTearDown(bloc.close);
        bloc.add(const SynastryWorkflowEvent.started());
        await bloc.stream.firstWhere((state) => state.status.isSuccess);

        bloc.add(SynastryWorkflowEvent.profileOpened(profileId));
        await bloc.stream.firstWhere((state) => state.submitStatus.isSuccess);

        expect(repository.lastWindow, expectedWindow);
        bloc.add(const SynastryWorkflowEvent.submissionHandled());
        await bloc.stream.firstWhere((state) => state.pendingTurn == null);
      },
    );
  }

  test('accepted and polled turns keep the partner pairing current', () async {
    final repository = _SynastryRepository();
    final bloc = SynastryWorkflowBloc(repository);
    addTearDown(bloc.close);
    bloc.add(const SynastryWorkflowEvent.started());
    await bloc.stream.firstWhere((state) => state.status.isSuccess);

    bloc.add(const SynastryWorkflowEvent.profileOpened('p3'));
    final accepted = await bloc.stream.firstWhere(
      (state) => state.submitStatus.isSuccess,
    );
    expect(accepted.latestTurnFor('p3')?.id, 't-accepted');
    expect(accepted.latestTurnFor('p1')?.id, 't-new');

    bloc.add(const SynastryWorkflowEvent.pendingTurnPolled());
    final answered = await bloc.stream.firstWhere(
      (state) => state.pendingTurn?.status == SynastryTurnStatus.answeredSealed,
    );
    expect(
      answered.latestTurnFor('p3')?.status,
      SynastryTurnStatus.answeredSealed,
    );
    bloc.add(const SynastryWorkflowEvent.submissionHandled());
    final dismissed = await bloc.stream.firstWhere(
      (state) => state.pendingTurn == null,
    );
    expect(
      dismissed.latestTurnFor('p3')?.status,
      SynastryTurnStatus.answeredSealed,
    );
  });

  test('a failed reading load still surfaces partners and wallet', () async {
    final repository = _SynastryRepository()..turnsFail = true;
    final bloc = SynastryWorkflowBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const SynastryWorkflowEvent.started());
    final ready = await bloc.stream.firstWhere(
      (state) => state.status.isSuccess,
    );

    expect(ready.profiles, hasLength(3));
    expect(ready.wallet, isNotNull);
    expect(ready.latestTurnFor('p1'), isNull);
  });

  test(
    'finds a partner whose newest reading is beyond the first page',
    () async {
      final repository = _SynastryRepository()..paginate = true;
      final bloc = SynastryWorkflowBloc(repository);
      addTearDown(bloc.close);

      bloc.add(const SynastryWorkflowEvent.started());
      final ready = await bloc.stream.firstWhere(
        (state) => state.status.isSuccess,
      );

      expect(
        ready.latestTurnFor('p3')?.id,
        't-p3',
        reason: 'p3 only appears on page 2, so page 1 alone cannot pair it',
      );
      expect(ready.latestTurnFor('p1')?.id, 't-new');
    },
  );

  test('stops scanning reading pages at the bound', () async {
    final repository = _SynastryRepository()..endlessPages = true;
    final bloc = SynastryWorkflowBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const SynastryWorkflowEvent.started());
    await bloc.stream.firstWhere((state) => state.status.isSuccess);

    expect(
      repository.pagesFetched.length,
      lessThanOrEqualTo(5),
      reason: 'a server that always reports another page must not loop',
    );
  });

  test('keeps partners already paired when a later page fails', () async {
    final repository = _SynastryRepository()..failOnPage = 2;
    final bloc = SynastryWorkflowBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const SynastryWorkflowEvent.started());
    final ready = await bloc.stream.firstWhere(
      (state) => state.status.isSuccess,
    );

    expect(ready.latestTurnFor('p1')?.id, 't-new');
    expect(ready.latestTurnFor('p3'), isNull);
    expect(ready.profiles, hasLength(3));
  });

  test(
    'creation reports in-flight then success so the sheet can wait',
    () async {
      final repository = _SynastryRepository();
      final gate = Completer<SynastryProfile>();
      repository.createFuture = gate.future;
      final bloc = SynastryWorkflowBloc(repository);
      addTearDown(bloc.close);
      bloc.add(const SynastryWorkflowEvent.started());
      await bloc.stream.firstWhere((state) => state.status.isSuccess);

      bloc.add(const SynastryWorkflowEvent.profileCreated(_input));
      await bloc.stream.firstWhere((state) => state.isCreatingProfile);

      gate.complete(repository.createdProfile);
      final done = await bloc.stream.firstWhere(
        (state) => state.profileCreatedId != null,
      );

      expect(done.isCreatingProfile, isFalse);
      expect(done.profileCreatedId, 'p-new');
      expect(done.error, isNull);
    },
  );

  test(
    'a failed creation clears in-flight and reports no created partner',
    () async {
      final repository = _SynastryRepository()..createFails = true;
      final bloc = SynastryWorkflowBloc(repository);
      addTearDown(bloc.close);
      bloc.add(const SynastryWorkflowEvent.started());
      await bloc.stream.firstWhere((state) => state.status.isSuccess);

      bloc.add(const SynastryWorkflowEvent.profileCreated(_input));
      final failed = await bloc.stream.firstWhere(
        (state) => state.error != null,
      );

      expect(failed.isCreatingProfile, isFalse);
      expect(failed.profileCreatedId, isNull);
    },
  );
}

const _input = CreateSynastryProfile(
  name: 'Thanh Ha',
  birthDate: '1999-04-12',
  birthTime: '08:45:00',
  birthCity: 'Hanoi',
  timezone: 'Asia/Ho_Chi_Minh',
  latitude: 21.0285,
  longitude: 105.8542,
  gender: SynastryProfileGender.female,
);

SynastryProfile _profile(String id, String name) => SynastryProfile(
  id: id,
  name: name,
  birthDate: '1992-04-18',
  birthTime: '07:30:00',
  birthCity: 'Hanoi',
  timezone: 'Asia/Ho_Chi_Minh',
  latitude: 21.0285,
  longitude: 105.8542,
  gender: SynastryProfileGender.female,
  status: SynastryProfileStatus.active,
  createdAt: DateTime.utc(2026, 9, 23),
);

SynastryTurn _turn(
  String id,
  String profileId,
  SynastryTurnStatus status,
  DateTime createdAt, {
  SynastryWindowPreset window = SynastryWindowPreset.threeYears,
}) => SynastryTurn(
  id: id,
  profileId: profileId,
  relationshipIntent: SynastryRelationshipIntent.love,
  astrologyMode: AstrologyMode.western,
  dashaWindowPreset: window,
  status: status,
  createdAt: createdAt,
);

final class _SynastryRepository implements ISynastryRepository {
  bool turnsFail = false;
  bool paginate = false;
  bool endlessPages = false;
  int? failOnPage;
  bool createFails = false;
  final pagesFetched = <int>[];
  Future<SynastryProfile>? createFuture;
  List<SynastryTurn>? savedTurns;
  SynastryWindowPreset? lastWindow;
  SynastryTurn? acceptedTurn;

  SynastryProfile get createdProfile => _profile('p-new', 'Thanh Ha');

  @override
  Future<List<SynastryProfile>> getProfiles() async => [
    _profile('p1', 'Anjali'),
    _profile('p2', 'Minh Ha'),
    _profile('p3', 'Thu Ha'),
  ];

  @override
  Future<SynastryWallet> getWallet() async => const SynastryWallet(
    turnsRemaining: 3,
    turnGrant: 4,
    profilesUsed: 3,
    profileCap: 4,
    tier: SynastryTier.pro,
    canCreateProfile: true,
    contentLocked: false,
  );

  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) async {
    if (savedTurns case final turns?) {
      return SynastryTurnPage(turns: turns, hasNextPage: false);
    }
    if (turnsFail) {
      throw ApiException.customError(errorMessage: 'turns unavailable');
    }
    if (page == failOnPage) {
      throw ApiException.customError(errorMessage: 'page unavailable');
    }
    if (endlessPages) {
      pagesFetched.add(page);
      return const SynastryTurnPage(turns: [], hasNextPage: true);
    }
    if (failOnPage != null) {
      pagesFetched.add(page);
      return SynastryTurnPage(
        turns: [
          _turn(
            't-new',
            'p1',
            SynastryTurnStatus.answeredSealed,
            DateTime.utc(2026, 9, 20),
          ),
        ],
        hasNextPage: true,
      );
    }
    if (paginate) {
      pagesFetched.add(page);
      if (page == 1) {
        return SynastryTurnPage(
          turns: [
            _turn(
              't-new',
              'p1',
              SynastryTurnStatus.answeredSealed,
              DateTime.utc(2026, 9, 20),
            ),
            _turn(
              't-p2',
              'p2',
              SynastryTurnStatus.pending,
              DateTime.utc(2026, 9, 18),
            ),
          ],
          hasNextPage: true,
        );
      }
      return SynastryTurnPage(
        turns: [
          _turn(
            't-old',
            'p1',
            SynastryTurnStatus.answeredOpened,
            DateTime.utc(2026, 8),
          ),
          _turn(
            't-p3',
            'p3',
            SynastryTurnStatus.answeredOpened,
            DateTime.utc(2026, 7),
          ),
        ],
        hasNextPage: false,
      );
    }
    return SynastryTurnPage(
      turns: [
        _turn(
          't-old',
          'p1',
          SynastryTurnStatus.answeredOpened,
          DateTime.utc(2026, 8),
        ),
        _turn(
          't-new',
          'p1',
          SynastryTurnStatus.answeredSealed,
          DateTime.utc(2026, 9, 20),
        ),
        _turn(
          't-p2',
          'p2',
          SynastryTurnStatus.pending,
          DateTime.utc(2026, 9, 22),
        ),
      ],
      hasNextPage: false,
    );
  }

  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) async {
    if (createFails) {
      throw ApiException.customError(errorMessage: 'create failed');
    }
    return createFuture ?? createdProfile;
  }

  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) async {
    lastWindow = windowPreset;
    return acceptedTurn = _turn(
      't-accepted',
      profileId,
      SynastryTurnStatus.pending,
      DateTime.utc(2026, 9, 24),
      window: windowPreset,
    );
  }

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> getTurn(String turnId) async => _turn(
    turnId,
    acceptedTurn!.profileId,
    SynastryTurnStatus.answeredSealed,
    acceptedTurn!.createdAt,
    window: acceptedTurn!.dashaWindowPreset,
  );

  @override
  Future<SynastryTurn> openTurn(String turnId) => throw UnimplementedError();
}
