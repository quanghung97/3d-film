import 'dart:io';

import 'package:astara/domain/user/entities/app_language_choice.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:astara/app/router/go_router_refresh_stream.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:astara/core/iap/i_iap_service.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/auth/entities/social_auth_provider.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/auth/i_auth_repository.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/onboarding/entities/birth_place_entity.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint_submission.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/domain/onboarding/entities/onboarding_signature.dart';
import 'package:astara/domain/onboarding/entities/onboarding_submit_result.dart';
import 'package:astara/domain/onboarding/i_birth_place_repository.dart';
import 'package:astara/domain/onboarding/i_onboarding_repository.dart';
import 'package:astara/domain/user/i_user_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import '../test/support/conversation_location_test_doubles.dart';
import 'package:astara/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:astara/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';
import 'package:astara/presentation/onboarding/onboarding_screen.dart';
import 'package:astara/presentation/aha_moment/keys/aha_moment_key.dart';
import 'package:astara/domain/paywall/entities/paywall_result.dart';
import 'package:astara/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart';
import 'package:astara/presentation/paywall/keys/paywall_key.dart';
import 'package:astara/presentation/paywall/paywall_screen.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  for (final plan in PaymentPlan.values) {
    testWidgets('completes onboarding at Birth chart (${plan.name})', (
      tester,
    ) async {
      const hanoi = BirthPlaceEntity(
        placeId: 13,
        displayName: 'Hanoi, Vietnam',
        latitude: 21.0278,
        longitude: 105.8342,
        city: 'Hanoi',
        country: 'Vietnam',
      );
      final birthday = DateTime(1996, 9, 14);
      final sessionStore = _TrackingLocalAuthSessionStore();
      final authBloc = _JourneyAuthBloc(
        sessionStore: sessionStore,
        initialUser: _incompleteUser(
          nextRequiredCheckpoint: OnboardingCheckpoint.profile,
        ),
      );
      final onboardingRepository = _ScriptedOnboardingRepository({
        OnboardingCheckpoint.profile: OnboardingSubmitResult.intermediate(
          _incompleteUser(
            name: 'Linh',
            birthDate: birthday,
            nextRequiredCheckpoint: OnboardingCheckpoint.birthDate,
          ),
        ),
        OnboardingCheckpoint.birthDate: OnboardingSubmitResult.intermediate(
          _incompleteUser(
            name: 'Linh',
            birthDate: birthday,
            nextRequiredCheckpoint: OnboardingCheckpoint.birthPlace,
          ),
        ),
        OnboardingCheckpoint.birthPlace: OnboardingSubmitResult.intermediate(
          _incompleteUser(
            name: 'Linh',
            birthDate: birthday,
            birthCity: hanoi.city,
            birthTimezone: 'Asia/Ho_Chi_Minh',
            birthLatitude: hanoi.latitude,
            birthLongitude: hanoi.longitude,
            nextRequiredCheckpoint: OnboardingCheckpoint.birthTimeKnowledge,
          ),
        ),
        OnboardingCheckpoint.birthTimeKnowledge:
            OnboardingSubmitResult.intermediate(
              _incompleteUser(
                name: 'Linh',
                birthDate: birthday,
                birthCity: hanoi.city,
                birthTimezone: 'Asia/Ho_Chi_Minh',
                birthLatitude: hanoi.latitude,
                birthLongitude: hanoi.longitude,
                birthTimeKnowledge: BirthTimeKnowledge.known,
                birthHour: 4,
                birthMinute: 0,
                nextRequiredCheckpoint: OnboardingCheckpoint.birthTime,
              ),
            ),
        OnboardingCheckpoint.birthTime: OnboardingSubmitResult.intermediate(
          _incompleteUser(
            name: 'Linh',
            birthDate: birthday,
            birthCity: hanoi.city,
            birthTimezone: 'Asia/Ho_Chi_Minh',
            birthLatitude: hanoi.latitude,
            birthLongitude: hanoi.longitude,
            birthTimeKnowledge: BirthTimeKnowledge.known,
            birthHour: 4,
            birthMinute: 0,
            nextRequiredCheckpoint: OnboardingCheckpoint.preferences,
          ),
        ),
        OnboardingCheckpoint.preferences: OnboardingSubmitResult.intermediate(
          _incompleteUser(
            name: 'Linh',
            birthDate: birthday,
            birthCity: hanoi.city,
            birthTimezone: 'Asia/Ho_Chi_Minh',
            birthLatitude: hanoi.latitude,
            birthLongitude: hanoi.longitude,
            birthTimeKnowledge: BirthTimeKnowledge.known,
            birthHour: 4,
            birthMinute: 0,
            interests: const [InterpretationDomain.health],
            readingVoice: ReadingVoiceEnum.practicalCoach,
            nextRequiredCheckpoint: OnboardingCheckpoint.readingLength,
          ),
        ),
        OnboardingCheckpoint.readingLength: OnboardingSubmitResult.intermediate(
          _incompleteUser(
            name: 'Linh',
            birthDate: birthday,
            birthCity: hanoi.city,
            birthTimezone: 'Asia/Ho_Chi_Minh',
            birthLatitude: hanoi.latitude,
            birthLongitude: hanoi.longitude,
            birthTimeKnowledge: BirthTimeKnowledge.known,
            birthHour: 4,
            birthMinute: 0,
            interests: const [InterpretationDomain.health],
            readingVoice: ReadingVoiceEnum.practicalCoach,
            readingLength: ReadingDepthEnum.brief,
            nextRequiredCheckpoint: OnboardingCheckpoint.consent,
          ),
        ),
        OnboardingCheckpoint.consent: OnboardingSubmitResult.finalSession(
          _completedUser().copyWith(plan: plan),
          signatures: const [
            OnboardingSignature(
              id: 'sig-1',
              insight: '# First\n\nInsight one',
              question: 'Question one?',
            ),
            OnboardingSignature(
              id: 'sig-2',
              insight: '# Second\n\nInsight two',
              question: 'Question two?',
            ),
          ],
        ),
      });
      final onboardingBloc = OnboardingBloc(
        onboardingRepository,
        const NoopAnalyticsService(),
      );
      const birthPlaceRepository = _FakeBirthPlaceRepository([hanoi]);
      Object? paywallExtra;
      final router = GoRouter(
        navigatorKey: rootNavigatorKey,
        initialLocation: Routes.onboarding,
        refreshListenable: GoRouterRefreshStream(authBloc.stream),
        redirect: (_, state) =>
            authBloc.state.isAuthenticated &&
                state.uri.path == Routes.onboarding
            ? Routes.birthChart
            : null,
        routes: [
          GoRoute(
            path: Routes.onboarding,
            builder: (_, _) => MultiBlocProvider(
              providers: [
                BlocProvider<OnboardingBloc>.value(value: onboardingBloc),
                BlocProvider<AddressSearchBloc>(
                  create: (_) => AddressSearchBloc(birthPlaceRepository),
                ),
              ],
              child: OnboardingScreen(locationManager: FakeLocationManager()),
            ),
          ),
          // The journey ends at authentication; Home's unrelated repositories
          // are outside this onboarding fixture.
          GoRoute(
            path: Routes.birthChart,
            builder: (_, _) => const Scaffold(body: SizedBox.shrink()),
          ),
          GoRoute(
            path: Routes.paywall,
            builder: (context, state) {
              paywallExtra = state.extra;
              return BlocProvider(
                create: (_) => PaywallBloc(
                  _JourneyIapService(),
                  _UnusedPaymentRepository(),
                  const NoopAnalyticsService(),
                )..add(const PaywallEvent.productsRequested()),
                child: PaywallScreen(trigger: paywallExtra as PaywallTrigger),
              );
            },
          ),
        ],
      );
      addTearDown(() async {
        router.dispose();
        await onboardingBloc.close();
        await authBloc.close();
      });

      await tester.pumpWidget(
        _routerHarness(authBloc: authBloc, router: router),
      );
      await tester.pumpAndSettle();

      // A login without a submitted Profile starts at the intro carousel.
      expect(find.byKey(OnboardingKey.carousel), findsOneWidget);
      expect(find.byKey(OnboardingKey.nameField), findsNothing);
      final skip = find.byKey(OnboardingKey.carouselSkipButton);
      expect(
        tester.widget<TextButton>(skip).style!.backgroundColor?.resolve({}),
        Colors.transparent,
      );
      expect(
        tester.widget<TextButton>(skip).style!.padding!.resolve({}),
        EdgeInsets.symmetric(
          horizontal: tester.element(skip).w(12),
          vertical: tester.element(skip).h(6),
        ),
      );
      final skipRect = tester.getRect(skip);
      final continueRect = tester.getRect(
        find.byKey(OnboardingKey.carouselContinueButton),
      );
      final swipe = await tester.startGesture(
        tester.getCenter(find.byKey(OnboardingKey.carousel)),
      );
      await swipe.moveBy(const Offset(-120, 0));
      await tester.pump();
      await swipe.moveBy(const Offset(-40, 0));
      await tester.pump();
      expect(
        tester.getSize(find.byKey(OnboardingKey.carouselIndicatorDot(0))).width,
        inExclusiveRange(
          tester.element(find.byKey(OnboardingKey.carouselIndicator)).w(6),
          tester.element(find.byKey(OnboardingKey.carouselIndicator)).w(24),
        ),
      );
      expect(
        tester.getSize(find.byKey(OnboardingKey.carouselIndicatorDot(1))).width,
        inExclusiveRange(
          tester.element(find.byKey(OnboardingKey.carouselIndicator)).w(6),
          tester.element(find.byKey(OnboardingKey.carouselIndicator)).w(24),
        ),
      );
      if (const bool.fromEnvironment('CAPTURE_ONBOARDING_INDICATOR_UI')) {
        final timestamp = DateTime.now()
            .toUtc()
            .toIso8601String()
            .substring(0, 19)
            .replaceAll('-', '')
            .replaceAll(':', '')
            .replaceAll('T', '-');
        await binding.takeScreenshot(
          'onboarding-indicator--mid-swipe--iphone-14-pro-max--en--western--$timestamp',
        );
      }
      expect(find.byKey(OnboardingKey.carouselSkipButton), findsOneWidget);
      expect(find.byKey(OnboardingKey.carouselContinueButton), findsOneWidget);
      expect(
        tester.getRect(find.byKey(OnboardingKey.carouselSkipButton)),
        skipRect,
      );
      expect(
        tester.getRect(find.byKey(OnboardingKey.carouselContinueButton)),
        continueRect,
      );
      await swipe.moveBy(const Offset(160, 0));
      await swipe.up();
      await tester.pumpAndSettle();
      const carouselTitles = ['Meet The Priest', 'See How Your Fate Aligns'];
      for (var index = 0; index < carouselTitles.length; index++) {
        expect(find.byKey(OnboardingKey.nameField), findsNothing);
        expect(
          tester
              .widget<Text>(find.byKey(OnboardingKey.carouselTitle(index)))
              .data,
          carouselTitles[index],
        );
        final fade = tester.widget<DecoratedBox>(
          find.byKey(OnboardingKey.carouselArtworkFade(index)),
        );
        expect(
          ((fade.decoration as BoxDecoration).gradient! as LinearGradient)
              .colors,
          const [Color(0x000A0A0A), Color(0xFF0A0A0A)],
        );
        expect(
          tester
              .getSemantics(find.byKey(OnboardingKey.carouselContinueButton))
              .label,
          endsWith('Continue'),
        );
        final ready = find.byKey(OnboardingKey.carouselVideoReady(index));
        final deadline = DateTime.now().add(const Duration(seconds: 10));
        while (ready.evaluate().isEmpty && DateTime.now().isBefore(deadline)) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump();
        }
        expect(ready, findsOneWidget);
        if (const bool.fromEnvironment('CAPTURE_ONBOARDING_CAROUSEL_UI')) {
          // Native texture presentation can lag the initialized Dart controller.
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 300)),
          );
          await tester.pump();
          if (Platform.isAndroid && index == 0) {
            await binding.convertFlutterSurfaceToImage();
            await tester.pump();
          }
          final timestamp = DateTime.now()
              .toUtc()
              .toIso8601String()
              .substring(0, 19)
              .replaceAll('-', '')
              .replaceAll(':', '')
              .replaceAll('T', '-');
          await binding.takeScreenshot(
            'onboarding-carousel--after-slide-${index + 1}--iphone-14-pro-max--en--western--$timestamp',
          );
        }
        await tester.tap(find.byKey(OnboardingKey.carouselContinueButton));
        await tester.pumpAndSettle();
      }
      expect(find.byKey(OnboardingKey.carousel), findsNothing);
      expect(find.byKey(OnboardingKey.languageScreen), findsOneWidget);
      await tester.tap(find.byKey(OnboardingKey.languageOption('en')));
      await tester.pump();
      await tester.tap(find.byKey(OnboardingKey.languageContinue));
      await tester.pumpAndSettle();
      expect(find.byKey(OnboardingKey.locationPermission), findsOneWidget);
      expect(find.byKey(OnboardingKey.nameField), findsNothing);
      await tester.tap(find.byKey(OnboardingKey.locationSkip));
      await tester.pumpAndSettle();
      expect(find.byKey(OnboardingKey.nameField), findsOneWidget);

      await tester.enterText(find.byKey(OnboardingKey.nameField), 'Linh');
      await tester.tap(find.byKey(OnboardingKey.genderOption('female')));
      await tester.pump();
      expect(
        tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
        isNotNull,
        reason: 'Name and gender are the complete profile input',
      );
      if (const bool.fromEnvironment('CAPTURE_ORIENTATION_UI')) {
        FocusScope.of(
          tester.element(find.byKey(OnboardingKey.nameField)),
        ).unfocus();
        await tester.pumpAndSettle();
        final viewport = MediaQuery.sizeOf(
          tester.element(find.byKey(OnboardingKey.profileCard)),
        );
        final timestamp = DateTime.now()
            .toUtc()
            .toIso8601String()
            .substring(0, 19)
            .replaceAll('-', '')
            .replaceAll(':', '')
            .replaceAll('T', '-');
        final titleRect = tester.getRect(find.byKey(OnboardingKey.title));
        final cardRect = tester.getRect(find.byKey(OnboardingKey.profileCard));
        expect(
          cardRect.top - titleRect.bottom,
          greaterThan(60),
          reason:
              'The compact card is centered in the body rather than stuck under the title',
        );
        await binding.takeScreenshot(
          'onboarding-profile--after-centered-name-gender--${viewport.width.round()}x${viewport.height.round()}--en--western--$timestamp',
        );
      }
      await _continue(tester);
      expect(find.byKey(OnboardingKey.birthDateCard), findsOneWidget);

      await _continue(tester);
      expect(find.byKey(OnboardingKey.addressSearchField), findsOneWidget);

      await tester.enterText(
        find.byKey(OnboardingKey.addressSearchField),
        'Hanoi',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.byKey(OnboardingKey.addressResults), findsOneWidget);
      expect(
        find.byKey(OnboardingKey.addressResult(hanoi.placeId)),
        findsOneWidget,
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(OnboardingKey.addressResultSelect(hanoi.placeId)),
            )
            .data,
        'Select',
      );
      await tester.tap(find.byKey(OnboardingKey.addressResult(hanoi.placeId)));
      await tester.pump();
      expect(onboardingBloc.state.birthPlace, hanoi);

      await _continue(tester);
      expect(find.byKey(OnboardingKey.birthTimeCard), findsNothing);
      expect(
        find.byKey(OnboardingKey.birthTimePickerUnknownChip),
        findsNothing,
      );
      expect(find.byKey(OnboardingKey.birthTimePickerCard), findsOneWidget);
      expect(
        tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
        isNull,
      );
      expect(onboardingBloc.state.birthTime, isNull);
      await tester.tap(find.byKey(OnboardingKey.birthTimePickerAmOption));
      await tester.pumpAndSettle();
      expect(
        onboardingBloc.state.birthTime,
        const TimeOfDay(hour: 4, minute: 0),
      );
      expect(
        tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
        isNotNull,
      );
      if (const bool.fromEnvironment('CAPTURE_TIME_UI')) {
        await tester.pumpAndSettle();
        final viewport = MediaQuery.sizeOf(
          tester.element(find.byKey(OnboardingKey.birthTimePickerCard)),
        );
        final timestamp = DateTime.now()
            .toUtc()
            .toIso8601String()
            .substring(0, 19)
            .replaceAll('-', '')
            .replaceAll(':', '')
            .replaceAll('T', '-');
        await binding.takeScreenshot(
          'onboarding-birth-time--after-period-selected--${viewport.width.round()}x${viewport.height.round()}--en--western--$timestamp',
        );
      }

      await _continue(tester);
      expect(find.byKey(OnboardingKey.interestsCard), findsOneWidget);
      await tester.tap(find.byKey(OnboardingKey.interestOption('health')));
      await tester.pump();
      final submissionsBeforeLocalInterests =
          onboardingRepository.submissions.length;

      await _continue(tester);
      expect(
        onboardingRepository.submissions.length,
        submissionsBeforeLocalInterests,
      );
      expect(find.byKey(OnboardingKey.readingVoiceScrollView), findsOneWidget);

      final beginnerFriendly = find.byKey(
        OnboardingKey.readingVoiceOption('beginnerFriendly'),
      );
      expect(
        find.byKey(OnboardingKey.readingVoiceLock('digitalSoulmate')),
        findsOneWidget,
      );
      expect(
        find.byKey(OnboardingKey.readingVoiceLock('beginnerFriendly')),
        findsNothing,
      );
      expect(
        tester
            .widget<SizedBox>(
              find.byKey(
                OnboardingKey.readingVoiceSelectionIndicator(
                  'beginnerFriendly',
                ),
              ),
            )
            .child,
        isA<Center>(),
      );
      await tester.ensureVisible(beginnerFriendly);
      await tester.tap(beginnerFriendly);
      await tester.pump();
      await _continue(tester);
      expect(find.byKey(OnboardingKey.readingLengthList), findsOneWidget);
      await tester.drag(
        find.byKey(OnboardingKey.pageView),
        const Offset(350, 0),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(OnboardingKey.readingVoiceScrollView), findsOneWidget);
      await tester.drag(
        find.byKey(OnboardingKey.pageView),
        const Offset(-350, 0),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(OnboardingKey.readingVoiceScrollView), findsOneWidget);
      expect(find.byKey(OnboardingKey.readingLengthList), findsNothing);
      await _continue(tester);
      expect(find.byKey(OnboardingKey.readingLengthList), findsOneWidget);
      final proBadge = find.byKey(
        OnboardingKey.readingLengthProLabel('balanced'),
      );
      expect(tester.widget<Text>(proBadge).data, 'PRO');
      final paidCard = tester.getRect(
        find.byKey(OnboardingKey.readingLengthOption('balanced')),
      );
      expect(
        paidCard.right - tester.getRect(proBadge).right,
        closeTo(tester.element(proBadge).w(22), 1),
      );
      if (const bool.fromEnvironment('CAPTURE_READING_DEPTH_UI') &&
          plan == PaymentPlan.free) {
        final timestamp = DateTime.now()
            .toIso8601String()
            .substring(0, 19)
            .replaceAll('-', '')
            .replaceAll(':', '')
            .replaceAll('T', '-');
        await binding.takeScreenshot(
          'onboarding-reading-depth--brief-selected--iphone-17e--en--western--$timestamp',
        );
      }
      await tester.ensureVisible(
        find.byKey(OnboardingKey.readingLengthDescription('deep')),
      );
      final deepDescription = tester.widget<Text>(
        find.byKey(OnboardingKey.readingLengthDescription('deep')),
      );
      expect(deepDescription.maxLines, isNull);
      expect(deepDescription.overflow, isNot(TextOverflow.ellipsis));
      await tester.ensureVisible(
        find.byKey(OnboardingKey.readingLengthOption('brief')),
      );
      final preferencesSubmission = onboardingRepository.submissions.last;
      expect(
        preferencesSubmission.checkpoint,
        OnboardingCheckpoint.preferences,
      );
      expect(
        preferencesSubmission.selectedInterest,
        InterpretationDomain.health,
      );
      expect(
        preferencesSubmission.readingVoice,
        ReadingVoiceEnum.beginnerFriendly,
      );

      await tester.tap(find.byKey(OnboardingKey.readingLengthOption('brief')));
      await tester.pump();
      await _continue(tester);
      expect(find.byKey(OnboardingKey.consentCard), findsOneWidget);

      final consentCheckbox = find.byKey(OnboardingKey.consentCheckbox);
      await tester.ensureVisible(consentCheckbox);
      await tester.tap(consentCheckbox);
      await tester.pump();
      await _continue(tester);

      expect(
        onboardingRepository.submissions.map(
          (submission) => submission.checkpoint,
        ),
        [
          OnboardingCheckpoint.profile,
          OnboardingCheckpoint.birthDate,
          OnboardingCheckpoint.birthPlace,
          OnboardingCheckpoint.birthTimeKnowledge,
          OnboardingCheckpoint.birthTime,
          OnboardingCheckpoint.preferences,
          OnboardingCheckpoint.readingLength,
          OnboardingCheckpoint.consent,
        ],
      );
      expect(authBloc.state.isAuthenticated, isTrue);
      expect(find.byKey(AhaMomentKey.screen), findsNothing);
      expect(find.byKey(PaywallKey.continueWithFreeButton), findsNothing);
      expect(paywallExtra, isNull);
      expect(router.routeInformationProvider.value.uri.path, Routes.birthChart);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'reopened journal user enters only the birth time before Birth chart',
    (tester) async {
      UserEntity reopened({
        required OnboardingCheckpoint next,
        required BirthTimeKnowledge knowledge,
        int? birthHour,
        int? birthMinute,
      }) => _incompleteUser(
        nextRequiredCheckpoint: next,
        birthDate: DateTime(1996, 9, 14),
        birthCity: 'Hanoi',
        birthTimezone: 'Asia/Ho_Chi_Minh',
        birthLatitude: 21.0278,
        birthLongitude: 105.8342,
        birthTimeKnowledge: knowledge,
        birthHour: birthHour,
        birthMinute: birthMinute,
        interests: const [InterpretationDomain.health],
        readingVoice: ReadingVoiceEnum.practicalCoach,
        readingLength: ReadingDepthEnum.brief,
      ).copyWith(consentAccepted: true, accessMode: AccessMode.journal);

      final authBloc = _JourneyAuthBloc(
        sessionStore: _TrackingLocalAuthSessionStore(),
        initialUser: reopened(
          next: OnboardingCheckpoint.birthTimeKnowledge,
          knowledge: BirthTimeKnowledge.unknown,
        ),
      );
      final onboardingRepository = _ScriptedOnboardingRepository({
        OnboardingCheckpoint.birthTimeKnowledge:
            OnboardingSubmitResult.intermediate(
              reopened(
                next: OnboardingCheckpoint.birthTime,
                knowledge: BirthTimeKnowledge.known,
              ),
            ),
        OnboardingCheckpoint.birthTime: OnboardingSubmitResult.intermediate(
          reopened(
            next: OnboardingCheckpoint.consent,
            knowledge: BirthTimeKnowledge.known,
            birthHour: 16,
            birthMinute: 0,
          ),
        ),
        OnboardingCheckpoint.consent: OnboardingSubmitResult.finalSession(
          _completedUser(),
        ),
      });
      final onboardingBloc = OnboardingBloc(
        onboardingRepository,
        const NoopAnalyticsService(),
      );
      final router = GoRouter(
        navigatorKey: rootNavigatorKey,
        initialLocation: Routes.onboarding,
        refreshListenable: GoRouterRefreshStream(authBloc.stream),
        redirect: (_, state) =>
            authBloc.state.isAuthenticated &&
                state.uri.path == Routes.onboarding
            ? Routes.birthChart
            : null,
        routes: [
          GoRoute(
            path: Routes.onboarding,
            builder: (_, _) => MultiBlocProvider(
              providers: [
                BlocProvider<OnboardingBloc>.value(value: onboardingBloc),
                BlocProvider<AddressSearchBloc>(
                  create: (_) =>
                      AddressSearchBloc(const _FakeBirthPlaceRepository([])),
                ),
              ],
              child: OnboardingScreen(locationManager: FakeLocationManager()),
            ),
          ),
          GoRoute(
            path: Routes.birthChart,
            builder: (_, _) => const Scaffold(body: SizedBox.shrink()),
          ),
        ],
      );
      addTearDown(() async {
        router.dispose();
        await onboardingBloc.close();
        await authBloc.close();
      });

      await tester.pumpWidget(
        _routerHarness(authBloc: authBloc, router: router),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(OnboardingKey.carousel), findsNothing);
      expect(find.byKey(OnboardingKey.birthTimePickerCard), findsOneWidget);
      expect(
        find.byKey(OnboardingKey.birthTimePickerUnknownChip),
        findsNothing,
      );

      await tester.tap(find.byKey(OnboardingKey.birthTimePickerPmOption));
      await tester.pumpAndSettle();
      await _continue(tester);

      expect(
        onboardingRepository.submissions.map(
          (submission) => submission.checkpoint,
        ),
        [
          OnboardingCheckpoint.birthTimeKnowledge,
          OnboardingCheckpoint.birthTime,
          OnboardingCheckpoint.consent,
        ],
      );
      expect(find.byKey(OnboardingKey.consentCard), findsNothing);
      expect(authBloc.state.isAuthenticated, isTrue);
      expect(router.routeInformationProvider.value.uri.path, Routes.birthChart);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _continue(WidgetTester tester) async {
  await tester.tap(find.byKey(OnboardingKey.continueButton));
  await tester.pump();
  await tester.pumpAndSettle();
}

Widget _routerHarness({required AuthBloc authBloc, required GoRouter router}) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<AppLanguageBloc>(
            create: (_) =>
                AppLanguageBloc(_NoopSecureStore())
                  ..add(const AppLanguageEvent.initialRequested()),
          ),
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
    );

UserEntity _incompleteUser({
  required OnboardingCheckpoint nextRequiredCheckpoint,
  String? name,
  DateTime? birthDate,
  String? birthCity,
  String? birthTimezone,
  double? birthLatitude,
  double? birthLongitude,
  BirthTimeKnowledge? birthTimeKnowledge,
  int? birthHour,
  int? birthMinute,
  List<InterpretationDomain>? interests,
  ReadingVoiceEnum? readingVoice,
  ReadingDepthEnum? readingLength,
}) {
  final isProfile = nextRequiredCheckpoint == OnboardingCheckpoint.profile;
  return UserEntity(
    id: 'user-1',
    isNewUser: false,
    hasCompletedOnboarding: false,
    language: 'en',
    name: name ?? (isProfile ? null : 'Linh'),
    gender: isProfile ? null : Gender.female,
    profileSubmittedAt: isProfile ? null : DateTime.utc(2026, 9, 14),
    birthDate: birthDate,
    birthCity: birthCity,
    birthTimezone: birthTimezone,
    birthLatitude: birthLatitude,
    birthLongitude: birthLongitude,
    birthTimeKnowledge: birthTimeKnowledge,
    birthHour: birthHour,
    birthMinute: birthMinute,
    interests: interests,
    readingVoice: readingVoice,
    readingLength: readingLength,
    nextRequiredCheckpoint: nextRequiredCheckpoint,
  );
}

UserEntity _completedUser() {
  return const UserEntity(
    id: 'user-1',
    isNewUser: false,
    hasCompletedOnboarding: true,
    language: 'en',
    name: 'Linh',
    consentAccepted: true,
  );
}

final class _FakeBirthPlaceRepository implements IBirthPlaceRepository {
  const _FakeBirthPlaceRepository(this.suggestions);

  final List<BirthPlaceEntity> suggestions;

  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) async =>
      query == 'Hanoi' ? suggestions : const [];
}

final class _ScriptedOnboardingRepository implements IOnboardingRepository {
  _ScriptedOnboardingRepository(
    Map<OnboardingCheckpoint, OnboardingSubmitResult> checkpointResults,
  ) : _checkpointResults = Map.of(checkpointResults);

  final Map<OnboardingCheckpoint, OnboardingSubmitResult> _checkpointResults;
  final submissions = <OnboardingCheckpointSubmission>[];

  @override
  Future<OnboardingSubmitResult> submit(
    OnboardingCheckpointSubmission submission,
  ) async {
    submissions.add(submission);
    final result = _checkpointResults.remove(submission.checkpoint);
    if (result == null) {
      throw StateError('Unexpected checkpoint: ${submission.checkpoint}');
    }
    return result;
  }
}

final class _JourneyAuthBloc extends AuthBloc {
  _JourneyAuthBloc({
    required LocalAuthSessionStore sessionStore,
    UserEntity? initialUser,
    bool isColdStartSession = false,
  }) : super(
         _UnusedAuthRepository(),
         sessionStore,
         _UnusedUserRepository(),
         _UnusedPaymentRepository(),
       ) {
    if (initialUser != null) {
      emit(
        AuthState.onboardingRequired(
          initialUser,
          isColdStartSession: isColdStartSession,
        ),
      );
    }
  }
}

final class _TrackingLocalAuthSessionStore extends LocalAuthSessionStore {
  _TrackingLocalAuthSessionStore() : super(_NoopSecureStore());
}

final class _NoopSecureStore implements SecureStore {
  @override
  Future<void> delete(String key) async {}

  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {}
}

final class _UnusedAuthRepository implements IAuthRepository {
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

  @override
  Future<void> logout() => throw UnimplementedError();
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

final class _UnusedPaymentRepository implements IPaymentRepository {
  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() =>
      throw UnimplementedError();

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

final class _JourneyIapService implements IIapService {
  @override
  Future<List<IapProduct>> queryProducts() async => const [
    IapProduct(
      productId: StoreProductId.monthly,
      title: 'Monthly',
      priceDisplay: r'$7.99',
      rawPrice: 7.99,
      currencyCode: 'USD',
    ),
    IapProduct(
      productId: StoreProductId.annual,
      title: 'Yearly',
      priceDisplay: r'$79.99',
      rawPrice: 79.99,
      currencyCode: 'USD',
    ),
  ];

  @override
  Stream<IapPurchase> get purchaseUpdates => const Stream.empty();

  @override
  Future<void> buy(IapProduct product) => throw UnimplementedError();

  @override
  Future<void> changeSubscription(IapProduct product) =>
      throw UnimplementedError();

  @override
  Future<void> completePurchase(IapPurchase purchase) =>
      throw UnimplementedError();

  @override
  Future<List<IapPurchase>> restorePurchases() => throw UnimplementedError();
}
