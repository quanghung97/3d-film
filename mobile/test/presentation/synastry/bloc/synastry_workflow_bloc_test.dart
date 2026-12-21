import 'dart:async';

import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/analytics/analytics_event.dart';
import 'package:astara/core/analytics/event_tracking_manager.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/network/api_exception.dart';
import 'package:astara/core/notifications/push_message.dart';
import 'package:astara/core/notifications/push_notification_service.dart';
import 'package:astara/domain/synastry/entities/synastry_profile.dart';
import 'package:astara/domain/synastry/entities/synastry_stream_event.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';
import 'package:astara/domain/synastry/entities/synastry_turn_page.dart';
import 'package:astara/domain/synastry/entities/synastry_wallet.dart';
import 'package:astara/domain/synastry/i_synastry_repository.dart';
import 'package:astara/presentation/synastry/bloc/synastry_workflow_bloc.dart';

import '../../../core/analytics/fake_analytics_service.dart';

void main() {
  test('resending an existing reading does not report a new request', () async {
    final analytics = FakeAnalyticsService();
    final repository = _SynastryRepository();
    final bloc = SynastryWorkflowBloc(
      repository,
      eventTracking: EventTrackingManager(analytics),
    );
    addTearDown(bloc.close);
    bloc.add(const SynastryWorkflowEvent.started());
    await bloc.stream.firstWhere((state) => state.status.isSuccess);
    bloc
      ..add(const SynastryWorkflowEvent.profileSelected('p1'))
      ..add(
        const SynastryWorkflowEvent.intentSelected(
          SynastryRelationshipIntent.love,
        ),
      )
      ..add(const SynastryWorkflowEvent.submissionRequested());
    await bloc.stream.firstWhere((state) => state.submitStatus.isSuccess);
    bloc.add(const SynastryWorkflowEvent.submissionRequested());
    await bloc.stream.firstWhere((state) => state.submitStatus.isLoading);
    await bloc.stream.firstWhere((state) => state.submitStatus.isSuccess);
    expect(repository.submitCalls, 2);
    expect(
      analytics.names.where(
        (name) => name == AnalyticsEvent.synastryRequest.wireName,
      ),
      hasLength(1),
    );
  });

  test('reports an accepted synastry request without birth details', () async {
    final analytics = FakeAnalyticsService();
    final repository = _SynastryRepository();
    final bloc = SynastryWorkflowBloc(
      repository,
      eventTracking: EventTrackingManager(analytics),
    );
    bloc.add(const SynastryWorkflowEvent.started());
    await bloc.stream.firstWhere((state) => state.status.isSuccess);

    bloc.add(
      const SynastryWorkflowEvent.partnerSaved(
        input: _input,
        intent: SynastryRelationshipIntent.friendship,
        windowPreset: SynastryWindowPreset.sevenYears,
      ),
    );
    await bloc.stream.firstWhere((state) => state.pendingTurn != null);

    expect(analytics.parametersOf(AnalyticsEvent.synastryRequest), {
      'within_quota': 'true',
    });
    expect(analytics.parametersOf(AnalyticsEvent.profileAdd), {
      'slot_used': 1,
      'slot_limit': 1,
      'relation_tag': 'friendship',
    });
    await bloc.close();
  });

  test(
    'saving a partner creates it and sends its reading in one step',
    () async {
      final repository = _SynastryRepository();
      final bloc = SynastryWorkflowBloc(repository);
      bloc.add(const SynastryWorkflowEvent.started());
      await bloc.stream.firstWhere((state) => state.status.isSuccess);

      bloc.add(
        const SynastryWorkflowEvent.partnerSaved(
          input: _input,
          intent: SynastryRelationshipIntent.friendship,
          windowPreset: SynastryWindowPreset.sevenYears,
        ),
      );

      final pending = await bloc.stream.firstWhere(
        (state) => state.pendingTurn != null,
      );

      expect(repository.createProfileCalls, 1);
      expect(repository.submitCalls, 1);
      // The reading is sent for the partner that was just created, with the
      // goal and window chosen in the same sheet.
      expect(repository.lastSubmittedProfileId, 'created-1');
      expect(repository.lastIntent, SynastryRelationshipIntent.friendship);
      expect(repository.lastWindow, SynastryWindowPreset.sevenYears);
      expect(pending.pendingTurn?.status, SynastryTurnStatus.pending);
      expect(pending.createProfileStatus.isSuccess, isTrue);

      bloc.add(const SynastryWorkflowEvent.submissionHandled());
      await bloc.close();
    },
  );

  test('a failed creation never spends a turn', () async {
    final repository = _SynastryRepository()..createProfileThrows = true;
    final analytics = FakeAnalyticsService();
    final bloc = SynastryWorkflowBloc(
      repository,
      eventTracking: EventTrackingManager(analytics),
    );
    bloc.add(const SynastryWorkflowEvent.started());
    await bloc.stream.firstWhere((state) => state.status.isSuccess);

    bloc.add(
      const SynastryWorkflowEvent.partnerSaved(
        input: _input,
        intent: SynastryRelationshipIntent.love,
        windowPreset: SynastryWindowPreset.threeYears,
      ),
    );
    final failed = await bloc.stream.firstWhere(
      (state) => state.createProfileStatus.isFailure,
    );

    expect(repository.submitCalls, 0);
    expect(analytics.logged(AnalyticsEvent.profileAdd), isFalse);
    expect(failed.pendingTurn, isNull);
    await bloc.close();
  });

  test(
    'polls the accepted turn and clears it once the reading is answered',
    () async {
      final repository = _SynastryRepository();
      final answered = SynastryTurn(
        id: 't1',
        profileId: 'p1',
        relationshipIntent: SynastryRelationshipIntent.love,
        astrologyMode: AstrologyMode.western,
        dashaWindowPreset: SynastryWindowPreset.threeYears,
        status: SynastryTurnStatus.answeredSealed,
        createdAt: DateTime.utc(2026, 9, 23),
      );
      // Still pending on the first poll, answered on the second.
      repository.getTurnResults = [repository.turn, answered];
      final bloc = SynastryWorkflowBloc(repository);
      bloc.add(const SynastryWorkflowEvent.started());
      await bloc.stream.firstWhere((state) => state.status.isSuccess);

      bloc
        ..add(const SynastryWorkflowEvent.profileSelected('p1'))
        ..add(
          const SynastryWorkflowEvent.intentSelected(
            SynastryRelationshipIntent.love,
          ),
        )
        ..add(const SynastryWorkflowEvent.submissionRequested());

      final resolved = await bloc.stream.firstWhere(
        (state) =>
            state.pendingTurn?.status == SynastryTurnStatus.answeredSealed,
      );

      expect(repository.getTurnCalls, greaterThanOrEqualTo(2));
      expect(resolved.pendingTurn?.id, 't1');
      await bloc.close();
    },
    // Two real poll ticks at the widened interval (30s each) plus overhead.
    timeout: const Timeout(Duration(seconds: 75)),
  );

  test('stops polling once the bloc is closed', () async {
    final repository = _SynastryRepository();
    final bloc = SynastryWorkflowBloc(repository);
    bloc.add(const SynastryWorkflowEvent.started());
    await bloc.stream.firstWhere((state) => state.status.isSuccess);

    bloc
      ..add(const SynastryWorkflowEvent.profileSelected('p1'))
      ..add(
        const SynastryWorkflowEvent.intentSelected(
          SynastryRelationshipIntent.love,
        ),
      )
      ..add(const SynastryWorkflowEvent.submissionRequested());
    await bloc.stream.firstWhere((state) => state.pendingTurn != null);
    await bloc.close();

    final callsAtClose = repository.getTurnCalls;
    await Future<void>.delayed(const Duration(seconds: 4));
    expect(repository.getTurnCalls, callsAtClose);
  }, timeout: const Timeout(Duration(seconds: 20)));

  test(
    'loads profiles and wallet together, defaulting to western and 3y',
    () async {
      final repository = _SynastryRepository();
      final bloc = SynastryWorkflowBloc(repository);

      bloc.add(const SynastryWorkflowEvent.started());
      final ready = await bloc.stream.firstWhere(
        (state) => state.status.isSuccess,
      );

      expect(ready.profiles.single.name, 'Anjali');
      expect(ready.wallet?.tier, SynastryTier.free);
      expect(ready.astrologyMode, AstrologyMode.western);
      expect(ready.windowPreset, SynastryWindowPreset.threeYears);
      await bloc.close();
    },
  );

  test('keeps cached profiles visible while a refresh is in flight', () async {
    final repository = _SynastryRepository();
    final bloc = SynastryWorkflowBloc(repository);
    bloc.add(const SynastryWorkflowEvent.started());
    await bloc.stream.firstWhere((state) => state.status.isSuccess);

    final gate = Completer<List<SynastryProfile>>();
    repository.pendingProfiles = gate.future;
    final refreshing = bloc.stream.firstWhere(
      (state) => state.status == AppBlocStatus.refreshing,
    );
    bloc.add(const SynastryWorkflowEvent.refreshed());
    final refreshingState = await refreshing;

    expect(refreshingState.profiles.single.name, 'Anjali');

    final completed = bloc.stream.firstWhere(
      (state) => state.status.isSuccess && state.profiles.single.name == 'Mei',
    );
    gate.complete([_profile(name: 'Mei')]);
    final completedState = await completed;
    expect(completedState.profiles.single.name, 'Mei');
    await bloc.close();
  });

  test(
    'submits the selected typed intent and range once despite repeated taps',
    () async {
      final repository = _SynastryRepository();
      final gate = Completer<SynastryTurn>();
      repository.submitFuture = gate.future;
      final bloc = SynastryWorkflowBloc(repository);
      bloc.add(const SynastryWorkflowEvent.started());
      await bloc.stream.firstWhere((state) => state.status.isSuccess);

      bloc
        ..add(const SynastryWorkflowEvent.profileSelected('p1'))
        ..add(
          const SynastryWorkflowEvent.intentSelected(
            SynastryRelationshipIntent.friendship,
          ),
        )
        ..add(
          const SynastryWorkflowEvent.windowSelected(
            SynastryWindowPreset.sevenYears,
          ),
        )
        ..add(const SynastryWorkflowEvent.modeSelected(AstrologyMode.vedic))
        ..add(const SynastryWorkflowEvent.submissionRequested())
        ..add(const SynastryWorkflowEvent.submissionRequested());
      await bloc.stream.firstWhere((state) => state.isSubmitting);
      gate.complete(repository.turn);
      final pending = await bloc.stream.firstWhere(
        (state) => state.pendingTurn != null,
      );

      expect(repository.submitCalls, 1);
      expect(repository.lastIntent, SynastryRelationshipIntent.friendship);
      expect(repository.lastMode, AstrologyMode.vedic);
      expect(repository.lastWindow, SynastryWindowPreset.sevenYears);
      expect(pending.pendingTurn?.status, SynastryTurnStatus.pending);
      await bloc.close();
    },
  );

  group('foreground push fast path', () {
    test(
      'a matching push re-checks the turn without waiting for the poll',
      () async {
        final repository = _SynastryRepository();
        final answered = SynastryTurn(
          id: 't1',
          profileId: 'p1',
          relationshipIntent: SynastryRelationshipIntent.love,
          astrologyMode: AstrologyMode.western,
          dashaWindowPreset: SynastryWindowPreset.threeYears,
          status: SynastryTurnStatus.answeredSealed,
          createdAt: DateTime.utc(2026, 9, 23),
        );
        repository.getTurnResults = [answered];
        final push = _FakePushNotificationService();
        final bloc = SynastryWorkflowBloc(
          repository,
          pushNotificationService: push,
        );
        bloc.add(const SynastryWorkflowEvent.started());
        await bloc.stream.firstWhere((state) => state.status.isSuccess);

        bloc
          ..add(const SynastryWorkflowEvent.profileSelected('p1'))
          ..add(
            const SynastryWorkflowEvent.intentSelected(
              SynastryRelationshipIntent.love,
            ),
          )
          ..add(const SynastryWorkflowEvent.submissionRequested());
        await bloc.stream.firstWhere((state) => state.pendingTurn != null);

        push.emit({'type': 'synastry-answered', 'turnId': 't1'});
        // A zero-duration flush, never a real wait — proves the state moved
        // as a direct reaction to the push, not to the periodic 3s timer.
        await Future<void>.delayed(Duration.zero);

        expect(
          bloc.state.pendingTurn?.status,
          SynastryTurnStatus.answeredSealed,
        );
        expect(repository.getTurnCalls, 1);
        await bloc.close();
      },
    );

    test(
      'a foreground push and poll resolving together emit one completion',
      () async {
        final repository = _SynastryRepository();
        final gate = Completer<SynastryTurn>();
        repository.getTurnFuture = gate.future;
        final push = _FakePushNotificationService();
        final bloc = SynastryWorkflowBloc(
          repository,
          pushNotificationService: push,
        );
        bloc.add(const SynastryWorkflowEvent.started());
        await bloc.stream.firstWhere((state) => state.status.isSuccess);
        bloc
          ..add(const SynastryWorkflowEvent.profileSelected('p1'))
          ..add(
            const SynastryWorkflowEvent.intentSelected(
              SynastryRelationshipIntent.love,
            ),
          )
          ..add(const SynastryWorkflowEvent.submissionRequested());
        await bloc.stream.firstWhere((state) => state.pendingTurn != null);

        final completions = <SynastryWorkflowState>[];
        final subscription = bloc.stream.listen((state) {
          if (state.pendingTurn?.status == SynastryTurnStatus.answeredSealed) {
            completions.add(state);
          }
        });
        bloc.add(const SynastryWorkflowEvent.pendingTurnPolled());
        push.emit({'type': 'synastry-answered', 'turnId': 't1'});
        await Future<void>.delayed(Duration.zero);
        expect(repository.getTurnCalls, 1);
        gate.complete(
          SynastryTurn(
            id: 't1',
            profileId: 'p1',
            relationshipIntent: SynastryRelationshipIntent.love,
            astrologyMode: AstrologyMode.western,
            dashaWindowPreset: SynastryWindowPreset.threeYears,
            status: SynastryTurnStatus.answeredSealed,
            createdAt: DateTime.utc(2026, 9, 23),
          ),
        );
        await Future<void>.delayed(Duration.zero);

        expect(completions, hasLength(1));
        bloc.add(const SynastryWorkflowEvent.submissionHandled());
        await subscription.cancel();
        await bloc.close();
      },
      timeout: const Timeout(Duration(seconds: 10)),
    );

    test('a push for a different turn is ignored', () async {
      final repository = _SynastryRepository();
      final push = _FakePushNotificationService();
      final bloc = SynastryWorkflowBloc(
        repository,
        pushNotificationService: push,
      );
      bloc.add(const SynastryWorkflowEvent.started());
      await bloc.stream.firstWhere((state) => state.status.isSuccess);

      bloc
        ..add(const SynastryWorkflowEvent.profileSelected('p1'))
        ..add(
          const SynastryWorkflowEvent.intentSelected(
            SynastryRelationshipIntent.love,
          ),
        )
        ..add(const SynastryWorkflowEvent.submissionRequested());
      await bloc.stream.firstWhere((state) => state.pendingTurn != null);

      push.emit({'type': 'ask-answered', 'turnId': 't1'});
      push.emit({'type': 'synastry-answered', 'turnId': 'some-other-turn'});
      await Future<void>.delayed(Duration.zero);

      expect(repository.getTurnCalls, 0);
      await bloc.close();
    });

    test('a push arriving with no pending turn is a no-op', () async {
      final repository = _SynastryRepository();
      final push = _FakePushNotificationService();
      final bloc = SynastryWorkflowBloc(
        repository,
        pushNotificationService: push,
      );
      bloc.add(const SynastryWorkflowEvent.started());
      await bloc.stream.firstWhere((state) => state.status.isSuccess);

      push.emit({'type': 'synastry-answered', 'turnId': 't1'});
      await Future<void>.delayed(Duration.zero);

      expect(repository.getTurnCalls, 0);
      await bloc.close();
    });

    test('the push subscription is cancelled on close', () async {
      final repository = _SynastryRepository();
      final push = _FakePushNotificationService();
      final bloc = SynastryWorkflowBloc(
        repository,
        pushNotificationService: push,
      );
      bloc.add(const SynastryWorkflowEvent.started());
      await bloc.stream.firstWhere((state) => state.status.isSuccess);
      expect(push.hasListener, isTrue);

      await bloc.close();
      // StreamSubscription.cancel() is async; let it settle.
      await Future<void>.delayed(Duration.zero);

      expect(push.hasListener, isFalse);
    });
  });

  test(
    'a stale load response cannot overwrite a more recent refresh',
    () async {
      final repository = _SynastryRepository();
      final first = Completer<List<SynastryProfile>>();
      repository.firstProfiles = first.future;
      final bloc = SynastryWorkflowBloc(repository);
      bloc.add(const SynastryWorkflowEvent.started());
      await bloc.stream.firstWhere((state) => state.status.isLoading);
      bloc.add(const SynastryWorkflowEvent.refreshed());
      await bloc.stream.firstWhere((state) => state.status.isSuccess);
      first.complete(const []);
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.profiles.single.id, 'p1');
      await bloc.close();
    },
  );
}

final class _SynastryRepository implements ISynastryRepository {
  int submitCalls = 0;
  int createProfileCalls = 0;
  bool createProfileThrows = false;
  String? lastSubmittedProfileId;
  int getTurnCalls = 0;
  List<SynastryTurn>? getTurnResults;
  Future<SynastryTurn>? getTurnFuture;
  Future<SynastryTurn>? submitFuture;
  Future<List<SynastryProfile>>? firstProfiles;
  Future<List<SynastryProfile>>? pendingProfiles;
  SynastryRelationshipIntent? lastIntent;
  AstrologyMode? lastMode;
  SynastryWindowPreset? lastWindow;

  SynastryTurn get turn => SynastryTurn(
    id: 't1',
    profileId: 'p1',
    relationshipIntent: SynastryRelationshipIntent.love,
    astrologyMode: AstrologyMode.western,
    dashaWindowPreset: SynastryWindowPreset.threeYears,
    status: SynastryTurnStatus.pending,
    createdAt: DateTime.utc(2026, 9, 23),
  );

  @override
  Future<List<SynastryProfile>> getProfiles() async {
    final pending = pendingProfiles;
    if (pending != null) {
      pendingProfiles = null;
      return pending;
    }
    final first = firstProfiles;
    if (first != null) {
      firstProfiles = null;
      return first;
    }
    return [_profile()];
  }

  @override
  Future<SynastryWallet> getWallet() async => const SynastryWallet(
    turnsRemaining: 1,
    turnGrant: 1,
    profilesUsed: 1,
    profileCap: 1,
    tier: SynastryTier.free,
    canCreateProfile: false,
    contentLocked: false,
  );

  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) async {
    submitCalls++;
    lastSubmittedProfileId = profileId;
    lastIntent = relationshipIntent;
    lastMode = astrologyMode;
    lastWindow = windowPreset;
    return submitFuture ?? turn;
  }

  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) async {
    createProfileCalls++;
    if (createProfileThrows) {
      throw ApiException.customError(errorMessage: 'cap reached');
    }
    return SynastryProfile(
      id: 'created-1',
      name: input.name,
      birthDate: input.birthDate,
      birthTime: input.birthTime,
      birthCity: input.birthCity,
      timezone: input.timezone,
      latitude: input.latitude,
      longitude: input.longitude,
      gender: input.gender,
      status: SynastryProfileStatus.active,
      createdAt: DateTime.utc(2026, 9, 25),
    );
  }

  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) =>
      throw UnimplementedError();
  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> getTurn(String turnId) async {
    getTurnCalls++;
    if (getTurnFuture != null) return getTurnFuture!;
    final queued = getTurnResults;
    if (queued != null && queued.isNotEmpty) return queued.removeAt(0);
    return turn;
  }

  @override
  Future<SynastryTurn> openTurn(String turnId) => throw UnimplementedError();
}

SynastryProfile _profile({String name = 'Anjali'}) => SynastryProfile(
  id: 'p1',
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

/// A [PushNotificationService] double that lets a test emit a foreground push
/// directly, without any Firebase machinery.
///
/// `implements` (not a subclass) plus `noSuchMethod`, mirroring
/// `_RecordingPushNotificationService` in `auth_bloc_test.dart` — the
/// established way this repository fakes a dependency whose real
/// constructor needs FCM/repository collaborators the test does not care
/// about.
final class _FakePushNotificationService implements PushNotificationService {
  final _controller = StreamController<PushMessage>.broadcast();

  @override
  Stream<PushMessage> get foregroundMessages => _controller.stream;

  bool get hasListener => _controller.hasListener;

  void emit(Map<String, dynamic> data) =>
      _controller.add(PushMessage(data: data));

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

const _input = CreateSynastryProfile(
  name: 'Anjali',
  birthDate: '1992-04-18',
  birthTime: '07:30:00',
  birthCity: 'Hanoi',
  timezone: 'Asia/Ho_Chi_Minh',
  latitude: 21.0285,
  longitude: 105.8542,
  gender: SynastryProfileGender.female,
);
