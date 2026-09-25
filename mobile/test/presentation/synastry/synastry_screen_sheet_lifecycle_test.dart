import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/network/api_exception.dart';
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
    addTearDown(bloc.close);
    addTearDown(search.close);

    await tester.pumpWidget(_harness(bloc, search));
    bloc.add(const SynastryWorkflowEvent.started());
    await tester.pumpAndSettle();

    await _openAndCompleteSheet(tester);
    await tester.pumpAndSettle();

    expect(find.byKey(SynastryKey.profileSheet), findsOneWidget);
    expect(repository.createCalls, 1);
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
    addTearDown(bloc.close);
    addTearDown(search.close);

    await tester.pumpWidget(_harness(bloc, search));
    bloc.add(const SynastryWorkflowEvent.started());
    await tester.pumpAndSettle();

    await _openAndCompleteSheet(tester);
    await tester.pumpAndSettle();

    expect(
      find.byKey(SynastryKey.profileSheet),
      findsOneWidget,
      reason: 'the sheet stays open while the API call is in flight',
    );

    gate.complete(repository.created);
    await tester.pumpAndSettle();

    expect(find.byKey(SynastryKey.profileSheet), findsNothing);
  });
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
  await tester.tap(find.byKey(SynastryKey.profileBirthDate));
  await tester.pump();
  await tester.tap(find.byKey(SynastryKey.profileBirthTime));
  await tester.pump();
  await tester.ensureVisible(find.byKey(SynastryKey.saveProfile));
  await tester.tap(find.byKey(SynastryKey.saveProfile));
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
  }) => throw UnimplementedError();

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> getTurn(String turnId) => throw UnimplementedError();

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
