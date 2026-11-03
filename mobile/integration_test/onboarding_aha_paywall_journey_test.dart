import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'dart:async';
import 'dart:io';
import 'package:astara/app/app.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:flutter/material.dart';
import 'package:astara/common/widgets/shimmer/app_shimmer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:astara/app/di/injection.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/core/analytics/event_tracking_manager.dart';
import 'package:astara/core/analytics/i_analytics_service.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/bloc/user_profile/user_profile_bloc.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/presentation/nav_calendar/cubit/calendar_muhurta_cubit.dart';
import 'package:astara/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:astara/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:astara/presentation/nav_profile/widgets/settings/bloc/interpretation_preferences_bloc.dart';
import 'package:astara/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:astara/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:astara/core/iap/i_iap_service.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/domain/auth/entities/social_auth_provider.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/auth/i_auth_repository.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/notification/entities/notification_page_entity.dart';
import 'package:astara/domain/journal/i_journal_repository.dart';
import 'package:astara/domain/notification/i_notification_repository.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/user/i_user_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/domain/onboarding/entities/onboarding_signature.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint_submission.dart';
import 'package:astara/domain/onboarding/entities/onboarding_submit_result.dart';
import 'package:astara/domain/onboarding/i_onboarding_repository.dart';
import 'package:astara/domain/onboarding/i_first_glimpse_repository.dart';
import 'package:astara/domain/location/i_location_manager.dart';
import 'package:astara/presentation/aha_moment/aha_moment_screen.dart';
import 'package:astara/presentation/aha_moment/keys/aha_moment_key.dart';
import 'package:astara/presentation/onboarding/widgets/onboarding_page_indicator.dart';
import 'package:astara/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';
import 'package:astara/presentation/current_subscription/keys/current_subscription_key.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/nav_home/cubit/home_upcoming_transits_cubit.dart';
import 'package:astara/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:astara/presentation/notification/cubit/notification_badge_cubit.dart';
import 'package:astara/presentation/notification/cubit/notification_status_cubit.dart';
import 'package:astara/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart';
import 'package:astara/presentation/rectification/bloc/rectification_entry_cubit/rectification_entry_cubit.dart';
import 'package:astara/presentation/paywall/keys/paywall_key.dart';
import '../test/support/home_dependencies_fixture.dart';
import '../test/support/conversation_location_test_doubles.dart';
import '../test/support/notification_repository_test_stubs.dart';

final class _SavedFirstGlimpseRepository implements IFirstGlimpseRepository {
  final ready = Completer<void>();
  @override
  Future<List<OnboardingSignature>> getSignatures() async {
    await ready.future;
    return const [
      OnboardingSignature(
        id: 'saved',
        insight: 'Saved reading',
        question: 'Saved question?',
      ),
    ];
  }
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await sl.reset();
    sl.registerFactory<PaywallBloc>(_TestPaywallBloc.new);
    _registerNotificationBadgeCubit();
  });

  tearDown(sl.reset);

  testWidgets(
    'unknown birth time consent goes directly Home without First Glimpse or paywall',
    (tester) async {
      final pendingUser = _user.copyWith(
        hasCompletedOnboarding: false,
        name: 'Linh',
        gender: Gender.female,
        profileSubmittedAt: DateTime.utc(2026, 9, 14),
        birthDate: DateTime.utc(1996, 7, 17),
        birthCity: 'Hanoi',
        birthTimezone: 'Asia/Ho_Chi_Minh',
        birthTimeKnowledge: BirthTimeKnowledge.unknown,
        birthHour: null,
        birthMinute: null,
        interests: const [InterpretationDomain.health],
        readingVoice: ReadingVoiceEnum.practicalCoach,
        readingLength: ReadingDepthEnum.brief,
        nextRequiredCheckpoint: OnboardingCheckpoint.consent,
      );
      final repository = _UnknownConsentRepository(
        pendingUser.copyWith(
          hasCompletedOnboarding: true,
          nextRequiredCheckpoint: null,
          accessMode: AccessMode.lifeMap,
          birthHour: 0,
          birthMinute: 0,
        ),
      );
      sl.registerFactory<OnboardingBloc>(
        () => OnboardingBloc(repository, const NoopAnalyticsService()),
      );
      sl.registerSingleton<ILocationManager>(FakeLocationManager());
      final authBloc = _TestAuthBloc()
        ..setState(AuthState.onboardingRequired(pendingUser));
      final router = buildAppRouter(authBloc);
      addTearDown(authBloc.close);
      addTearDown(router.dispose);

      await tester.pumpWidget(_routerHarness(authBloc, router));
      await tester.pumpAndSettle();
      expect(find.byKey(OnboardingKey.consentCard), findsOneWidget);
      await tester.ensureVisible(find.byKey(OnboardingKey.consentCheckbox));
      await tester.pumpAndSettle();
      await _captureUnknownCompletion(binding, tester, 'before-consent');
      await tester.tap(find.byKey(OnboardingKey.consentCheckbox));
      await tester.pump();
      await tester.tap(find.byKey(OnboardingKey.continueButton));
      await tester.pumpAndSettle();

      expect(
        repository.submissions.single.checkpoint,
        OnboardingCheckpoint.consent,
      );
      expect(repository.submissions.single.birthTime, isNull);
      expect(authBloc.state.isAuthenticated, isTrue);
      expect(authBloc.state.user?.accessMode, AccessMode.journal);
      expect(authBloc.state.user?.birthHour, isNull);
      expect(authBloc.state.user?.birthMinute, isNull);
      expect(find.byKey(HomeKey.screen), findsOneWidget);
      expect(find.byKey(AhaMomentKey.screen), findsNothing);
      expect(find.byKey(PaywallKey.startTrialButton), findsNothing);
      expect(router.routeInformationProvider.value.uri.path, Routes.home);
      await _captureUnknownCompletion(
        binding,
        tester,
        'after-unknown-consent-home',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'completed account reopens saved First Glimpse without route extras',
    (tester) async {
      final repository = _SavedFirstGlimpseRepository();
      sl.registerSingleton<IFirstGlimpseRepository>(repository);
      final authBloc = _TestAuthBloc();
      final router = buildAppRouter(authBloc);
      addTearDown(authBloc.close);
      addTearDown(router.dispose);
      await tester.pumpWidget(_routerHarness(authBloc, router));
      authBloc.setState(const AuthState.authenticated(_user));
      await tester.pumpAndSettle();
      router.go(Routes.ahaMoment);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        tester.widget(find.byKey(AhaMomentKey.loading)),
        isA<AppShimmerV2>(),
      );
      repository.ready.complete();
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Text>(find.byKey(AhaMomentKey.signatureContent('saved')))
            .data,
        'Saved reading',
      );
      await tester.tap(find.byKey(AhaMomentKey.continueButton));
      await tester.pumpAndSettle();
      expect(find.byKey(HomeKey.screen), findsOneWidget);
      expect(find.byKey(PaywallKey.startTrialButton), findsNothing);
    },
  );

  testWidgets(
    'real app content refresh cannot replace onboarding Aha before Continue',
    (tester) async {
      final authBloc = _TestAuthBloc();
      final router = buildAppRouter(authBloc);
      final languageBloc = AppLanguageBloc(_InMemorySecureStore());
      final ready = languageBloc.stream.firstWhere(
        (s) => s is AppLanguageReady,
      );
      languageBloc.add(const AppLanguageEvent.initialRequested());
      await ready;
      addTearDown(authBloc.close);
      addTearDown(router.dispose);
      addTearDown(languageBloc.close);
      await tester.pumpWidget(
        AstaraApp(
          authBloc: authBloc,
          appLanguageBloc: languageBloc,
          appLanguageManager: sl<AppLanguageManager>(),
          routerConfig: router,
        ),
      );
      authBloc.setState(const AuthState.authenticated(_user));
      await tester.pumpAndSettle();
      authBloc.setState(
        const AuthState.authenticated(
          _user,
          acknowledgedLanguage: AppLanguageChoice.en,
          languageAcknowledgementRevision: 1,
        ),
      );
      // The onboarding listener schedules its push after authentication.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        router.push(
          Routes.ahaMoment,
          extra: const AhaMomentRouteArgs(openPaywallOnContinue: true),
        );
      });
      await tester.pumpAndSettle();
      expect(find.byKey(AhaMomentKey.screen), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      expect(find.byKey(AhaMomentKey.screen), findsOneWidget);
      expect(find.byKey(PaywallKey.continueWithFreeButton), findsNothing);
      await tester.tap(find.byKey(AhaMomentKey.continueButton));
      await tester.pumpAndSettle();
      expect(find.byKey(PaywallKey.continueWithFreeButton), findsOneWidget);
      await tester.tap(find.byKey(PaywallKey.continueWithFreeButton));
      await tester.pumpAndSettle();
      expect(find.byKey(HomeKey.screen), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'free onboarding stays on Aha, opens Paywall on Continue, then reaches Home',
    (tester) async {
      final authBloc = _TestAuthBloc();
      final router = buildAppRouter(authBloc);
      addTearDown(authBloc.close);
      addTearDown(router.dispose);

      await tester.pumpWidget(_routerHarness(authBloc, router));
      authBloc.setState(const AuthState.authenticated(_user));
      await tester.pumpAndSettle();

      router.push(
        Routes.ahaMoment,
        extra: const AhaMomentRouteArgs(
          openPaywallOnContinue: true,
          signatures: [
            OnboardingSignature(
              id: 'short',
              insight: 'A short personal insight.',
              question: 'What can I learn?',
            ),
            OnboardingSignature(
              id: 'second',
              insight: 'Another short personal insight.',
              question: 'What can I explore?',
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(AhaMomentKey.screen), findsOneWidget);
      final card = tester.getRect(
        find.byKey(AhaMomentKey.signatureCard('short')),
      );
      final carousel = tester.getRect(find.byKey(AhaMomentKey.carousel));
      expect(card.height, closeTo(carousel.height - 40, 0.01));
      final indicator = find.byKey(AhaMomentKey.pageIndicator);
      expect(tester.widget<OnboardingPageIndicator>(indicator).pageCount, 2);
      expect(tester.widget<OnboardingPageIndicator>(indicator).currentPage, 0);
      await tester.drag(
        find.byKey(AhaMomentKey.carousel),
        const Offset(-400, 0),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<OnboardingPageIndicator>(indicator).currentPage, 1);
      expect(
        find.byKey(AhaMomentKey.signatureQuestion('second')),
        findsNothing,
      );
      expect(
        tester
            .widget<Text>(find.byKey(AhaMomentKey.signatureContent('second')))
            .data,
        'Another short personal insight.',
      );

      await tester.pump(const Duration(seconds: 4));
      expect(find.byKey(AhaMomentKey.screen), findsOneWidget);
      expect(find.byKey(PaywallKey.continueWithFreeButton), findsNothing);
      await tester.tap(find.byKey(AhaMomentKey.continueButton));
      await tester.pumpAndSettle();

      expect(find.byKey(PaywallKey.continueWithFreeButton), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(PaywallKey.annualSavings)).data,
        r'Save $15.89',
      );
      expect(
        tester.widget<Text>(find.byKey(PaywallKey.savedProfilesFeature)).data,
        'Save 4 Synastry profiles total (1 free + 3 with Pro)',
      );
      expect(
        AppLocalizations.of(
          tester.element(find.byKey(PaywallKey.savedProfilesFeature)),
        )!.proAskPriestDaily,
        'Ask the Priest 8× every day',
      );
      if (const bool.fromEnvironment('CAPTURE_PAYWALL_SAVINGS_UI')) {
        final timestamp = DateTime.now().toUtc().toIso8601String().replaceAll(
          RegExp(r'[^0-9]'),
          '',
        );
        await tester.drag(
          find.byKey(PaywallKey.featureChipsScroll),
          const Offset(800, 0),
        );
        await tester.pumpAndSettle();
        final binding = IntegrationTestWidgetsFlutterBinding.instance;
        await binding.convertFlutterSurfaceToImage();
        await tester.pump();
        await binding.takeScreenshot(
          'paywall--conversation-quota--pixel-6-pro--en--western--$timestamp',
        );
        await tester.pumpWidget(
          _routerHarness(authBloc, router, locale: const Locale('vi')),
        );
        await tester.pumpAndSettle();
        expect(
          tester.widget<Text>(find.byKey(PaywallKey.savedProfilesFeature)).data,
          'Lưu tổng cộng 4 hồ sơ Synastry (1 miễn phí + 3 thêm với Pro)',
        );
        await tester.drag(
          find.byKey(PaywallKey.featureChipsScroll),
          const Offset(800, 0),
        );
        await tester.pumpAndSettle();
        await IntegrationTestWidgetsFlutterBinding.instance.takeScreenshot(
          'paywall--conversation-quota--pixel-6-pro--vi--western--$timestamp',
        );
      }
      await tester.tap(find.byKey(PaywallKey.continueWithFreeButton));
      await tester.pumpAndSettle();

      expect(find.byKey(HomeKey.screen), findsOneWidget);
      expect(find.byKey(AhaMomentKey.screen), findsNothing);
      expect(find.byKey(PaywallKey.continueWithFreeButton), findsNothing);
    },
  );

  testWidgets('Pro onboarding closes Aha to Home only on Continue', (
    tester,
  ) async {
    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);

    await tester.pumpWidget(_routerHarness(authBloc, router));
    authBloc.setState(const AuthState.authenticated(_user));
    await tester.pumpAndSettle();

    router.push(
      Routes.ahaMoment,
      extra: const AhaMomentRouteArgs(openPaywallOnContinue: false),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    expect(find.byKey(AhaMomentKey.screen), findsOneWidget);

    await tester.tap(find.byKey(AhaMomentKey.continueButton));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.screen), findsOneWidget);
    expect(find.byKey(AhaMomentKey.screen), findsNothing);
  });

  testWidgets(
    'a Pro user opening the paywall sees their current subscription instead',
    (tester) async {
      await sl.reset();
      sl.registerFactory<PaywallBloc>(_ProPaywallBloc.new);
      _registerNotificationBadgeCubit();

      final authBloc = _TestAuthBloc(
        paymentRepository: _ProPaymentRepository(),
      );
      final router = buildAppRouter(authBloc);
      addTearDown(authBloc.close);
      addTearDown(router.dispose);

      await tester.pumpWidget(_routerHarness(authBloc, router));
      authBloc.setState(const AuthState.authenticated(_proUser));
      await tester.pumpAndSettle();

      router.push(Routes.paywall);
      await tester.pumpAndSettle();

      expect(find.byKey(CurrentSubscriptionKey.screen), findsOneWidget);
      expect(find.byKey(PaywallKey.startTrialButton), findsNothing);
      expect(
        tester.widget<Text>(find.byKey(CurrentSubscriptionKey.planName)).data,
        'Pro Yearly',
      );
      expect(
        tester
            .widget<Text>(find.byKey(CurrentSubscriptionKey.statusBadge))
            .data,
        'ACTIVE',
      );
      expect(
        tester.widget<Text>(find.byKey(CurrentSubscriptionKey.price)).data,
        r'$79.99',
      );
    },
  );

  testWidgets('a completed authenticated startup goes to Home without Aha', (
    tester,
  ) async {
    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);

    await tester.pumpWidget(_routerHarness(authBloc, router));
    authBloc.setState(const AuthState.authenticated(_user));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.screen), findsOneWidget);
    expect(find.byKey(AhaMomentKey.screen), findsNothing);
    expect(router.routeInformationProvider.value.uri.path, Routes.home);
  });
}

Widget _routerHarness(
  AuthBloc authBloc,
  GoRouter router, {
  Locale locale = const Locale('en'),
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => BlocProvider<AuthBloc>.value(
    value: authBloc,
    child: MaterialApp.router(
      theme: AppTheme.western,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  ),
);

/// Home's header reads this cubit from the container the moment the router
/// builds the Home shell, so every journey here needs it registered.
void _registerNotificationBadgeCubit() {
  sl.registerSingleton<AppLanguageManager>(
    AppLanguageManager()..updateLanguage('en'),
  );
  // The Aha route reports Sheet 1 #6 through the analytics seam.
  sl.registerLazySingleton<IAnalyticsService>(NoopAnalyticsService.new);
  sl.registerLazySingleton<EventTrackingManager>(
    () => EventTrackingManager(sl<IAnalyticsService>()),
  );
  // Home's route boundary resolves the journal lease holder eagerly, and the
  // shell provides its list BLoC.
  sl.registerLazySingleton<IJournalRepository>(InertJournalRepository.new);
  sl.registerFactory<JournalListBloc>(
    () => JournalListBloc(sl<IJournalRepository>()),
  );
  // The real Home route resolves every dependency below through the container.
  final home = homeDependenciesFixture(
    journalRepository: sl<IJournalRepository>(),
    notificationRepository: _UnreadNotificationRepository(),
  );
  sl.registerFactory<NotificationStatusCubit>(home.createNotificationStatus);
  sl.registerFactory<HomeUpcomingTransitsCubit>(home.createUpcomingTransits);
  sl.registerFactory<CalendarMuhurtaCubit>(home.createCalendarMuhurta);
  sl.registerFactory(home.createCalendarMonth);
  sl.registerFactoryParam<
    InterpretationDeepDiveBloc,
    InterpretationDomain,
    void
  >((domain, _) => home.createDeepDive(domain));
  sl.registerFactory<RectificationEntryCubit>(home.createRectificationEntry);
  sl.registerFactory<SynastryWorkflowBloc>(home.createSynastryWorkflow);
  sl.registerFactory<AddressSearchBloc>(home.createAddressSearch);
  sl.registerFactory<InterpretationPreferencesBloc>(
    home.createInterpretationPreferences,
  );
  sl.registerFactory<LifeMapChartBloc>(home.createLifeMapChart);
  sl.registerFactory<UserProfileBloc>(home.createUserProfile);
  sl.registerFactory<NotificationBadgeCubit>(
    () => NotificationBadgeCubit(_UnreadNotificationRepository()),
  );
}

final class _UnreadNotificationRepository
    with NoopDeviceTokenRegistration
    implements INotificationRepository {
  @override
  Future<int> getUnreadCount() async => 0;

  @override
  Future<NotificationPageEntity> getFeed({
    int page = 1,
    int limit = INotificationRepository.defaultPageSize,
  }) => throw UnimplementedError();

  @override
  Future<void> markRead(String notificationId) => throw UnimplementedError();
}

const _user = UserEntity(
  id: 'journey-user',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
  accessMode: AccessMode.lifeMap,
  birthTimeKnowledge: BirthTimeKnowledge.known,
  birthHour: 8,
  birthMinute: 30,
);

const _proUser = UserEntity(
  id: 'journey-pro-user',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
  plan: PaymentPlan.pro,
  accessMode: AccessMode.lifeMap,
  birthTimeKnowledge: BirthTimeKnowledge.known,
  birthHour: 8,
  birthMinute: 30,
);

Future<void> _captureUnknownCompletion(
  IntegrationTestWidgetsFlutterBinding binding,
  WidgetTester tester,
  String state,
) async {
  const directory = String.fromEnvironment('ONBOARDING_EVIDENCE_DIR');
  if (directory.isEmpty) return;
  final timestamp = DateTime.now()
      .toIso8601String()
      .split('.')
      .first
      .replaceAll(RegExp(r'[-:]'), '')
      .replaceFirst('T', '-');
  final name = 'onboarding--$state--iphone-18-pro--en--western--$timestamp';
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 300)),
  );
  final bytes = await binding.takeScreenshot(name);
  final file = File('$directory/$name.png');
  await file.parent.create(recursive: true);
  await file.writeAsBytes(bytes);
}

final class _UnknownConsentRepository implements IOnboardingRepository {
  _UnknownConsentRepository(this.user);

  final UserEntity user;
  final submissions = <OnboardingCheckpointSubmission>[];

  @override
  Future<OnboardingSubmitResult> submit(
    OnboardingCheckpointSubmission submission,
  ) async {
    submissions.add(submission);
    return OnboardingSubmitResult.finalSession(
      user,
      signatures: const [
        OnboardingSignature(
          id: 'provisional',
          insight: 'Reading calculated from a temporary time',
          question: 'Provisional question',
        ),
      ],
    );
  }
}

final class _TestAuthBloc extends AuthBloc {
  _TestAuthBloc({IPaymentRepository? paymentRepository})
    : this._(paymentRepository ?? _TestPaymentRepository());

  _TestAuthBloc._(this.paymentRepository)
    : super(
        _UnusedAuthRepository(),
        LocalAuthSessionStore(_InMemorySecureStore()),
        _UnusedUserRepository(),
        paymentRepository,
      );

  final IPaymentRepository paymentRepository;

  @override
  void add(AuthEvent event) {
    // This harness injects sessions explicitly; secure-store startup must not
    // race those sessions and replace them with an unauthenticated result.
    if (event is AuthStartupRequested) return;
    super.add(event);
  }

  void setState(AuthState state) {
    if (paymentRepository case final _TestPaymentRepository repository) {
      repository.snapshot = PaymentStateSnapshotEntity(
        entitlement: PaymentEntitlementEntity(
          plan: state.user?.plan ?? PaymentPlan.free,
        ),
      );
    }
    emit(state);
  }
}

final class _TestPaywallBloc extends PaywallBloc {
  _TestPaywallBloc()
    : super(
        _TestIapService(),
        _TestPaymentRepository(),
        const NoopAnalyticsService(),
      );
}

final class _ProPaywallBloc extends PaywallBloc {
  _ProPaywallBloc()
    : super(
        _TestIapService(),
        _ProPaymentRepository(),
        const NoopAnalyticsService(),
      );
}

final class _ProPaymentRepository implements IPaymentRepository {
  static const _snapshot = PaymentStateSnapshotEntity(
    entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
    subscription: PaymentSubscriptionSnapshotEntity(
      provider: StorePaymentProvider.apple,
      currentProductId: StoreProductId.annual,
      billingPeriod: StoreBillingPeriod.yearly,
      status: StoreSubscriptionStatus.active,
      currentPeriodStart: '2026-07-14T00:00:00Z',
      currentPeriodEnd: '2027-07-14T00:00:00Z',
      autoRenewing: true,
    ),
  );

  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async => _snapshot;

  @override
  Future<PaymentStateSnapshotEntity> restore({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) async => _snapshot;

  @override
  Future<PaymentStateSnapshotEntity> verify({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) async => _snapshot;
}

final class _TestIapService implements IIapService {
  @override
  Future<List<IapProduct>> queryProducts() async => [
    for (final productId in StoreProductId.values)
      IapProduct(
        productId: productId,
        title: productId.wireValue,
        priceDisplay: productId == StoreProductId.monthly
            ? r'$7.99'
            : r'$79.99',
        rawPrice: productId == StoreProductId.monthly ? 7.99 : 79.99,
        currencyCode: 'USD',
      ),
  ];

  @override
  Stream<IapPurchase> get purchaseUpdates => const Stream.empty();

  @override
  Future<void> buy(IapProduct product) async {}

  @override
  Future<void> changeSubscription(IapProduct product) async {}

  @override
  Future<List<IapPurchase>> restorePurchases() async => const [];

  @override
  Future<void> completePurchase(IapPurchase purchase) async {}
}

final class _InMemorySecureStore implements SecureStore {
  @override
  Future<void> delete(String key) async {}

  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {}
}

final class _UnusedAuthRepository implements IAuthRepository {
  @override
  Future<void> logout() => throw UnimplementedError();

  @override
  Future<UserEntity> loginWithSocial({
    required SocialAuthProvider provider,
    required String idToken,
    required String language,
    String? timezone,
    String? authorizationCode,
    String? fullName,
    bool reactivateAccount = false,
  }) => throw UnimplementedError();
}

final class _UnusedUserRepository implements IUserRepository {
  @override
  Future<UserEntity> updateLanguage(
    AppLanguageChoice language, {
    bool Function()? isSessionCurrent,
  }) async => (await fetchMe()).copyWith(language: language.code);

  @override
  Future<UserEntity> fetchMe() => throw UnimplementedError();
  @override
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  }) => throw UnimplementedError();
  @override
  Future<void> deleteAccount() => throw UnimplementedError();
}

final class _TestPaymentRepository implements IPaymentRepository {
  PaymentStateSnapshotEntity snapshot = const PaymentStateSnapshotEntity(
    entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
  );

  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async => snapshot;

  @override
  Future<PaymentStateSnapshotEntity> restore({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) => throw UnimplementedError();

  @override
  Future<PaymentStateSnapshotEntity> verify({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) => throw UnimplementedError();
}
