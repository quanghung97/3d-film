import 'dart:async';

import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/app/router/app_router.dart' show rootNavigatorKey;
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/onboarding/entities/birth_place_entity.dart';
import 'package:astara/domain/onboarding/i_birth_place_repository.dart';
import 'package:astara/domain/synastry/entities/synastry_profile.dart';
import 'package:astara/domain/synastry/entities/synastry_stream_event.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';
import 'package:astara/domain/synastry/entities/synastry_turn_page.dart';
import 'package:astara/domain/synastry/entities/synastry_wallet.dart';
import 'package:astara/domain/synastry/i_synastry_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:astara/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:astara/presentation/synastry/keys/synastry_key.dart';
import 'package:astara/presentation/synastry/synastry_screen.dart';

import 'support/synastry_auth_bloc.dart';
import '../../visual/ui_evidence_capture.dart';

void main() {
  setUpAll(loadUiEvidenceFonts);

  testWidgets('loading saved partners keeps the existing card placeholders', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final pending = Completer<void>();
    final repository = _SynastryRepository()..pendingProfiles = pending.future;
    final bloc = SynastryWorkflowBloc(repository);
    final search = AddressSearchBloc(_BirthPlaces());
    addTearDown(bloc.close);
    addTearDown(search.close);
    await tester.pumpWidget(
      RepaintBoundary(
        key: SynastryKey.captureBoundary,
        child: _harness(bloc, search),
      ),
    );
    bloc.add(const SynastryWorkflowEvent.started());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(SynastryKey.addProfile), findsOneWidget);
    expect(find.byKey(SynastryKey.emptyProfiles), findsNothing);
    for (var index = 0; index < 3; index++) {
      expect(find.byKey(SynastryKey.loadingCard(index)), findsOneWidget);
    }
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        SynastryKey.captureBoundary,
        screen: 'synastry',
        state:
            '${const String.fromEnvironment('TRANSIT_RETIREMENT_PHASE', defaultValue: 'after')}-loading',
        locale: 'en',
        theme: 'western',
      ),
    );
    pending.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(SynastryKey.emptyProfiles), findsOneWidget);
    expect(find.byKey(SynastryKey.loadingCard(0)), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty Synastry tab offers one partner profile form', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = _SynastryRepository();
    final bloc = SynastryWorkflowBloc(repository);
    final search = AddressSearchBloc(_BirthPlaces());
    addTearDown(bloc.close);
    addTearDown(search.close);

    await tester.pumpWidget(_harness(bloc, search));
    bloc.add(const SynastryWorkflowEvent.started());
    await tester.pumpAndSettle();

    expect(find.byKey(SynastryKey.emptyProfiles), findsOneWidget);
    await tester.tap(find.byKey(SynastryKey.addProfile));
    await tester.pumpAndSettle();
    expect(find.byKey(SynastryKey.profileSheet), findsOneWidget);
    expect(find.byKey(SynastryKey.profileRange), findsOneWidget);
    expect(find.byKey(SynastryKey.submit), findsNothing);
  });

  testWidgets('the tab offers no relationship goal of its own', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = _SynastryRepository()..profiles.add(_profile);
    final bloc = SynastryWorkflowBloc(repository);
    final search = AddressSearchBloc(_BirthPlaces());
    addTearDown(bloc.close);
    addTearDown(search.close);
    await tester.pumpWidget(_harness(bloc, search));
    bloc.add(const SynastryWorkflowEvent.started());
    await tester.pumpAndSettle();

    expect(find.byKey(SynastryKey.intent('love')), findsNothing);
    expect(find.byKey(SynastryKey.submit), findsNothing);
  });

  testWidgets('returning from a reading keeps Add available', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = _SynastryRepository()..profiles.add(_profile);
    final bloc = SynastryWorkflowBloc(repository);
    final search = AddressSearchBloc(_BirthPlaces());
    addTearDown(bloc.close);
    addTearDown(search.close);
    await tester.pumpWidget(_harness(bloc, search));
    bloc.add(const SynastryWorkflowEvent.started());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(SynastryKey.profile('p1')));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(SynastryKey.pendingScreen), findsOneWidget);
    expect(repository.submitCount, 1);
    // No goal is chosen on the tab any more, so the request carries the
    // default until the goal is stored on the partner itself.
    expect(repository.lastIntent, SynastryRelationshipIntent.love);

    bloc.add(const SynastryWorkflowEvent.submissionHandled());
    await tester.pumpAndSettle();
    expect(find.byKey(SynastryKey.screen), findsOneWidget);
    await tester.drag(find.byKey(SynastryKey.screen), const Offset(0, 600));
    await tester.pumpAndSettle();

    expect(find.byKey(SynastryKey.addProfile), findsOneWidget);
    expect(find.byKey(SynastryKey.partnerChart), findsNothing);
    await tester.tap(find.byKey(SynastryKey.addProfile));
    await tester.pumpAndSettle();
    expect(find.byKey(SynastryKey.profileSheet), findsOneWidget);
    expect(repository.submitCount, 1);
  });

  testWidgets('only the current profile route handles a shared submission', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = _SynastryRepository()..profiles.add(_profile);
    final bloc = SynastryWorkflowBloc(repository);
    final search = AddressSearchBloc(_BirthPlaces());
    final auth = SynastryAuthBloc();
    final observer = _PendingObserver();
    final router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: Routes.home,
      observers: [observer],
      routes: [
        GoRoute(
          path: Routes.home,
          builder: (_, _) => const Scaffold(body: SynastryScreen()),
        ),
      ],
    );
    addTearDown(bloc.close);
    addTearDown(search.close);
    addTearDown(auth.close);
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      router.dispose();
    });
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: auth),
            BlocProvider<SynastryWorkflowBloc>.value(value: bloc),
            BlocProvider<AddressSearchBloc>.value(value: search),
          ],
          child: MaterialApp.router(
            theme: AppTheme.western,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      ),
    );
    bloc.add(const SynastryWorkflowEvent.started());
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byKey(SynastryKey.screen))).push<void>(
      SynastryScreen.route(
        workflow: bloc,
        createAddressSearch: () => AddressSearchBloc(_BirthPlaces()),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(SynastryKey.screen, skipOffstage: false),
      findsNWidgets(2),
    );
    final pushesBeforeSubmission = observer.pushes;
    await tester.tap(find.byKey(SynastryKey.profile('p1')));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final submissionPushes = observer.pushes - pushesBeforeSubmission;
    final pendingRoutes = find
        .byKey(SynastryKey.pendingScreen, skipOffstage: false)
        .evaluate()
        .length;
    // Capture effects before cleanup, but stop polling even in the RED run.
    bloc.add(const SynastryWorkflowEvent.submissionHandled());
    await tester.pumpAndSettle();
    expect(repository.submitCount, 1);
    // One loading dialog and one pending route, not two pending routes.
    expect(submissionPushes, 2);
    expect(pendingRoutes, 1);
  });

  testWidgets('a locked saved profile cannot be opened', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = _SynastryRepository()
      ..profiles.add(_profile.copyWithStatus(SynastryProfileStatus.locked));
    final bloc = SynastryWorkflowBloc(repository);
    final search = AddressSearchBloc(_BirthPlaces());
    addTearDown(bloc.close);
    addTearDown(search.close);
    await tester.pumpWidget(_harness(bloc, search));
    bloc.add(const SynastryWorkflowEvent.started());
    await tester.pumpAndSettle();

    expect(
      tester.widget<InkWell>(find.byKey(SynastryKey.profile('p1'))).onTap,
      isNull,
    );
    expect(repository.submitCount, 0);
  });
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

extension on SynastryProfile {
  SynastryProfile copyWithStatus(SynastryProfileStatus status) =>
      SynastryProfile(
        id: id,
        name: name,
        birthDate: birthDate,
        birthTime: birthTime,
        birthCity: birthCity,
        timezone: timezone,
        latitude: latitude,
        longitude: longitude,
        gender: gender,
        status: status,
        createdAt: createdAt,
      );
}

class _SynastryRepository implements ISynastryRepository {
  final profiles = <SynastryProfile>[];
  Future<void>? pendingProfiles;
  int submitCount = 0;
  SynastryRelationshipIntent? lastIntent;

  @override
  Future<List<SynastryProfile>> getProfiles() async {
    await pendingProfiles;
    return profiles;
  }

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
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) async {
    submitCount++;
    lastIntent = relationshipIntent;
    return SynastryTurn(
      id: 't1',
      profileId: profileId,
      relationshipIntent: relationshipIntent,
      astrologyMode: astrologyMode,
      dashaWindowPreset: windowPreset,
      status: SynastryTurnStatus.pending,
      createdAt: DateTime.utc(2026, 9, 23),
    );
  }

  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) =>
      throw UnimplementedError();
  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) =>
      throw UnimplementedError();
  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> getTurn(String turnId) => throw UnimplementedError();

  @override
  Future<SynastryTurn> openTurn(String turnId) => throw UnimplementedError();
}

class _PendingObserver extends NavigatorObserver {
  int pushes = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => pushes++;
}

final class _BirthPlaces implements IBirthPlaceRepository {
  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) async => [];
}
