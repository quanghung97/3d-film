import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/domain/onboarding/i_birth_place_repository.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_stream_event.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn_page.dart';
import 'package:lifelight/domain/synastry/entities/synastry_wallet.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/synastry_screen.dart';

import 'support/synastry_auth_bloc.dart';

/// F-05: the full-screen "pending" view pushed once a reading is accepted.
void main() {
  testWidgets('an accepted submission opens the pending screen', (
    tester,
  ) async {
    final harness = await _submit(tester);

    expect(find.byKey(SynastryKey.pendingScreen), findsOneWidget);
    expect(find.byKey(SynastryKey.pendingTitle), findsOneWidget);

    harness.stopPolling();
  });

  testWidgets('the pending screen shows no reading content', (tester) async {
    final harness = await _submit(
      tester,
      resultText: 'SECRET REVEAL: 87% compatible',
    );

    expect(find.byKey(SynastryKey.pendingScreen), findsOneWidget);
    expect(
      find.text('SECRET REVEAL: 87% compatible'),
      findsNothing,
      reason: 'F-06 owns the reveal; the pending view shows progress only',
    );

    harness.stopPolling();
  });

  testWidgets('tapping back dismisses the pending screen', (tester) async {
    final harness = await _submit(tester);

    // The back affordance is `AppScaffold`'s shared top bar, not a
    // feature-local button, so it carries the common key.
    await tester.tap(find.byKey(AppBarWrapperKey.backButton));
    // The tab's own indefinite spinner stays alive underneath, so only pump
    // the pop transition in bounded steps rather than `pumpAndSettle`.
    await _pumpUntilPopped(tester);

    expect(find.byKey(SynastryKey.pendingScreen), findsNothing);
    expect(find.byKey(SynastryKey.screen), findsOneWidget);

    harness.stopPolling();
  });

  testWidgets(
    'the pending screen dismisses itself once the turn is no longer pending',
    (tester) async {
      final harness = await _submit(tester);
      expect(
        find.byKey(SynastryKey.pendingScreen),
        findsOneWidget,
        reason: 'the dismiss has nothing to prove without the screen open',
      );

      // The workflow bloc polls the accepted turn on a periodic timer, so
      // `pumpAndSettle` never quiesces here — pump in bounded steps instead.
      harness.bloc.add(const SynastryWorkflowEvent.submissionHandled());
      await _pumpUntilPopped(tester);

      expect(find.byKey(SynastryKey.pendingScreen), findsNothing);
      expect(find.byKey(SynastryKey.screen), findsOneWidget);

      harness.stopPolling();
    },
  );
}

class _Harness {
  _Harness(this.bloc, this.search);
  final SynastryWorkflowBloc bloc;
  final AddressSearchBloc search;

  /// Ends the accepted turn's status poll.
  ///
  /// An accepted submission leaves the workflow bloc polling on a periodic
  /// timer, and `flutter_test` fails a test that finishes with one pending.
  /// The teardown is too late — that check runs first — so each test stops it
  /// once it has made its assertions.
  void stopPolling() =>
      bloc.add(const SynastryWorkflowEvent.submissionHandled());
}

/// Pumps in bounded steps until [SynastryKey.pendingScreen] leaves the tree
/// or a generous timeout elapses. The tab's own spinner keeps requesting
/// frames indefinitely, so `pumpAndSettle` never quiesces for this route's
/// pop transition.
Future<void> _pumpUntilPopped(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (find.byKey(SynastryKey.pendingScreen).evaluate().isEmpty) return;
  }
}

/// Mounts the Synastry tab, selects the one saved partner, picks a goal and
/// submits, leaving the pushed F-05 pending screen on top.
Future<_Harness> _submit(WidgetTester tester, {String? resultText}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repository = _SynastryRepository()
    ..profiles.add(_profile)
    ..resultText = resultText;
  final bloc = SynastryWorkflowBloc(repository);
  final search = AddressSearchBloc(_BirthPlaces());
  // Closing a bloc under a live tree never completes here, so the teardown
  // drops them without awaiting it.
  addTearDown(() {
    unawaited(bloc.close());
    unawaited(search.close());
  });
  await tester.pumpWidget(_harness(bloc, search));
  bloc.add(const SynastryWorkflowEvent.started());
  await tester.pumpAndSettle();

  await tester.tap(find.byKey(SynastryKey.profile('p1')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(SynastryKey.intent('love')));
  await tester.pumpAndSettle();
  await tester.dragUntilVisible(
    find.byKey(SynastryKey.submit),
    find.byKey(SynastryKey.screen),
    const Offset(0, -200),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(SynastryKey.submit));
  // The tab keeps its own indefinite spinner alive underneath (`isSubmitting`
  // / `pendingTurn`), so `pumpAndSettle` never quiesces here; settle only the
  // pushed route's transition instead.
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));

  return _Harness(bloc, search);
}

Widget _harness(SynastryWorkflowBloc bloc, AddressSearchBloc search) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>(create: (_) => SynastryAuthBloc()),
            BlocProvider<SynastryWorkflowBloc>.value(value: bloc),
            BlocProvider<AddressSearchBloc>.value(value: search),
          ],
          child: const Scaffold(body: SynastryScreen()),
        ),
      ),
    );

final _profile = SynastryProfile(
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
);

final class _SynastryRepository implements ISynastryRepository {
  final profiles = <SynastryProfile>[];
  String? resultText;

  @override
  Future<List<SynastryProfile>> getProfiles() async => profiles;

  @override
  Future<SynastryWallet> getWallet() async => const SynastryWallet(
    turnsRemaining: 1,
    turnGrant: 1,
    profilesUsed: 0,
    profileCap: 1,
    tier: SynastryTier.free,
    canCreateProfile: true,
    contentLocked: false,
  );

  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) async =>
      const SynastryTurnPage(turns: [], hasNextPage: false);

  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) async => SynastryTurn(
    id: 't1',
    profileId: profileId,
    relationshipIntent: relationshipIntent,
    astrologyMode: astrologyMode,
    dashaWindowPreset: windowPreset,
    status: SynastryTurnStatus.pending,
    createdAt: DateTime.utc(2026, 9, 23),
    resultText: resultText,
  );

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> getTurn(String turnId) async => SynastryTurn(
    id: turnId,
    profileId: 'p1',
    relationshipIntent: SynastryRelationshipIntent.love,
    astrologyMode: AstrologyMode.western,
    dashaWindowPreset: SynastryWindowPreset.threeYears,
    // Still generating: these tests are about the pending view itself, so the
    // poll must not resolve it out from under them.
    status: SynastryTurnStatus.pending,
    createdAt: DateTime.utc(2026, 9, 23),
  );

  @override
  Future<SynastryTurn> openTurn(String turnId) => throw UnimplementedError();
}

final class _BirthPlaces implements IBirthPlaceRepository {
  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) async => [];
}
