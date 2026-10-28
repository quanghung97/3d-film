import 'package:flutter_test/flutter_test.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/synastry/entities/synastry_profile.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';
import 'package:astara/domain/synastry/entities/synastry_wallet.dart';
import 'package:astara/domain/synastry/i_synastry_repository.dart';
import 'package:astara/presentation/synastry/bloc/synastry_workflow_bloc.dart';

void main() {
  testWidgets('pending status is polled every ten seconds, not five', (
    tester,
  ) async {
    final repository = _Repository();
    final bloc = SynastryWorkflowBloc(repository);
    bloc.add(
      const SynastryWorkflowEvent.partnerSaved(
        input: CreateSynastryProfile(
          name: 'Partner',
          birthDate: '1992-04-18',
          birthTime: '07:30:00',
          birthCity: 'Hanoi',
          timezone: 'Asia/Ho_Chi_Minh',
          latitude: 21,
          longitude: 105,
          gender: SynastryProfileGender.female,
        ),
        intent: SynastryRelationshipIntent.love,
        windowPreset: SynastryWindowPreset.threeYears,
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    expect(repository.reads, 0);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(repository.reads, 1);
    repository.progressPercent = 90;
    await tester.pump(const Duration(seconds: 10));
    await tester.pump();
    expect(bloc.state.pendingTurn?.progressPercent, 90);
    final readsAtFinalization = repository.reads;
    await tester.pump(const Duration(seconds: 30));
    expect(repository.reads, readsAtFinalization);
    bloc.add(const SynastryWorkflowEvent.submissionHandled());
    await tester.pump();
    bloc.close();
  });
}

class _Repository implements ISynastryRepository {
  int reads = 0;
  int progressPercent = 0;
  SynastryTurn get turn => SynastryTurn(
    id: 't1',
    profileId: 'p1',
    relationshipIntent: SynastryRelationshipIntent.love,
    astrologyMode: AstrologyMode.western,
    dashaWindowPreset: SynastryWindowPreset.threeYears,
    status: SynastryTurnStatus.pending,
    createdAt: DateTime.utc(2026),
    progressPercent: progressPercent,
  );
  @override
  Future<SynastryTurn> getTurn(String id) async {
    reads++;
    return turn;
  }

  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) async => turn;
  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) async =>
      SynastryProfile(
        id: 'p1',
        name: input.name,
        birthDate: input.birthDate,
        birthTime: input.birthTime,
        birthCity: input.birthCity,
        timezone: input.timezone,
        latitude: input.latitude,
        longitude: input.longitude,
        gender: input.gender,
        status: SynastryProfileStatus.active,
        createdAt: DateTime.utc(2026),
      );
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
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
