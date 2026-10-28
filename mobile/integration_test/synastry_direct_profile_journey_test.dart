import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:astara/common/widgets/keys/app_time_picker_key.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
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
import 'package:astara/presentation/synastry/bloc/synastry_reading_flow_bloc.dart';
import 'package:astara/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:astara/presentation/synastry/keys/synastry_key.dart';
import 'package:astara/presentation/synastry/cubit/synastry_reading_tab_cubit.dart';
import 'package:astara/presentation/synastry/synastry_reading_screen.dart';
import 'package:astara/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:astara/presentation/synastry/synastry_screen.dart';
import 'package:astara/presentation/synastry/synastry_pending_screen.dart';
import 'package:astara/presentation/synastry/profile_sheet/synastry_profile_sheet.dart';
import 'package:astara/presentation/synastry/profile_sheet/bloc/create_synastry_profile_bloc.dart';
import 'package:astara/data/synastry/models/requests/create_synastry_profile_request.dart';
import 'package:astara/presentation/synastry/synastry_sealed_envelope_screen.dart';

import '../test/presentation/synastry/support/synastry_auth_bloc.dart';

/// Tapping a saved partner must reveal an immediately sealed response instead
/// of leaving the user on a pending screen that waits for a transition that
/// already happened on the server.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('pending reading displays three generation phases', (
    tester,
  ) async {
    final repository = _Repository();
    final workflow = SynastryWorkflowBloc(repository);
    addTearDown(workflow.close);
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider.value(
            value: workflow,
            child: const SynastryPendingScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(SynastryKey.pendingPhase(0)), findsOneWidget);
    expect(find.byKey(SynastryKey.pendingPhase(1)), findsOneWidget);
    expect(find.byKey(SynastryKey.pendingPhase(2)), findsOneWidget);
    final descriptions = [
      for (var phase = 0; phase < 3; phase++)
        tester
            .widget<Text>(
              find.byKey(SynastryKey.pendingPhaseDescription(phase)),
            )
            .data,
    ];
    await tester.pump(const Duration(milliseconds: 350));
    for (var phase = 0; phase < 3; phase++) {
      expect(
        tester
            .widget<Text>(
              find.byKey(SynastryKey.pendingPhaseDescription(phase)),
            )
            .data,
        descriptions[phase],
      );
    }
    expect(
      tester
          .widget<AnimatedOpacity>(find.byKey(SynastryKey.pendingPhase(1)))
          .opacity,
      0.5,
    );
  });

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
    expect(
      tester.widget<Text>(find.byKey(SynastryKey.addressResultSelect(7))).data,
      AppLocalizations.of(sheetContext)!.onboardingAddressSelect,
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
    final observer = _ReadingObserver();
    final router = GoRouter(
      initialLocation: Routes.home,
      routes: [
        GoRoute(
          path: Routes.home,
          builder: (_, _) => const Scaffold(body: SynastryScreen()),
        ),
        GoRoute(path: Routes.paywall, builder: (_, _) => const Scaffold()),
        ShellRoute(
          observers: [observer],
          builder: (_, _, child) => MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: auth),
              BlocProvider<SynastryReadingFlowBloc>(
                create: (_) => SynastryReadingFlowBloc(repository),
              ),
            ],
            child: child,
          ),
          routes: [
            GoRoute(
              path: Routes.synastryResult,
              builder: (context, state) => SynastrySealedEnvelopeScreen(
                turnId: state.pathParameters['turnId']!,
                onOpened: (turn) {
                  (state.extra as SynastrySealedEnvelopeArgs?)?.onOpened?.call(
                    turn,
                  );
                  observer.handoffs++;
                  context.pushReplacement(
                    Routes.synastryReading,
                    extra: SynastryReadingArgs(
                      turn: turn,
                      partnerName: 'Anjali',
                    ),
                  );
                },
              ),
            ),
            GoRoute(
              path: Routes.synastryReading,
              builder: (_, state) => BlocProvider(
                create: (_) => SynastryReadingTabCubit(),
                child: SynastryReadingScreen(
                  turn: (state.extra! as SynastryReadingArgs).turn,
                  partnerName: 'Anjali',
                ),
              ),
            ),
          ],
        ),
      ],
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      router.dispose();
    });
    addTearDown(workflow.close);
    addTearDown(search.close);
    addTearDown(auth.close);

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: auth),
            BlocProvider<SynastryWorkflowBloc>.value(value: workflow),
            BlocProvider<AddressSearchBloc>.value(value: search),
          ],
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.western,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      ),
    );
    workflow.add(const SynastryWorkflowEvent.started());
    await tester.pumpAndSettle();
    // The home tab remains mounted when Synastry is opened above it.
    Navigator.of(tester.element(find.byKey(SynastryKey.screen))).push<void>(
      SynastryScreen.route(
        workflow: workflow,
        createAddressSearch: () => AddressSearchBloc(_BirthPlaces()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(SynastryKey.profile('p1')));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(SynastryKey.sealedScreen), findsOneWidget);
    expect(find.byKey(SynastryKey.pendingScreen), findsNothing);
    expect(repository.submitCount, 1);
    expect(
      find.byKey(SynastryKey.sealedScreen, skipOffstage: false),
      findsOneWidget,
      reason: 'the retained home tab must not push a second envelope',
    );
    await tester.tap(find.byKey(SynastryKey.sealedEnvelope));
    await tester.tap(find.byKey(SynastryKey.sealedEnvelope));
    await tester.pump();
    expect(repository.openCount, 1);
    repository.openGate.complete(_openedTurn);
    await tester.pumpAndSettle();
    expect(find.byKey(SynastryKey.readingScreen), findsOneWidget);
    expect(observer.handoffs, 1);
    expect(observer.readingTransitions, 1);
    expect(repository.openCount, 1);
    expect(
      tester
          .element(find.byKey(SynastryKey.readingScreen))
          .read<SynastryReadingFlowBloc>()
          .state
          .turn
          ?.id,
      't-sealed',
    );
    if (const bool.fromEnvironment('CAPTURE_SYNASTRY_NAVIGATION_UI')) {
      await _captureNavigation(binding, tester, 'after-open-once');
    }

    await tester.tap(find.byKey(AppBarWrapperKey.backButton));
    await tester.pumpAndSettle();
    expect(find.byKey(SynastryKey.readingScreen), findsNothing);
    expect(find.byKey(SynastryKey.sealedScreen), findsNothing);
    expect(find.byKey(SynastryKey.screen), findsOneWidget);
    expect(
      workflow.state.latestTurnFor('p1')?.status,
      SynastryTurnStatus.answeredOpened,
      reason: 'returning from the reading must refresh opened-letter metadata',
    );
    await tester.dragUntilVisible(
      find.byKey(SynastryKey.profileStatus('p1')),
      find.byKey(SynastryKey.screen),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(SynastryKey.profileStatus('p1'))).data,
      '25/09/2026',
      reason: 'an opened letter must not retain the analyzing label',
    );
    expect(
      tester.widget<Text>(find.byKey(SynastryKey.profileCapBanner)).data,
      "You've reached the 1-profile limit (Free).",
    );
    await tester.ensureVisible(find.byKey(SynastryKey.profileCapUpgrade));
    await tester.tap(find.byKey(SynastryKey.profileCapUpgrade));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, Routes.paywall);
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

    if (const bool.fromEnvironment('CAPTURE_SYNASTRY_NAVIGATION_UI')) {
      await _captureNavigation(binding, tester, 'after-back-once-add-ready');
    }
    expect(tester.takeException(), isNull);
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

Future<void> _captureNavigation(
  IntegrationTestWidgetsFlutterBinding binding,
  WidgetTester tester,
  String state,
) async {
  final key = state == 'after-open-once'
      ? SynastryKey.readingScreen
      : SynastryKey.screen;
  final viewport = MediaQuery.sizeOf(tester.element(find.byKey(key)));
  final timestamp = DateTime.now()
      .toUtc()
      .toIso8601String()
      .substring(0, 19)
      .replaceAll('-', '')
      .replaceAll(':', '')
      .replaceAll('T', '-');
  await binding.takeScreenshot(
    'synastry-navigation--$state--'
    '${viewport.width.round()}x${viewport.height.round()}--en--western--$timestamp',
  );
}

class _ReadingObserver extends NavigatorObserver {
  int readingTransitions = 0;
  int handoffs = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route.settings.name == Routes.synastryReading) readingTransitions++;
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (newRoute?.settings.name == Routes.synastryReading) readingTransitions++;
  }
}

final SynastryTurn _openedTurn = SynastryTurn(
  id: 't-sealed',
  profileId: 'p1',
  relationshipIntent: SynastryRelationshipIntent.love,
  astrologyMode: AstrologyMode.western,
  dashaWindowPreset: SynastryWindowPreset.threeYears,
  status: SynastryTurnStatus.answeredOpened,
  contentAccess: SynastryContentAccess.full,
  resultText: 'A settled reading for Anjali.',
  createdAt: DateTime.utc(2026, 9, 25),
);

final class _Repository implements ISynastryRepository {
  final openGate = Completer<SynastryTurn>();
  int openCount = 0;
  int submitCount = 0;
  CreateSynastryProfile? createdProfile;
  bool hasOpened = false;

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
      SynastryTurnPage(
        turns: hasOpened ? [_openedTurn] : const [],
        hasNextPage: false,
      );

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
      Stream.value(SynastryDoneStreamEvent(sequence: 1, turnId: turnId));

  @override
  Future<SynastryTurn> getTurn(String turnId) => throw UnimplementedError();

  @override
  Future<SynastryTurn> openTurn(String turnId) async {
    openCount++;
    final turn = await openGate.future;
    hasOpened = true;
    return turn;
  }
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
