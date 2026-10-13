import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/keys/app_time_picker_key.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifelight/app/router/routes.dart';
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
import 'package:lifelight/presentation/synastry/bloc/synastry_reading_flow_bloc.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/synastry_screen.dart';
import 'package:lifelight/presentation/synastry/profile_sheet/synastry_profile_sheet.dart';
import 'package:lifelight/presentation/synastry/profile_sheet/bloc/create_synastry_profile_bloc.dart';
import 'package:lifelight/data/synastry/models/requests/create_synastry_profile_request.dart';
import 'package:lifelight/presentation/synastry/synastry_sealed_envelope_screen.dart';

import '../test/presentation/synastry/support/synastry_auth_bloc.dart';

/// Tapping a saved partner must reveal an immediately sealed response instead
/// of leaving the user on a pending screen that waits for a transition that
/// already happened on the server.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('partner gender other saves and submits without orientation', (
    tester,
  ) async {
    final repository = _Repository();
    final workflow = SynastryWorkflowBloc(repository);
    final search = AddressSearchBloc(_BirthPlaces());
    addTearDown(workflow.close);
    addTearDown(search.close);
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MultiBlocProvider(
            providers: [
              BlocProvider<SynastryWorkflowBloc>.value(value: workflow),
              BlocProvider<AddressSearchBloc>.value(value: search),
            ],
            child: Scaffold(
              body: SynastryProfileSheet(
                autofillInDebug: false,
                onSave: (input, intent, window) => workflow.add(
                  SynastryWorkflowEvent.partnerSaved(
                    input: input,
                    intent: intent,
                    windowPreset: window,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final form = tester
        .element(find.byKey(SynastryKey.profileSheet))
        .read<CreateSynastryProfileBloc>();
    await tester.enterText(find.byKey(SynastryKey.profileName), 'Anjali');
    FocusScope.of(
      tester.element(find.byKey(SynastryKey.profileName)),
    ).unfocus();
    await tester.pumpAndSettle();
    form
      ..add(CreateSynastryProfileEvent.birthDateChanged(DateTime(1992, 4, 18)))
      ..add(
        const CreateSynastryProfileEvent.birthTimeChanged(
          TimeOfDay(hour: 7, minute: 30),
        ),
      );
    await tester.pump();
    for (final (time, label) in const [
      (TimeOfDay(hour: 0, minute: 0), '12:00 AM'),
      (TimeOfDay(hour: 12, minute: 0), '12:00 PM'),
      (TimeOfDay(hour: 23, minute: 59), '11:59 PM'),
      (TimeOfDay(hour: 13, minute: 5), '01:05 PM'),
    ]) {
      form.add(CreateSynastryProfileEvent.birthTimeChanged(time));
      await tester.pump();
      await tester.ensureVisible(find.byKey(SynastryKey.profileBirthTime));
      expect(
        tester
            .widget<TextField>(find.byKey(SynastryKey.profileBirthTime))
            .controller!
            .text,
        label,
      );
    }
    await tester.tap(find.byKey(SynastryKey.profileBirthTime));
    await tester.pumpAndSettle();
    final hourWheel = tester.widget<CupertinoPicker>(
      find.byKey(AppTimePickerKey.hourWheel),
    );
    expect(
      (hourWheel.childDelegate as ListWheelChildBuilderDelegate).childCount,
      24,
    );
    expect(
      tester.widget<Text>(find.byKey(AppTimePickerKey.selectedHour)).data,
      '13',
    );
    expect(
      tester.widget<Text>(find.byKey(AppTimePickerKey.selectedMinute)).data,
      '05',
    );
    expect(find.byKey(AppTimePickerKey.amOption), findsNothing);
    expect(find.byKey(AppTimePickerKey.pmOption), findsNothing);
    if (const bool.fromEnvironment('CAPTURE_TIME_UI')) {
      await _captureTime(
        binding,
        tester,
        'synastry-birth-time--after-24h-wheel-1305',
      );
    }
    await tester.tap(find.byKey(SynastryKey.profileTimeSave));
    await tester.pumpAndSettle();
    expect(form.state.birthTime, const TimeOfDay(hour: 13, minute: 5));
    expect(
      tester
          .widget<TextField>(find.byKey(SynastryKey.profileBirthTime))
          .controller!
          .text,
      '01:05 PM',
    );
    if (const bool.fromEnvironment('CAPTURE_TIME_UI')) {
      await tester.ensureVisible(find.byKey(SynastryKey.profileBirthTime));
      await tester.pumpAndSettle();
      await _captureTime(
        binding,
        tester,
        'synastry-profile--after-am-pm-field-1305',
      );
    }
    await tester.ensureVisible(find.byKey(SynastryKey.intent('other')));
    await tester.tap(find.byKey(SynastryKey.intent('other')));
    await tester.pump();
    final cityField = find.byKey(SynastryKey.profileBirthCity);
    await tester.ensureVisible(cityField);
    await tester.tap(cityField);
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (View.of(tester.element(cityField)).viewInsets.bottom > 0) break;
    }
    // Inject the edit without replacing the real native keyboard connection.
    final cityInput = tester.widget<TextField>(cityField);
    cityInput.controller!.text = 'Hanoi';
    cityInput.onChanged!('Hanoi');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    final sheetContext = tester.element(find.byKey(SynastryKey.profileSheet));
    final view = View.of(sheetContext);
    final keyboardInset = view.viewInsets.bottom / view.devicePixelRatio;
    expect(
      keyboardInset,
      greaterThan(0),
      reason: 'The software keyboard must be visible',
    );
    final keyboardTop = MediaQuery.sizeOf(sheetContext).height - keyboardInset;
    if (const bool.fromEnvironment('CAPTURE_CITY_SEARCH_UI')) {
      await _captureTime(
        binding,
        tester,
        'synastry-city-search--${const String.fromEnvironment('CITY_SEARCH_STATE', defaultValue: 'after-results-keyboard-open')}',
      );
    }
    expect(
      tester.getRect(find.byKey(SynastryKey.addressResults)).bottom,
      lessThanOrEqualTo(keyboardTop),
    );
    expect(
      find.byKey(SynastryKey.addressResult(7)).hitTestable(),
      findsOneWidget,
    );
    await tester.drag(
      find.byKey(SynastryKey.addressResultList),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(SynastryKey.addressResult(13)));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(cityField).controller!.text,
      'Hanoi, Vietnam',
    );
    expect(form.state.birthPlace?.placeId, 13);
    expect(find.byKey(SynastryKey.addressResults), findsNothing);
    if (const bool.fromEnvironment('CAPTURE_CITY_SEARCH_UI')) {
      await _captureTime(
        binding,
        tester,
        'synastry-city-search--after-city-selected',
      );
    }
    if (const bool.fromEnvironment('CAPTURE_ORIENTATION_UI')) {
      await tester.ensureVisible(find.byKey(SynastryKey.profileName));
      await tester.pumpAndSettle();
      final viewport = MediaQuery.sizeOf(
        tester.element(find.byKey(SynastryKey.profileSheet)),
      );
      final timestamp = DateTime.now()
          .toUtc()
          .toIso8601String()
          .substring(0, 19)
          .replaceAll('-', '')
          .replaceAll(':', '')
          .replaceAll('T', '-');
      await binding.takeScreenshot(
        'synastry-profile--after-gender-other--${viewport.width.round()}x${viewport.height.round()}--en--western--$timestamp',
      );
    }
    await tester.ensureVisible(find.byKey(SynastryKey.saveProfile));
    expect(
      tester.widget<InkWell>(find.byKey(SynastryKey.saveProfile)).onTap,
      isNotNull,
    );
    await tester.tap(find.byKey(SynastryKey.saveProfile));
    for (
      var frame = 0;
      frame < 20 && workflow.state.pendingTurn == null;
      frame++
    ) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(workflow.state.pendingTurn?.profileId, 'p1');
    expect(repository.createdProfile?.gender, SynastryProfileGender.other);
    expect(repository.createdProfile?.birthTime, '13:05:00');
    expect(
      repository.createdProfile?.toRequest().toJson(),
      isNot(contains('sexualOrientation')),
    );
    expect(repository.submitCount, 1);
    expect(tester.takeException(), isNull);
    workflow.add(const SynastryWorkflowEvent.submissionHandled());
    await tester.pump();
  });

  testWidgets('returning from a sealed reading keeps Their chart ready to Add', (
    tester,
  ) async {
    final repository = _Repository();
    final workflow = SynastryWorkflowBloc(repository);
    final search = AddressSearchBloc(_BirthPlaces());
    final auth = SynastryAuthBloc();
    final router = GoRouter(
      initialLocation: Routes.home,
      routes: [
        GoRoute(
          path: Routes.home,
          builder: (_, _) => MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: auth),
              BlocProvider<SynastryWorkflowBloc>.value(value: workflow),
              BlocProvider<AddressSearchBloc>.value(value: search),
            ],
            child: const Scaffold(body: SynastryScreen()),
          ),
        ),
        GoRoute(
          path: Routes.synastryResult,
          builder: (_, state) => BlocProvider(
            create: (_) => SynastryReadingFlowBloc(repository),
            child: SynastrySealedEnvelopeScreen(
              turnId: state.pathParameters['turnId']!,
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    addTearDown(workflow.close);
    addTearDown(search.close);
    addTearDown(auth.close);

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.western,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    workflow.add(const SynastryWorkflowEvent.started());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(SynastryKey.profile('p1')));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(SynastryKey.sealedScreen), findsOneWidget);
    expect(find.byKey(SynastryKey.pendingScreen), findsNothing);
    expect(repository.submitCount, 1);

    router.pop();
    await tester.pumpAndSettle();
    await tester.drag(find.byKey(SynastryKey.screen), const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(find.byKey(SynastryKey.partnerChart), findsNothing);
    expect(find.byKey(SynastryKey.addProfile), findsOneWidget);
    expect(
      tester.widget<InkWell>(find.byKey(SynastryKey.addProfile)).onTap,
      isNotNull,
    );
    if (const bool.fromEnvironment('CAPTURE_SYNASTRY_ADD_UI')) {
      final viewport = MediaQuery.sizeOf(
        tester.element(find.byKey(SynastryKey.screen)),
      );
      final timestamp = DateTime.now()
          .toUtc()
          .add(const Duration(hours: 7))
          .toIso8601String()
          .substring(0, 19)
          .replaceAll('-', '')
          .replaceAll(':', '')
          .replaceAll('T', '-');
      await binding.takeScreenshot(
        'synastry-overview--after-reading-return-add--'
        '${viewport.width.round()}x${viewport.height.round()}--en--western--$timestamp',
      );
    }

    workflow.add(const SynastryWorkflowEvent.submissionHandled());
    await tester.pump();
  });
}

Future<void> _captureTime(
  IntegrationTestWidgetsFlutterBinding binding,
  WidgetTester tester,
  String state,
) async {
  final viewport = MediaQuery.sizeOf(
    tester.element(find.byKey(SynastryKey.profileSheet)),
  );
  final timestamp = DateTime.now()
      .toUtc()
      .toIso8601String()
      .substring(0, 19)
      .replaceAll('-', '')
      .replaceAll(':', '')
      .replaceAll('T', '-');
  await binding.takeScreenshot(
    '$state--${viewport.width.round()}x${viewport.height.round()}--en--western--$timestamp',
  );
}

final class _Repository implements ISynastryRepository {
  int submitCount = 0;
  CreateSynastryProfile? createdProfile;

  @override
  Future<List<SynastryProfile>> getProfiles() async => [_profile];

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
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) async =>
      const SynastryTurnPage(turns: [], hasNextPage: false);

  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) async {
    submitCount++;
    return SynastryTurn(
      id: 't-sealed',
      profileId: profileId,
      relationshipIntent: relationshipIntent,
      astrologyMode: astrologyMode,
      dashaWindowPreset: windowPreset,
      status: SynastryTurnStatus.answeredSealed,
      createdAt: DateTime.utc(2026, 9, 25),
      contentAccess: SynastryContentAccess.sealed,
    );
  }

  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) async {
    createdProfile = input;
    return _profile;
  }

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> getTurn(String turnId) => throw UnimplementedError();

  @override
  Future<SynastryTurn> openTurn(String turnId) => throw UnimplementedError();
}

final SynastryProfile _profile = SynastryProfile(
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

final class _BirthPlaces implements IBirthPlaceRepository {
  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) async => [
    for (var id = 7; id <= 13; id++)
      BirthPlaceEntity(
        placeId: id,
        displayName: 'Hanoi, Vietnam',
        latitude: 21.0285,
        longitude: 105.8542,
        city: 'Hanoi',
        country: 'Vietnam',
        timezone: 'Asia/Ho_Chi_Minh',
      ),
  ];
}
