import 'dart:async';

import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn_page.dart';
import 'package:lifelight/domain/synastry/entities/synastry_wallet.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_workflow_bloc.dart';

void main() {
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
        ..add(
          const SynastryWorkflowEvent.modeSelected(AstrologyMode.vedic),
        )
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
  Future<SynastryTurn>? submitFuture;
  Future<List<SynastryProfile>>? firstProfiles;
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
    final first = firstProfiles;
    if (first != null) {
      firstProfiles = null;
      return first;
    }
    return [
      SynastryProfile(
        id: 'p1',
        name: 'Anjali',
        birthDate: '1992-04-18',
        birthTime: '07:30:00',
        birthCity: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
        latitude: 21.0285,
        longitude: 105.8542,
        gender: SynastryProfileGender.female,
        status: SynastryProfileStatus.active,
        createdAt: DateTime.utc(2026, 9, 23),
      ),
    ];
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
    lastIntent = relationshipIntent;
    lastMode = astrologyMode;
    lastWindow = windowPreset;
    return submitFuture ?? turn;
  }

  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) =>
      throw UnimplementedError();
  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) =>
      throw UnimplementedError();
  @override
  Future<SynastryTurn> openTurn(String turnId) => throw UnimplementedError();
}
