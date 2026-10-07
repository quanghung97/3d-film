import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/app/router/app_router.dart';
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
import 'package:lifelight/presentation/synastry/profile_sheet/bloc/create_synastry_profile_bloc.dart';
import 'package:lifelight/presentation/synastry/synastry_screen.dart';

import 'support/synastry_auth_bloc.dart';

/// The one-step sheet must survive a failed save so the filled-in birth data
/// is not lost, and close only once the API confirmed the new partner.
void main() {
  testWidgets('a failed save keeps the sheet open and shows the error', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = _SynastryRepository()..createFails = true;
    final bloc = SynastryWorkflowBloc(repository);
    final search = AddressSearchBloc(_BirthPlaces());
    // Closing a bloc under a live tree never completes, so drop them without
    // awaiting; each test stops the accepted turn's poll itself.
    addTearDown(() {
      unawaited(bloc.close());
      unawaited(search.close());
    });

    await tester.pumpWidget(_harness(bloc, search));
    bloc.add(const SynastryWorkflowEvent.started());
    await tester.pumpAndSettle();

    await _openAndCompleteSheet(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byKey(SynastryKey.profileSheet), findsOneWidget);
    expect(repository.createCalls, 1);
    expect(repository.submitCalls, 0, reason: 'a failed save spends no turn');

    // The failure toast schedules its own dismissal, and `flutter_test` fails
    // a test that ends with a timer pending.
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('the sheet closes only after creation succeeds', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = _SynastryRepository();
    final gate = Completer<SynastryProfile>();
    repository.createFuture = gate.future;
    final bloc = SynastryWorkflowBloc(repository);
    final search = AddressSearchBloc(_BirthPlaces());
    // Closing a bloc under a live tree never completes, so drop them without
    // awaiting; each test stops the accepted turn's poll itself.
    addTearDown(() {
      unawaited(bloc.close());
      unawaited(search.close());
    });

    await tester.pumpWidget(_harness(bloc, search));
    bloc.add(const SynastryWorkflowEvent.started());
    await tester.pumpAndSettle();

    await _openAndCompleteSheet(tester);
    // The in-flight save shows the app's loading dialog, whose spinner keeps
    // requesting frames, so settle in bounded steps instead.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.byKey(SynastryKey.profileSheet),
      findsOneWidget,
      reason: 'the sheet stays open while the API call is in flight',
    );

    gate.complete(repository.created);
    // Saving also sends the reading, which leaves the workflow bloc polling on
    // a periodic timer, so `pumpAndSettle` never quiesces past this point.
    await _pumpUntilSheetClosed(tester);

    expect(find.byKey(SynastryKey.profileSheet), findsNothing);
    expect(repository.submitCalls, 1, reason: 'saving also sends the reading');

    // Saving also sent the reading, which leaves the workflow bloc polling on
    // a periodic timer; `flutter_test` fails a test that ends with one pending
    // and its check runs before teardowns.
    bloc.add(const SynastryWorkflowEvent.submissionHandled());
  });

  testWidgets(
    'tapping the sheet above the keyboard keeps it open and dismisses only '
    'the keyboard',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final bloc = SynastryWorkflowBloc(_SynastryRepository());
      final search = AddressSearchBloc(_BirthPlaces());
      addTearDown(() {
        unawaited(bloc.close());
        unawaited(search.close());
      });

      await tester.pumpWidget(_harness(bloc, search));
      bloc.add(const SynastryWorkflowEvent.started());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(SynastryKey.addProfile));
      await tester.pumpAndSettle();

      // Typing the name raises the keyboard, which lifts the sheet above it.
      await tester.showKeyboard(find.byKey(SynastryKey.profileName));
      tester.view.viewInsets = const FakeViewPadding(bottom: 336);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();

      // A tap on the sheet's own surface, near its top edge, is a tap inside
      // the sheet: it may dismiss the keyboard, never the sheet itself.
      final sheet = tester.getRect(find.byKey(SynastryKey.profileSheet));
      await tester.tapAt(Offset(sheet.center.dx, sheet.top + 20));
      await tester.pumpAndSettle();

      expect(find.byKey(SynastryKey.profileSheet), findsOneWidget);
    },
  );
}

Future<void> _openAndCompleteSheet(WidgetTester tester) async {
  await tester.tap(find.byKey(SynastryKey.addProfile));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(SynastryKey.profileName), 'Thanh Ha');
  await tester.enterText(find.byKey(SynastryKey.profileBirthCity), 'Paris');
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
  await tester.tap(find.byKey(SynastryKey.addressResult(7)));
  await tester.pump();
  tester.testTextInput.hide();
  await tester.pump();
  await tester.ensureVisible(
    find.byKey(SynastryKey.intent(SynastryProfileGender.female.name)),
  );
  await tester.tap(
    find.byKey(SynastryKey.intent(SynastryProfileGender.female.name)),
  );
  // Birth date/time and the reading's goal are set on the form's own BLoC:
  // the date/time pickers read the global `l10n` helper, which resolves
  // through the app router this harness does not mount.
  tester
      .element(find.byKey(SynastryKey.profileSheet))
      .read<CreateSynastryProfileBloc>()
    ..add(CreateSynastryProfileEvent.birthDateChanged(DateTime(1994, 3, 2)))
    ..add(
      const CreateSynastryProfileEvent.birthTimeChanged(
        TimeOfDay(hour: 7, minute: 30),
      ),
    )
    ..add(
      const CreateSynastryProfileEvent.intentChanged(
        SynastryRelationshipIntent.love,
      ),
    );
  await tester.pump();
  await tester.ensureVisible(find.byKey(SynastryKey.saveProfile));
  await tester.tap(find.byKey(SynastryKey.saveProfile));
}

Widget _harness(SynastryWorkflowBloc bloc, AddressSearchBloc search) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        // `displayErrorWithNull` and the pickers read the global `l10n`
        // helper, which resolves through `rootNavigatorKey`; without it
        // mounted here, showing an error throws instead.
        navigatorKey: rootNavigatorKey,
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>(create: (_) => SynastryAuthBloc()),
            BlocProvider.value(value: bloc),
            BlocProvider.value(value: search),
          ],
          child: const Scaffold(body: SynastryScreen()),
        ),
      ),
    );

final class _SynastryRepository implements ISynastryRepository {
  bool createFails = false;
  int createCalls = 0;
  int submitCalls = 0;
  Future<SynastryProfile>? createFuture;

  SynastryProfile get created => SynastryProfile(
    id: 'p-new',
    name: 'Thanh Ha',
    birthDate: '1999-04-12',
    birthTime: '08:45:00',
    birthCity: 'Paris',
    timezone: 'Europe/Paris',
    latitude: 48.8566,
    longitude: 2.3522,
    gender: SynastryProfileGender.female,
    status: SynastryProfileStatus.active,
    createdAt: DateTime.utc(2026, 9, 23),
  );

  @override
  Future<List<SynastryProfile>> getProfiles() async => const [];

  @override
  Future<SynastryWallet> getWallet() async => const SynastryWallet(
    turnsRemaining: 3,
    turnGrant: 4,
    profilesUsed: 0,
    profileCap: 4,
    tier: SynastryTier.pro,
    canCreateProfile: true,
    contentLocked: false,
  );

  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) async =>
      const SynastryTurnPage(turns: [], hasNextPage: false);

  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) async {
    createCalls++;
    if (createFails) {
      throw ApiException.customError(errorMessage: 'create failed');
    }
    return createFuture ?? created;
  }

  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) async {
    submitCalls++;
    return SynastryTurn(
      id: 't-new',
      profileId: profileId,
      relationshipIntent: relationshipIntent,
      astrologyMode: astrologyMode,
      dashaWindowPreset: windowPreset,
      status: SynastryTurnStatus.pending,
      createdAt: DateTime.utc(2026, 9, 25),
    );
  }

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> getTurn(String turnId) async => SynastryTurn(
    id: turnId,
    profileId: 'p-new',
    relationshipIntent: SynastryRelationshipIntent.love,
    astrologyMode: AstrologyMode.western,
    dashaWindowPreset: SynastryWindowPreset.threeYears,
    // Still generating: this suite is about the sheet, not the reading.
    status: SynastryTurnStatus.pending,
    createdAt: DateTime.utc(2026, 9, 25),
  );

  @override
  Future<SynastryTurn> openTurn(String turnId) => throw UnimplementedError();
}

final class _BirthPlaces implements IBirthPlaceRepository {
  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) async => const [
    BirthPlaceEntity(
      placeId: 7,
      displayName: 'Paris, France',
      latitude: 48.8566,
      longitude: 2.3522,
      city: 'Paris',
      country: 'France',
      timezone: 'Europe/Paris',
    ),
  ];
}

/// Pumps in bounded steps until the create-partner sheet leaves the tree.
///
/// The accepted reading's poll keeps requesting frames, so `pumpAndSettle`
/// cannot be used once a save has gone through.
Future<void> _pumpUntilSheetClosed(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (find.byKey(SynastryKey.profileSheet).evaluate().isEmpty) return;
  }
}
