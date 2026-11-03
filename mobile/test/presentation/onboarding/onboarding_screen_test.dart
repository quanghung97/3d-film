import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'dart:async';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'dart:io';
import 'package:flutter/services.dart' show FontLoader;
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/common/widgets/keys/app_loading_key.dart';
import 'package:astara/common/widgets/keys/app_segmented_progress_key.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/constants/app_error_code_constants.dart';
import 'package:astara/core/constants/app_constants.dart';
import 'package:astara/core/network/api_exception.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/auth/entities/social_auth_provider.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/auth/i_auth_repository.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/onboarding/entities/birth_place_entity.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:astara/domain/onboarding/i_birth_place_repository.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint_submission.dart';
import 'package:astara/domain/onboarding/entities/onboarding_signature.dart';
import 'package:astara/domain/onboarding/entities/onboarding_submit_result.dart';
import 'package:astara/domain/onboarding/i_onboarding_repository.dart';
import 'package:astara/domain/user/i_user_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/domain/location/i_location_manager.dart';
import 'package:astara/domain/location/entities/location_permission_state.dart';
import '../../support/conversation_location_test_doubles.dart';
import '../../visual/ui_evidence_capture.dart';
import 'package:astara/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:astara/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:astara/presentation/onboarding/interests/onboarding_reading_depth_options.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';
import 'package:astara/presentation/onboarding/onboarding_screen.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/onboarding/profile/onboarding_profile.dart';
import 'package:astara/domain/paywall/entities/paywall_result.dart';
import 'package:astara/presentation/paywall/keys/paywall_key.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/presentation/aha_moment/aha_moment_screen.dart';
import 'package:astara/presentation/aha_moment/keys/aha_moment_key.dart';

void main() => onboardingScreenTests();

void onboardingScreenTests({bool locationJourneyOnly = false}) {
  late BlocObserver originalBlocObserver;
  setUpAll(() async {
    await loadUiEvidenceFonts();
    if (const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) {
      final systemFont = File('/System/Library/Fonts/SFNS.ttf');
      if (systemFont.existsSync()) {
        await (FontLoader('CupertinoSystemText')..addFont(
              systemFont.readAsBytes().then(
                (bytes) => bytes.buffer.asByteData(),
              ),
            ))
            .load();
      }
    }
  });

  setUp(() {
    originalBlocObserver = Bloc.observer;
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(390, 844);
    addTearDown(() {
      Bloc.observer = originalBlocObserver;
      view.reset();
    });
  });

  testWidgets('shows the carousel before the first onboarding step', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.byKey(OnboardingKey.carousel), findsOneWidget);
    expect(find.byKey(OnboardingKey.carouselArtwork(0)), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.carouselTitle(0))).data,
      'Meet The Priest',
    );
    expect(
      tester
          .widget<Text>(find.byKey(OnboardingKey.carouselDescription(0)))
          .data,
      "The Priest delivers ancient insights in an approachable voice. You don't need to know about astrology or Vedic to fully understand the messages.",
    );
    expect(find.byKey(OnboardingKey.carouselSkipButton), findsOneWidget);
    expect(
      tester
          .widget<InkWell>(find.byKey(OnboardingKey.carouselContinueButton))
          .onTap,
      isNotNull,
    );
    expect(find.byKey(OnboardingKey.nameField), findsNothing);
  });

  for (final permission in [
    LocationPermissionState.whileInUse,
    LocationPermissionState.always,
  ]) {
    for (final skip in [true, false]) {
      testWidgets(
        'already granted $permission bypasses location gate on skip=$skip',
        (tester) async {
          final location = FakeLocationManager()
            ..checkedPermission = permission;
          await tester.pumpWidget(_harness(locationManager: location));
          await tester.pumpAndSettle();
          if (skip) {
            await tester.tap(find.byKey(OnboardingKey.carouselSkipButton));
          } else {
            for (var index = 0; index < 4; index++) {
              await tester.tap(
                find.byKey(OnboardingKey.carouselContinueButton),
              );
              await tester.pumpAndSettle();
            }
          }
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(OnboardingKey.languageContinue));
          await tester.pumpAndSettle();
          expect(find.byKey(OnboardingKey.locationPermission), findsNothing);
          expect(find.byKey(OnboardingKey.nameField), findsOneWidget);
          expect(location.ensurePermissionCalls, 0);
        },
      );
    }
  }

  testWidgets('shows location permission after the final carousel slide', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    const titles = [
      'Meet The Priest',
      'Find Your True Birth Time',
      'See How Your Fate Aligns',
      'Time It With the Stars',
    ];
    for (var index = 0; index < titles.length; index++) {
      expect(find.byKey(OnboardingKey.carousel), findsOneWidget);
      expect(find.byKey(OnboardingKey.nameField), findsNothing);
      expect(
        tester
            .widget<Text>(find.byKey(OnboardingKey.carouselTitle(index)))
            .data,
        titles[index],
      );
      expect(find.byKey(OnboardingKey.carouselArtwork(index)), findsOneWidget);
      expect(
        tester
            .widget<InkWell>(find.byKey(OnboardingKey.carouselContinueButton))
            .onTap,
        isNotNull,
      );
      await tester.tap(find.byKey(OnboardingKey.carouselContinueButton));
      await tester.pumpAndSettle();
    }

    expect(find.byKey(OnboardingKey.carousel), findsNothing);
    expect(find.byKey(OnboardingKey.carouselContinueButton), findsNothing);
    expect(find.byKey(OnboardingKey.languageScreen), findsOneWidget);
    await tester.tap(find.byKey(OnboardingKey.languageContinue));
    await tester.pumpAndSettle();
    expect(find.byKey(OnboardingKey.locationPermission), findsOneWidget);
    expect(find.byKey(OnboardingKey.nameField), findsNothing);
    await tester.tap(find.byKey(OnboardingKey.locationSkip));
    await tester.pumpAndSettle();
    expect(find.byKey(OnboardingKey.nameField), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.title)).data,
      'Tell us about yourself',
    );
  });

  testWidgets('skipping the carousel offers location before Profile', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(OnboardingKey.carouselSkipButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(OnboardingKey.languageContinue));
    await tester.pumpAndSettle();

    expect(find.byKey(OnboardingKey.carousel), findsNothing);
    expect(find.byKey(OnboardingKey.locationPermission), findsOneWidget);
    expect(find.byKey(OnboardingKey.nameField), findsNothing);
    await tester.tap(find.byKey(OnboardingKey.locationSkip));
    await tester.pumpAndSettle();
    expect(find.byKey(OnboardingKey.nameField), findsOneWidget);
  });

  testWidgets(
    'location permission is requested only on Allow and grants advance',
    (tester) async {
      final location = FakeLocationManager();
      await tester.pumpWidget(_harness(locationManager: location));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(OnboardingKey.carouselSkipButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(OnboardingKey.languageContinue));
      await tester.pumpAndSettle();
      expect(location.ensurePermissionCalls, 0);
      await tester.tap(find.byKey(OnboardingKey.locationAllow));
      await tester.pumpAndSettle();
      expect(location.ensurePermissionCalls, 1);
      expect(find.byKey(OnboardingKey.nameField), findsOneWidget);
      expect(find.byKey(OnboardingKey.locationSettingsDialog), findsNothing);
    },
  );

  for (final permission in [
    LocationPermissionState.deniedForever,
    LocationPermissionState.unableToDetermine,
  ]) {
    testWidgets(
      'location $permission offers ornamental Settings and rechecks on return',
      (tester) async {
        final location = FakeLocationManager(null, permission);
        await tester.pumpWidget(_harness(locationManager: location));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(OnboardingKey.carouselSkipButton));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(OnboardingKey.languageContinue));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(OnboardingKey.locationAllow));
        await tester.pumpAndSettle();
        expect(
          find.byKey(OnboardingKey.locationSettingsDialog),
          findsOneWidget,
        );
        expect(location.openSettingsCalls, 0);
        await tester.runAsync(
          () => precacheImage(
            Assets.images.ornamentalDialogBackground.provider(),
            tester.element(find.byKey(OnboardingKey.locationSettingsDialog)),
          ),
        );
        await tester.pump();
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            OnboardingKey.captureBoundary,
            screen: 'onboarding-location',
            state: 'settings-$permission',
            locale: 'en',
            theme: 'western',
          ),
        );
        await tester.tap(find.byKey(OnboardingKey.locationSettingsOpen));
        await tester.pumpAndSettle();
        expect(location.openSettingsCalls, 1);
        location.permission = LocationPermissionState.whileInUse;
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(find.byKey(OnboardingKey.nameField), findsOneWidget);
      },
    );
  }

  testWidgets(
    'ordinary location denial stays skippable without forcing Settings',
    (tester) async {
      final location = FakeLocationManager(
        null,
        LocationPermissionState.denied,
      );
      await tester.pumpWidget(_harness(locationManager: location));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(OnboardingKey.carouselSkipButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(OnboardingKey.languageContinue));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(OnboardingKey.locationAllow));
      await tester.pumpAndSettle();
      expect(find.byKey(OnboardingKey.locationSettingsDialog), findsNothing);
      expect(find.byKey(OnboardingKey.locationPermission), findsOneWidget);
      await tester.tap(find.byKey(OnboardingKey.locationSkip));
      await tester.pumpAndSettle();
      expect(find.byKey(OnboardingKey.nameField), findsOneWidget);
      expect(location.openSettingsCalls, 0);
    },
  );

  testWidgets(
    'duplicate Allow and stale permission completion do not advance twice',
    (tester) async {
      final pending = Completer<LocationPermissionState>();
      final location = FakeLocationManager()..pendingPermission = pending;
      await tester.pumpWidget(_harness(locationManager: location));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(OnboardingKey.carouselSkipButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(OnboardingKey.languageContinue));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(OnboardingKey.locationAllow));
      await tester.pump();
      await tester.tap(find.byKey(OnboardingKey.locationAllow));
      await tester.pump();
      expect(location.ensurePermissionCalls, 1);
      await tester.tap(find.byKey(OnboardingKey.locationSkip));
      await tester.pumpAndSettle();
      pending.complete(LocationPermissionState.deniedForever);
      await tester.pumpAndSettle();
      expect(find.byKey(OnboardingKey.nameField), findsOneWidget);
      expect(find.byKey(OnboardingKey.locationSettingsDialog), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  for (final (size, locale, scale) in [
    (const Size(390, 844), const Locale('en'), 1.0),
    (const Size(320, 700), const Locale('vi'), 1.3),
    (const Size(844, 390), const Locale('en'), 1.0),
    (const Size(768, 1024), const Locale('vi'), 1.0),
  ]) {
    testWidgets(
      'location layout fits $size ${locale.languageCode} text $scale',
      (tester) async {
        tester.view
          ..padding = const FakeViewPadding(top: 44, bottom: 34)
          ..viewPadding = const FakeViewPadding(top: 44, bottom: 34);
        final location = FakeLocationManager();
        await tester.pumpWidget(
          _harness(
            locationManager: location,
            locale: locale,
            textScaler: TextScaler.linear(scale),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(OnboardingKey.carouselSkipButton));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(OnboardingKey.languageContinue));
        await tester.pumpAndSettle();
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        expect(
          tester.getTopLeft(find.byKey(OnboardingKey.locationTitle)).dy,
          greaterThanOrEqualTo(44),
        );
        expect(
          tester.getBottomLeft(find.byKey(OnboardingKey.locationSkip)).dy,
          lessThanOrEqualTo(size.height - 34),
        );
        await tester.runAsync(() async {
          final root = tester.element(
            find.byKey(OnboardingKey.locationPermission),
          );
          for (final image in [
            Assets.images.onboardingLocationBackground.provider(),
            Assets.images.onboardingLocationIllustration.provider(),
          ]) {
            await precacheImage(image, root);
          }
        });
        await tester.pump();
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            OnboardingKey.captureBoundary,
            screen: 'onboarding-location',
            state: 'permission-text${scale}x',
            locale: locale.languageCode,
            theme: 'western',
          ),
        );
        expect(location.ensurePermissionCalls, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }

  if (locationJourneyOnly) return;

  testWidgets(
    'renders the completed prefix and first incomplete checkpoint only',
    (tester) async {
      const user = UserEntity(
        id: 'resumed-user',
        isNewUser: false,
        hasCompletedOnboarding: false,
        language: 'en',
        name: 'Linh',
        gender: Gender.female,
      );
      final resumedUser = user.copyWith(
        profileSubmittedAt: DateTime.utc(2026, 9, 14),
      );
      final authBloc = _TestAuthBloc(
        initialState: AuthState.onboardingRequired(resumedUser),
      );
      addTearDown(authBloc.close);

      await tester.pumpWidget(_harness(authBloc: authBloc));
      await tester.pumpAndSettle();

      final pageView = tester.widget<PageView>(
        find.byKey(OnboardingKey.pageView),
      );
      expect(
        (pageView.childrenDelegate as SliverChildListDelegate)
            .estimatedChildCount,
        2,
      );
      // The controller must open directly on the resume page instead of
      // starting at page 0 and animating through the completed pages.
      expect((pageView.controller as PageController).initialPage, 1);
      expect(find.byKey(OnboardingKey.birthDateCard), findsOneWidget);
      expect(find.byKey(OnboardingKey.addressCard), findsNothing);
      expect(find.byKey(OnboardingKey.birthTimeCard), findsNothing);
      expect(find.byKey(OnboardingKey.interestsCard), findsNothing);
      expect(find.byKey(OnboardingKey.readingLengthList), findsNothing);
      expect(find.byKey(OnboardingKey.consentCard), findsNothing);
    },
  );

  testWidgets(
    'resumes at the backend-required checkpoint over locally filled defaults',
    (tester) async {
      final user = UserEntity(
        id: 'resumed-user',
        isNewUser: false,
        hasCompletedOnboarding: false,
        language: 'en',
        name: 'Linh',
        gender: Gender.female,
        profileSubmittedAt: DateTime.utc(2026, 9, 14),
        birthDate: DateTime.utc(1996, 7, 17),
        birthCity: 'Hanoi',
        birthTimezone: 'Asia/Ho_Chi_Minh',
        birthTimeKnowledge: BirthTimeKnowledge.unknown,
        interests: const [InterpretationDomain.health],
        readingVoice: ReadingVoiceEnum.practicalCoach,
        // This may be an app default even though the server has not persisted
        // its reading-length checkpoint yet.
        readingLength: ReadingDepthEnum.brief,
        nextRequiredCheckpoint: OnboardingCheckpoint.readingLength,
      );
      final authBloc = _TestAuthBloc(
        initialState: AuthState.onboardingRequired(user),
      );
      addTearDown(authBloc.close);

      await tester.pumpWidget(_harness(authBloc: authBloc));
      await tester.pumpAndSettle();

      expect(find.byKey(OnboardingKey.readingLengthList), findsOneWidget);
      expect(find.byKey(OnboardingKey.consentCard), findsNothing);
    },
  );

  testWidgets('deactivates later segments after the first missing step', (
    tester,
  ) async {
    final user = UserEntity(
      id: 'resumed-user',
      isNewUser: false,
      hasCompletedOnboarding: false,
      language: 'en',
      name: 'Linh',
      gender: Gender.female,
      profileSubmittedAt: DateTime.utc(2026, 9, 14),
      birthCity: 'Hanoi',
      birthTimezone: 'Asia/Ho_Chi_Minh',
      birthTimeKnowledge: BirthTimeKnowledge.unknown,
      // These values exist in a stale local snapshot but must not light later
      // segments after the missing birth date.
      interests: const [InterpretationDomain.health],
      readingVoice: ReadingVoiceEnum.practicalCoach,
      readingLength: ReadingDepthEnum.brief,
    );
    final authBloc = _TestAuthBloc(
      initialState: AuthState.onboardingRequired(user),
    );
    addTearDown(authBloc.close);

    await tester.pumpWidget(_harness(authBloc: authBloc));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<GestureDetector>(
            find.byKey(AppSegmentedProgressKey.segment(5)),
          )
          .onTap,
      isNull,
    );
    expect(
      tester
          .element(find.byKey(OnboardingKey.screen))
          .read<OnboardingBloc>()
          .state
          .currentPage,
      AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingBirthDatePhysicalPage,
      ),
    );
  });

  testWidgets(
    'does not render onboarding while an incomplete Profile is logging out',
    (tester) async {
      final logoutRepository = _LogoutTrackingAuthRepository();
      final authBloc = _LogoutTrackingAuthBloc(
        logoutRepository: logoutRepository,
        initialState: const AuthState.onboardingRequired(
          UserEntity(
            id: 'invalid-user',
            isNewUser: false,
            hasCompletedOnboarding: false,
            language: 'en',
          ),
          isColdStartSession: true,
        ),
      );
      addTearDown(authBloc.close);

      await tester.pumpWidget(_harness(authBloc: authBloc));
      await tester.pumpAndSettle();

      expect(find.byKey(OnboardingKey.carousel), findsNothing);
      expect(find.byKey(OnboardingKey.pageView), findsNothing);
      expect(authBloc.logoutCalls, 0);
      // The app reset this session; the user never asked to sign out, so the
      // reason is one that announces nothing.
      expect(
        authBloc.state,
        const AuthState.unauthenticated(
          reason: AppErrorCodeConstants.onboardingResetReason,
        ),
      );
    },
  );

  testWidgets('keeps an incomplete Profile when onboarding follows a login', (
    tester,
  ) async {
    final logoutRepository = _LogoutTrackingAuthRepository();
    final authBloc = _LogoutTrackingAuthBloc(
      logoutRepository: logoutRepository,
      initialState: const AuthState.onboardingRequired(
        UserEntity(
          id: 'logged-in-user',
          isNewUser: true,
          hasCompletedOnboarding: false,
          language: 'en',
        ),
      ),
    );
    addTearDown(authBloc.close);

    await tester.pumpWidget(_harness(authBloc: authBloc));
    await tester.pumpAndSettle();

    expect(find.byKey(OnboardingKey.carousel), findsOneWidget);
    expect(find.byKey(OnboardingKey.pageView), findsNothing);

    await _skipCarousel(tester);

    expect(find.byKey(OnboardingKey.pageView), findsOneWidget);
    expect(find.byKey(OnboardingKey.profileCard), findsOneWidget);
    expect(logoutRepository.logoutCalls, 0);
    expect(authBloc.state, isA<AuthOnboardingRequired>());
  });

  testWidgets(
    'shows the carousel when an account without a Profile logs in again',
    (tester) async {
      final authBloc = _TestAuthBloc(
        initialState: const AuthState.onboardingRequired(
          UserEntity(
            id: 'returning-user',
            isNewUser: false,
            hasCompletedOnboarding: false,
            language: 'en',
          ),
        ),
      );
      addTearDown(authBloc.close);

      await tester.pumpWidget(_harness(authBloc: authBloc));
      await tester.pumpAndSettle();

      expect(find.byKey(OnboardingKey.carousel), findsOneWidget);
      expect(find.byKey(OnboardingKey.pageView), findsNothing);
    },
  );

  testWidgets('name and any gender enable Continue without orientation', (
    tester,
  ) async {
    final repository = _FakeOnboardingRepository();
    final bloc = _newOnboardingBloc(repository);
    addTearDown(bloc.close);
    await tester.pumpWidget(_harness(onboardingBloc: bloc));
    await tester.pumpAndSettle();
    await _skipCarousel(tester);

    await tester.enterText(find.byKey(OnboardingKey.nameField), 'Linh');
    await tester.pump();
    expect(
      tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
      isNull,
    );
    for (final gender in Gender.values) {
      final option = find.byKey(OnboardingKey.genderOption(gender.optionKey));
      await tester.tap(option);
      await tester.pump();
      expect(bloc.state.gender, gender);
      expect(
        tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
        isNotNull,
      );
      await tester.tap(option);
      await tester.pump();
      expect(bloc.state.gender, isNull);
      expect(
        tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
        isNull,
      );
    }
    await tester.tap(find.byKey(OnboardingKey.genderOption('other')));
    await tester.enterText(find.byKey(OnboardingKey.nameField), '   ');
    await tester.pump();
    expect(
      tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile card no longer reserves the removed section height', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();
    await _skipCarousel(tester);
    expect(
      tester.getSize(find.byKey(OnboardingKey.profileCard)).height,
      lessThan(400),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders and updates all retained gender choices', (
    tester,
  ) async {
    final bloc = _newOnboardingBloc(_FakeOnboardingRepository());
    addTearDown(bloc.close);
    await tester.pumpWidget(_harness(onboardingBloc: bloc));
    await tester.pumpAndSettle();
    await _skipCarousel(tester);

    for (final gender in Gender.values) {
      final option = find.byKey(OnboardingKey.genderOption(gender.optionKey));
      expect(option, findsOneWidget);
      await tester.tap(option);
      await tester.pump();
      expect(bloc.state.gender, gender);
      expect(
        tester
            .getSemantics(
              find.byKey(OnboardingKey.genderOptionSemantics(gender.optionKey)),
            )
            .flagsCollection
            .isSelected,
        Tristate.isTrue,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('does not reset selected profile options when remounted', (
    tester,
  ) async {
    final onboardingBloc = _newOnboardingBloc(_FakeOnboardingRepository());
    addTearDown(onboardingBloc.close);
    await tester.pumpWidget(_harness(onboardingBloc: onboardingBloc));
    await tester.pumpAndSettle();
    await _skipCarousel(tester);

    await tester.enterText(find.byKey(OnboardingKey.nameField), 'Linh');
    await tester.tap(
      find.byKey(OnboardingKey.genderOption('prefer_not_to_say')),
    );
    await tester.pump();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pumpWidget(_harness(onboardingBloc: onboardingBloc));
    await tester.pumpAndSettle();
    await _skipCarousel(tester);

    expect(
      tester
          .widget<TextField>(find.byKey(OnboardingKey.nameField))
          .controller
          ?.text,
      'Linh',
    );
    expect(
      tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
      isNotNull,
    );
    expect(onboardingBloc.state.gender, Gender.preferNotToSay);
    expect(
      tester
          .getSemantics(
            find.byKey(
              OnboardingKey.genderOptionSemantics('prefer_not_to_say'),
            ),
          )
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
  });

  testWidgets('keeps the form usable on a short phone viewport', (
    tester,
  ) async {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(320, 700);

    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();
    await _skipCarousel(tester);

    expect(find.byKey(OnboardingKey.screen), findsOneWidget);
    expect(find.byKey(OnboardingKey.continueButton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('continues from the profile step to the birthdate step', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();
    await _skipCarousel(tester);

    await _fillValidProfile(tester);
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.title)).data,
      'When were you born?',
    );
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.stepLabel)).data,
      'Step 2 of ${AppConstants.onboardingTotalSteps}',
    );
    expect(find.byKey(OnboardingKey.birthDateCard), findsOneWidget);
    expect(find.byKey(OnboardingKey.birthDateDatePicker), findsOneWidget);
    expect(
      tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
      isNotNull,
    );
    expect(
      tester
          .element(find.byKey(OnboardingKey.screen))
          .read<OnboardingBloc>()
          .state
          .birthDate,
      AppConstants.onboardingDefaultBirthDate,
    );
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.birthDateDayValue)).data,
      '16',
    );
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.birthDateMonthValue)).data,
      'July',
    );
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.birthDateYearValue)).data,
      '1996',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('saves the selected birthdate from the step two wheel', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();
    await _skipCarousel(tester);

    await _fillValidProfile(tester);
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();
    await tester.fling(
      find.byKey(OnboardingKey.birthDateDayWheel),
      const Offset(0, -60),
      1000,
    );
    await tester.pumpAndSettle();

    final selectedBirthDate = tester
        .element(find.byKey(OnboardingKey.screen))
        .read<OnboardingBloc>()
        .state
        .birthDate;
    expect(selectedBirthDate?.day, greaterThan(16));
    expect(tester.takeException(), isNull);
  });

  testWidgets('continues to address and saves a selected search result', (
    tester,
  ) async {
    const place = BirthPlaceEntity(
      placeId: 99,
      displayName: 'Ho Chi Minh, Vietnam',
      latitude: 10.8231,
      longitude: 106.6297,
      city: 'Ho Chi Minh City',
      country: 'Vietnam',
    );
    await tester.pumpWidget(
      _harness(repository: _FakeBirthPlaceRepository(place)),
    );
    await tester.pumpAndSettle();
    await _skipCarousel(tester);

    await _fillValidProfile(tester);
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();
    await tester.fling(
      find.byKey(OnboardingKey.birthDateDayWheel),
      const Offset(0, -60),
      1000,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.title)).data,
      'Where were you born?',
    );
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.stepLabel)).data,
      'Step 3 of ${AppConstants.onboardingTotalSteps}',
    );
    expect(find.byKey(OnboardingKey.addressCard), findsOneWidget);
    expect(
      tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
      isNull,
    );

    await tester.enterText(find.byKey(OnboardingKey.addressSearchField), 'Var');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(OnboardingKey.addressResult(place.placeId)));
    await tester.pump();

    expect(
      tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
      isNotNull,
    );

    expect(
      tester
          .element(find.byKey(OnboardingKey.screen))
          .read<OnboardingBloc>()
          .state
          .birthPlace,
      place,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('continues to the exact birth time step and saves its choice', (
    tester,
  ) async {
    const place = BirthPlaceEntity(
      placeId: 99,
      displayName: 'Ho Chi Minh, Vietnam',
      latitude: 10.8231,
      longitude: 106.6297,
      city: 'Ho Chi Minh City',
      country: 'Vietnam',
    );
    await tester.pumpWidget(
      _harness(repository: _FakeBirthPlaceRepository(place)),
    );
    await tester.pumpAndSettle();
    await _skipCarousel(tester);

    await _fillValidProfile(tester);
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();
    await tester.fling(
      find.byKey(OnboardingKey.birthDateDayWheel),
      const Offset(0, -60),
      1000,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(OnboardingKey.addressSearchField), 'Var');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(OnboardingKey.addressResult(place.placeId)));
    await tester.pump();
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.title)).data,
      'Do you know your exact birth time?',
    );
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.stepLabel)).data,
      'Step 4 of ${AppConstants.onboardingTotalSteps}',
    );
    expect(find.byKey(OnboardingKey.birthTimeCard), findsOneWidget);
    expect(
      tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
      isNotNull,
    );

    await tester.tap(find.byKey(OnboardingKey.birthTimeNoOption));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(OnboardingKey.unknownTimeAgree));
    await tester.pumpAndSettle();

    expect(find.byKey(OnboardingKey.interestsCard), findsOneWidget);
    expect(find.byKey(OnboardingKey.birthTimeCard), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens step five with its displayed time already saved', (
    tester,
  ) async {
    const place = BirthPlaceEntity(
      placeId: 99,
      displayName: 'Ho Chi Minh, Vietnam',
      latitude: 10.8231,
      longitude: 106.6297,
      city: 'Ho Chi Minh City',
      country: 'Vietnam',
    );
    await tester.pumpWidget(
      _harness(repository: _FakeBirthPlaceRepository(place)),
    );
    await tester.pumpAndSettle();
    await _skipCarousel(tester);

    await _fillValidProfile(tester);
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(OnboardingKey.addressSearchField), 'Var');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(OnboardingKey.addressResult(place.placeId)));
    await tester.pump();
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.title)).data,
      'What time were you born?',
    );
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.stepLabel)).data,
      'Step 5 of ${AppConstants.onboardingTotalSteps}',
    );
    expect(find.byKey(OnboardingKey.birthTimePickerCard), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(OnboardingKey.birthTimePickerHourValue))
          .data,
      '16',
    );
    expect(
      tester
          .widget<Text>(find.byKey(OnboardingKey.birthTimePickerMinuteValue))
          .data,
      '00',
    );
    final onboardingState = tester
        .element(find.byKey(OnboardingKey.screen))
        .read<OnboardingBloc>()
        .state;
    expect(onboardingState.birthTime, const TimeOfDay(hour: 16, minute: 0));
    expect(find.byKey(OnboardingKey.birthTimePickerAmOption), findsNothing);
    expect(find.byKey(OnboardingKey.birthTimePickerPmOption), findsNothing);
    await tester.drag(
      find.byKey(OnboardingKey.birthTimePickerHourWheel),
      const Offset(0, -36),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .element(find.byKey(OnboardingKey.screen))
          .read<OnboardingBloc>()
          .state
          .birthTime,
      const TimeOfDay(hour: 17, minute: 0),
    );
    expect(
      tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
      isNotNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'advances from unknown birth time to interests and swipes back to step four',
    (tester) async {
      const place = BirthPlaceEntity(
        placeId: 99,
        displayName: 'Ho Chi Minh, Vietnam',
        latitude: 10.8231,
        longitude: 106.6297,
        city: 'Ho Chi Minh City',
        country: 'Vietnam',
      );
      await tester.pumpWidget(
        _harness(repository: _FakeBirthPlaceRepository(place)),
      );
      await tester.pumpAndSettle();
      await _skipCarousel(tester);

      await _fillValidProfile(tester);
      await tester.tap(find.byKey(OnboardingKey.continueButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(OnboardingKey.continueButton));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(OnboardingKey.addressSearchField),
        'Var',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(OnboardingKey.addressResult(place.placeId)));
      await tester.pump();
      await tester.tap(find.byKey(OnboardingKey.continueButton));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(OnboardingKey.birthTimeNoOption));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(OnboardingKey.unknownTimeAgree));
      await tester.pumpAndSettle();
      expect(find.byKey(OnboardingKey.birthTimePickerCard), findsNothing);
      expect(find.byKey(OnboardingKey.interestsCard), findsOneWidget);
      expect(find.byKey(OnboardingKey.birthTimePickerCard), findsNothing);

      await tester.drag(
        find.byKey(OnboardingKey.pageView),
        const Offset(350, 0),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(OnboardingKey.birthTimeCard), findsOneWidget);
      expect(find.byKey(OnboardingKey.birthTimePickerCard), findsNothing);
      expect(
        tester
            .element(find.byKey(OnboardingKey.screen))
            .read<OnboardingBloc>()
            .state
            .currentPage,
        AppConstants.onboardingPageIndexForPhysicalPage(
          AppConstants.onboardingBirthTimePhysicalPage,
        ),
      );
    },
  );

  testWidgets('renders step six with one selected interest', (tester) async {
    await _openInterests(tester);

    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.title)).data,
      'What draws you most?',
    );
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.stepLabel)).data,
      'Step 6 of ${AppConstants.onboardingTotalSteps}',
    );
    expect(find.byKey(OnboardingKey.interestsCard), findsOneWidget);
    expect(find.byKey(OnboardingKey.interestsDescription), findsOneWidget);
    expect(find.byKey(OnboardingKey.interestsPrompt), findsOneWidget);
    expect(
      tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
      isNotNull,
    );

    for (final value in ['health', 'career', 'finance', 'spiritual', 'love']) {
      expect(find.byKey(OnboardingKey.interestOption(value)), findsOneWidget);
    }

    final spiritual = find.byKey(OnboardingKey.interestOption('spiritual'));
    final health = find.byKey(OnboardingKey.interestOption('health'));
    expect(
      tester.getSemantics(spiritual).flagsCollection.isSelected,
      Tristate.isTrue,
    );

    await tester.tap(health);
    await tester.pump();
    expect(
      tester.getSemantics(health).flagsCollection.isSelected,
      Tristate.isTrue,
    );

    expect(
      tester.getSemantics(spiritual).flagsCollection.isSelected,
      Tristate.isFalse,
    );
    expect(
      tester
          .element(find.byKey(OnboardingKey.screen))
          .read<OnboardingBloc>()
          .state
          .currentPage,
      AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingInterestsPhysicalPage,
      ),
    );

    expect(
      tester
          .element(find.byKey(OnboardingKey.screen))
          .read<OnboardingBloc>()
          .state
          .currentPage,
      AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingInterestsPhysicalPage,
      ),
    );
    expect(find.byKey(OnboardingKey.interestsCard), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'keeps an exact-time picker unknown choice local until Continue submits it',
    (tester) async {
      final authBloc = _TestAuthBloc()
        ..setState(
          AuthState.onboardingRequired(
            _initialCanonicalUser.copyWith(
              name: 'Linh',
              gender: Gender.female,
              profileSubmittedAt: DateTime.utc(2026, 9, 11),
              birthDate: DateTime.utc(1990),
              birthCity: 'Hanoi',
              birthTimezone: 'Asia/Ho_Chi_Minh',
              birthTimeKnowledge: BirthTimeKnowledge.known,
            ),
          ),
        );
      final onboardingRepository = _FakeOnboardingRepository();
      final onboardingBloc = _newOnboardingBloc(onboardingRepository);
      addTearDown(authBloc.close);
      addTearDown(onboardingBloc.close);
      await tester.pumpWidget(
        _harness(onboardingBloc: onboardingBloc, authBloc: authBloc),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(OnboardingKey.birthTimePickerCard), findsOneWidget);

      await tester.tap(find.byKey(OnboardingKey.birthTimePickerUnknownChip));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(OnboardingKey.unknownTimeAgree));
      await tester.pump();

      expect(onboardingRepository.submissions, isEmpty);
      expect(
        tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
        isNotNull,
      );

      await tester.tap(find.byKey(OnboardingKey.continueButton));
      await tester.pumpAndSettle();

      final submission = onboardingRepository.submissions.single;
      expect(submission.checkpoint, OnboardingCheckpoint.birthTimeKnowledge);
      expect(submission.birthTimeKnowledge, BirthTimeKnowledge.unknown);
      expect(find.byKey(OnboardingKey.interestsCard), findsOneWidget);

      await tester.drag(
        find.byKey(OnboardingKey.pageView),
        const Offset(350, 0),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(OnboardingKey.birthTimePickerCard), findsOneWidget);
      expect(find.byKey(OnboardingKey.birthTimeCard), findsNothing);
    },
  );

  testWidgets(
    'fans one canonical intermediate result to onboarding state and AuthBloc',
    (tester) async {
      final onboardingRepository = _DeferredOnboardingRepository();
      final onboardingBloc = _newOnboardingBloc(onboardingRepository);
      final authBloc = _TestAuthBloc();
      addTearDown(authBloc.close);
      addTearDown(onboardingBloc.close);
      await tester.pumpWidget(
        _harness(onboardingBloc: onboardingBloc, authBloc: authBloc),
      );
      await tester.pumpAndSettle();
      await _skipCarousel(tester);

      await _fillValidProfile(tester);
      await tester.tap(find.byKey(OnboardingKey.continueButton));
      await tester.pump();

      final canonical = _initialCanonicalUser.copyWith(
        name: 'Canonical Linh',
        birthCity: 'Hanoi',
        birthTimezone: 'Asia/Ho_Chi_Minh',
        birthLatitude: 21.0285,
        birthLongitude: 105.8048,
        interests: const [InterpretationDomain.career],
        nextRequiredCheckpoint: OnboardingCheckpoint.birthTimeKnowledge,
      );
      onboardingRepository.complete(
        OnboardingSubmitResult.intermediate(canonical),
      );
      await tester.pumpAndSettle();

      expect(onboardingBloc.state.name, canonical.name);
      expect(onboardingBloc.state.birthCity, canonical.birthCity);
      expect(onboardingBloc.state.interests, canonical.interests);
      expect(
        onboardingBloc.state.currentPage,
        AppConstants.onboardingPageIndexForPhysicalPage(
          AppConstants.onboardingBirthDatePhysicalPage,
        ),
      );
      expect(find.byKey(OnboardingKey.birthDateCard), findsOneWidget);

      final authState = authBloc.state;
      expect(authState, isA<AuthOnboardingRequired>());
      expect((authState as AuthOnboardingRequired).user, canonical);
    },
  );

  testWidgets('returns from reading voice to the step six interests view', (
    tester,
  ) async {
    await _openInterests(tester);

    expect(find.byKey(OnboardingKey.interestsCard), findsOneWidget);

    for (var visit = 0; visit < 3; visit++) {
      await tester.tap(find.byKey(OnboardingKey.continueButton));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(OnboardingKey.title)).data,
        'Choose your reading voice',
      );
      expect(
        tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
        isNotNull,
      );
      await tester.tap(
        find.byKey(OnboardingKey.readingVoiceOption('beginnerFriendly')),
      );
      await tester.pump();

      await tester.drag(find.byKey(OnboardingKey.title), const Offset(350, 0));
      await tester.pumpAndSettle();
      expect(find.byKey(OnboardingKey.interestsCard), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(OnboardingKey.title)).data,
        'What draws you most?',
      );
      expect(
        tester.widget<Text>(find.byKey(OnboardingKey.stepLabel)).data,
        'Step 6 of ${AppConstants.onboardingTotalSteps}',
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('reading voice free and Pro visual states', (tester) async {
    final bloc = _newOnboardingBloc(_FakeOnboardingRepository());
    addTearDown(bloc.close);
    await _openInterests(tester, onboardingBloc: bloc);
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();
    for (final pro in [false, true]) {
      bloc.add(OnboardingEvent.proStatusChanged(pro));
      await tester.pumpAndSettle();
      expect(
        find.byKey(OnboardingKey.readingVoiceLock('digitalSoulmate')),
        pro ? findsNothing : findsOneWidget,
      );
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          OnboardingKey.captureBoundary,
          screen: 'onboarding-reading-voice',
          state: pro ? 'pro-unlocked' : 'free-locked',
          locale: 'en',
          theme: 'western',
        ),
      );
    }
  });

  for (final voice in ReadingVoiceEnum.values.where(
    (voice) => voice != ReadingVoiceEnum.beginnerFriendly,
  )) {
    for (final purchased in [false, true]) {
      testWidgets('voice ${voice.name} requires verified Pro ($purchased)', (
        tester,
      ) async {
        final bloc = _newOnboardingBloc(_FakeOnboardingRepository());
        addTearDown(bloc.close);
        await _openInterests(
          tester,
          onboardingBloc: bloc,
          paywallResult: purchased,
        );
        await tester.tap(find.byKey(OnboardingKey.continueButton));
        await tester.pumpAndSettle();
        final option = find.byKey(OnboardingKey.readingVoiceOption(voice.name));
        await tester.ensureVisible(option);
        await tester.tap(option);
        await tester.pumpAndSettle();
        expect(find.byKey(PaywallKey.planTitle('test')), findsOneWidget);
        expect(bloc.state.readingVoice, ReadingVoiceEnum.beginnerFriendly);
        await tester.tap(find.byKey(PaywallKey.planTitle('test')));
        await tester.pumpAndSettle();
        expect(bloc.state.isPro, purchased);
        expect(
          bloc.state.readingVoice,
          purchased ? voice : ReadingVoiceEnum.beginnerFriendly,
        );
      });
    }
  }

  testWidgets('Pro can select any reading voice without a paywall', (
    tester,
  ) async {
    final bloc = _newOnboardingBloc(_FakeOnboardingRepository());
    addTearDown(bloc.close);
    await _openInterests(tester, onboardingBloc: bloc);
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();
    bloc.add(const OnboardingEvent.proStatusChanged(true));
    await tester.pump();
    for (final voice in ReadingVoiceEnum.values) {
      final option = find.byKey(OnboardingKey.readingVoiceOption(voice.name));
      await tester.ensureVisible(option);
      await tester.tap(option);
      await tester.pump();
      expect(bloc.state.readingVoice, voice);
      expect(find.byKey(PaywallKey.planTitle('test')), findsNothing);
    }
  });

  testWidgets('reaches reading length after reading voice', (tester) async {
    await _openReadingLength(tester);

    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.title)).data,
      'How detailed should readings be?',
    );
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.stepLabel)).data,
      'Step 7 of ${AppConstants.onboardingTotalSteps}',
    );
    expect(find.byKey(OnboardingKey.readingLengthList), findsOneWidget);
    expect(
      find.byKey(OnboardingKey.readingLengthOption('brief')),
      findsOneWidget,
    );
    expect(
      find.byKey(OnboardingKey.readingLengthOption('balanced')),
      findsOneWidget,
    );
    expect(
      find.byKey(OnboardingKey.readingLengthOption('deep')),
      findsOneWidget,
    );
    expect(
      tester
          .getSemantics(find.byKey(OnboardingKey.readingLengthOption('brief')))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    for (final option in ['balanced', 'deep']) {
      expect(
        tester
            .getSemantics(find.byKey(OnboardingKey.readingLengthOption(option)))
            .flagsCollection
            .isSelected,
        Tristate.isFalse,
      );
    }
  });

  testWidgets('keeps brief selected when the free reading option is tapped', (
    tester,
  ) async {
    final onboardingBloc = _newOnboardingBloc(_FakeOnboardingRepository());
    addTearDown(onboardingBloc.close);
    await _openReadingLength(tester, onboardingBloc: onboardingBloc);

    await tester.tap(find.byKey(OnboardingKey.readingLengthOption('brief')));
    await tester.pump();

    expect(onboardingBloc.state.readingLength, ReadingDepthEnum.brief);
  });

  for (final paidOption in [ReadingDepthEnum.balanced, ReadingDepthEnum.deep]) {
    testWidgets('opens the paywall when a free user taps ${paidOption.name}', (
      tester,
    ) async {
      final onboardingBloc = _newOnboardingBloc(_FakeOnboardingRepository());
      addTearDown(onboardingBloc.close);
      await _openReadingLength(tester, onboardingBloc: onboardingBloc);

      await tester.tap(
        find.byKey(OnboardingKey.readingLengthOption(paidOption.name)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(PaywallKey.planTitle('test')), findsOneWidget);
    });

    testWidgets(
      'keeps brief and stays locked when the ${paidOption.name} paywall is cancelled',
      (tester) async {
        final onboardingBloc = _newOnboardingBloc(_FakeOnboardingRepository());
        addTearDown(onboardingBloc.close);
        await _openReadingLength(tester, onboardingBloc: onboardingBloc);

        await tester.tap(
          find.byKey(OnboardingKey.readingLengthOption(paidOption.name)),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(PaywallKey.planTitle('test')));
        await tester.pumpAndSettle();

        expect(onboardingBloc.state.readingLength, ReadingDepthEnum.brief);
        expect(onboardingBloc.state.isPro, isFalse);
        _expectPaidReadingLengthsLocked();
      },
    );

    testWidgets(
      'selects ${paidOption.name} after a verified purchase unlocks Pro',
      (tester) async {
        final onboardingBloc = _newOnboardingBloc(_FakeOnboardingRepository());
        addTearDown(onboardingBloc.close);
        await _openReadingLength(
          tester,
          onboardingBloc: onboardingBloc,
          paywallResult: true,
        );

        await tester.tap(
          find.byKey(OnboardingKey.readingLengthOption(paidOption.name)),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(PaywallKey.planTitle('test')));
        await tester.pumpAndSettle();

        expect(onboardingBloc.state.readingLength, paidOption);
        expect(onboardingBloc.state.isPro, isTrue);
        expect(
          tester
              .getSemantics(
                find.byKey(OnboardingKey.readingLengthOption(paidOption.name)),
              )
              .flagsCollection
              .isSelected,
          Tristate.isTrue,
        );
        _expectPaidReadingLengthsUnlocked();
      },
    );
  }

  testWidgets('selects paid reading lengths without opening paywall for Pro', (
    tester,
  ) async {
    final onboardingBloc = _newOnboardingBloc(_FakeOnboardingRepository());
    addTearDown(onboardingBloc.close);
    await _openReadingLength(tester, onboardingBloc: onboardingBloc);
    onboardingBloc.add(const OnboardingEvent.proStatusChanged(true));
    await tester.pump();

    for (final paidOption in [
      ReadingDepthEnum.balanced,
      ReadingDepthEnum.deep,
    ]) {
      await tester.tap(
        find.byKey(OnboardingKey.readingLengthOption(paidOption.name)),
      );
      await tester.pump();

      expect(onboardingBloc.state.readingLength, paidOption);
      expect(find.byKey(PaywallKey.planTitle('test')), findsNothing);
      _expectPaidReadingLengthsUnlocked();
    }
  });

  testWidgets('submits consent and lets Auth state drive completion', (
    tester,
  ) async {
    final onboardingRepository = _FakeOnboardingRepository();
    await _openReadingLength(
      tester,
      onboardingRepository: onboardingRepository,
    );

    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.title)).data,
      'Before we begin',
    );
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.stepLabel)).data,
      'Step 8 of ${AppConstants.onboardingTotalSteps}',
    );
    expect(find.byKey(OnboardingKey.consentCard), findsOneWidget);
    expect(
      tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
      isNull,
    );

    await tester.ensureVisible(find.byKey(OnboardingKey.consentCheckbox));
    await tester.tap(find.byKey(OnboardingKey.consentCheckbox));
    await tester.pump();
    expect(
      tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
      isNotNull,
    );

    // Completion pushes the one-time Aha moment over this screen, so capture
    // the AuthBloc while the onboarding element is still mounted.
    final authBloc = tester
        .element(find.byKey(OnboardingKey.screen))
        .read<AuthBloc>();

    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();

    expect(
      onboardingRepository.submission?.checkpoint,
      OnboardingCheckpoint.consent,
    );
    expect(authBloc.state.isAuthenticated, isTrue);
    expect(find.byKey(AhaMomentKey.screen), findsOneWidget);
    // Signatures from the final response survive the auth redirect.
    expect(find.byKey(AhaMomentKey.signatureCard('sig-1')), findsOneWidget);
    expect(find.byKey(AhaMomentKey.signatureQuestion('sig-1')), findsNothing);
    await tester.drag(find.byKey(AhaMomentKey.carousel), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.byKey(AhaMomentKey.signatureCard('sig-2')), findsOneWidget);
    expect(find.byKey(AhaMomentKey.signatureQuestion('sig-2')), findsNothing);
    expect(find.byKey(AhaMomentKey.continueButton), findsOneWidget);
  });

  testWidgets(
    'unknown birth time completes directly at Home without Aha or paywall',
    (tester) async {
      final pendingUser = _initialCanonicalUser.copyWith(
        name: 'Linh',
        gender: Gender.female,
        profileSubmittedAt: DateTime.utc(2026, 9, 14),
        birthDate: DateTime.utc(1996, 7, 17),
        birthCity: 'Hanoi',
        birthTimezone: 'Asia/Ho_Chi_Minh',
        birthTimeKnowledge: BirthTimeKnowledge.unknown,
        interests: const [InterpretationDomain.health],
        readingVoice: ReadingVoiceEnum.practicalCoach,
        readingLength: ReadingDepthEnum.brief,
        nextRequiredCheckpoint: OnboardingCheckpoint.consent,
      );
      final authBloc = _TestAuthBloc(
        initialState: AuthState.onboardingRequired(pendingUser),
      );
      final repository = _DeferredOnboardingRepository();
      final onboardingBloc = _newOnboardingBloc(repository);
      addTearDown(authBloc.close);
      addTearDown(onboardingBloc.close);
      await tester.pumpWidget(
        _harness(authBloc: authBloc, onboardingBloc: onboardingBloc),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(OnboardingKey.consentCard), findsOneWidget);

      await tester.ensureVisible(find.byKey(OnboardingKey.consentCheckbox));
      await tester.tap(find.byKey(OnboardingKey.consentCheckbox));
      await tester.pump();
      await tester.tap(find.byKey(OnboardingKey.continueButton));
      await tester.pump();
      repository.complete(
        OnboardingSubmitResult.finalSession(
          pendingUser.copyWith(
            hasCompletedOnboarding: true,
            nextRequiredCheckpoint: null,
            accessMode: AccessMode.lifeMap,
            birthHour: 0,
            birthMinute: 0,
          ),
          signatures: _signatures,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        repository.submissions.single.checkpoint,
        OnboardingCheckpoint.consent,
      );
      expect(authBloc.state.isAuthenticated, isTrue);
      expect(authBloc.state.user?.accessMode, AccessMode.journal);
      expect(authBloc.state.user?.birthHour, isNull);
      expect(authBloc.state.user?.birthMinute, isNull);
      expect(find.byKey(HomeKey.screen), findsOneWidget);
      expect(find.byKey(AhaMomentKey.screen), findsNothing);
      expect(find.byKey(PaywallKey.planTitle('test')), findsNothing);
      expect(
        GoRouter.of(
          tester.element(find.byKey(HomeKey.screen)),
        ).routeInformationProvider.value.uri.path,
        Routes.home,
      );
    },
  );

  testWidgets('locks the page and the continue button while submitting', (
    tester,
  ) async {
    final onboardingRepository = _DeferredOnboardingRepository();
    final onboardingBloc = _newOnboardingBloc(onboardingRepository);
    addTearDown(onboardingBloc.close);
    await tester.pumpWidget(_harness(onboardingBloc: onboardingBloc));
    await tester.pumpAndSettle();
    await _skipCarousel(tester);

    await _fillValidProfile(tester);
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pump();

    // Submitting raises the shared blocking loader, so the guarantee is that
    // the page cannot advance and the action cannot fire twice.
    expect(find.byKey(AppLoadingKey.hideButton), findsOneWidget);
    expect(
      tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
      isNull,
    );
    expect(
      tester.widget<PageView>(find.byKey(OnboardingKey.pageView)).physics,
      isA<NeverScrollableScrollPhysics>(),
    );

    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pump();
    expect(onboardingRepository.submissions, hasLength(1));

    onboardingRepository.complete(
      const OnboardingSubmitResult.intermediate(
        UserEntity(
          id: 'user-1',
          isNewUser: false,
          hasCompletedOnboarding: false,
          language: 'vi',
          nextRequiredCheckpoint: OnboardingCheckpoint.birthDate,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(AppLoadingKey.hideButton), findsNothing);
    expect(find.byKey(OnboardingKey.birthDateCard), findsOneWidget);
  });

  testWidgets(
    'does not replay an intermediate snapshot into AuthBloc after a backward swipe',
    (tester) async {
      final observer = _AuthEventObserver();
      Bloc.observer = observer;
      final onboardingBloc = _newOnboardingBloc(_FakeOnboardingRepository());
      addTearDown(onboardingBloc.close);
      await tester.pumpWidget(_harness(onboardingBloc: onboardingBloc));
      await tester.pumpAndSettle();
      await _skipCarousel(tester);

      await _fillValidProfile(tester);
      await tester.tap(find.byKey(OnboardingKey.continueButton));
      await tester.pumpAndSettle();

      expect(find.byKey(OnboardingKey.birthDateCard), findsOneWidget);
      expect(observer.snapshotUpdateCount, 1);

      await tester.drag(
        find.byKey(OnboardingKey.pageView),
        const Offset(350, 0),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(OnboardingKey.profileCard), findsOneWidget);
      expect(observer.snapshotUpdateCount, 1);
    },
  );

  testWidgets(
    'does not mutate profile controls while the profile checkpoint is pending',
    (tester) async {
      final onboardingRepository = _DeferredOnboardingRepository();
      final onboardingBloc = _newOnboardingBloc(onboardingRepository);
      addTearDown(() async {
        if (!onboardingRepository.isCompleted) {
          onboardingRepository.complete(
            const OnboardingSubmitResult.intermediate(
              UserEntity(
                id: 'user-1',
                isNewUser: false,
                hasCompletedOnboarding: false,
                language: 'vi',
                nextRequiredCheckpoint: OnboardingCheckpoint.birthDate,
              ),
            ),
          );
        }
        await onboardingBloc.close();
      });
      await tester.pumpWidget(_harness(onboardingBloc: onboardingBloc));
      await tester.pumpAndSettle();
      await _skipCarousel(tester);

      await _fillValidProfile(tester);
      final genderBeforeSubmit = onboardingBloc.state.gender;
      await tester.tap(find.byKey(OnboardingKey.continueButton));
      await tester.pump();

      expect(onboardingBloc.state.isSubmitting, isTrue);
      await tester.tap(
        find.byKey(OnboardingKey.genderOption('female')),
        warnIfMissed: false,
      );
      await tester.pump();

      expect(onboardingBloc.state.gender, genderBeforeSubmit);

      onboardingRepository.complete(
        const OnboardingSubmitResult.intermediate(
          UserEntity(
            id: 'user-1',
            isNewUser: false,
            hasCompletedOnboarding: false,
            language: 'vi',
            nextRequiredCheckpoint: OnboardingCheckpoint.birthDate,
          ),
        ),
      );
      await tester.pumpAndSettle();
    },
  );

  testWidgets('bounds an idle forward swipe without sending a checkpoint', (
    tester,
  ) async {
    final onboardingRepository = _FakeOnboardingRepository();
    await tester.pumpWidget(
      _harness(onboardingRepository: onboardingRepository),
    );
    await tester.pumpAndSettle();
    await _skipCarousel(tester);

    await tester.enterText(find.byKey(OnboardingKey.nameField), 'Linh');
    await tester.pump();
    await tester.drag(
      find.byKey(OnboardingKey.pageView),
      const Offset(-350, 0),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(OnboardingKey.profileCard), findsOneWidget);
    expect(find.byKey(OnboardingKey.birthDateCard), findsNothing);
    expect(onboardingRepository.submissions, isEmpty);
  });

  testWidgets(
    'shows a keyed retryable error and keeps the failed page active',
    (tester) async {
      await tester.pumpWidget(
        _harness(onboardingRepository: _FailingOnboardingRepository()),
      );
      await tester.pumpAndSettle();
      await _skipCarousel(tester);

      await _fillValidProfile(tester);
      await tester.tap(find.byKey(OnboardingKey.continueButton));
      await tester.pumpAndSettle();

      expect(find.byKey(OnboardingKey.continueError), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(OnboardingKey.continueError)).data,
        'Something went wrong.',
      );
      expect(find.byKey(OnboardingKey.profileCard), findsOneWidget);
      expect(
        tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
        isNotNull,
      );

      // The failure also raises a toast, whose 3s auto-dismiss timer would
      // otherwise outlive the widget tree and fail the pending-timer check.
      await tester.pump(const Duration(seconds: 3));
    },
  );

  testWidgets('clears a failed checkpoint error after navigating backward', (
    tester,
  ) async {
    final onboardingRepository = _FakeOnboardingRepository(
      failCheckpoint: OnboardingCheckpoint.birthDate,
    );
    await tester.pumpWidget(
      _harness(onboardingRepository: onboardingRepository),
    );
    await tester.pumpAndSettle();
    await _skipCarousel(tester);

    await _fillValidProfile(tester);
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();
    expect(find.byKey(OnboardingKey.birthDateCard), findsOneWidget);

    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();
    expect(find.byKey(OnboardingKey.continueError), findsOneWidget);

    await tester.drag(find.byKey(OnboardingKey.pageView), const Offset(350, 0));
    await tester.pumpAndSettle();

    expect(find.byKey(OnboardingKey.profileCard), findsOneWidget);
    expect(find.byKey(OnboardingKey.continueError), findsNothing);

    // Drain the failure toast's auto-dismiss timer before the tree is torn
    // down, or the pending-timer check fails.
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets(
    'submits an unknown birth time and skips the picker immediately',
    (tester) async {
      const locale = Locale(
        String.fromEnvironment('UI_EVIDENCE_LOCALE', defaultValue: 'en'),
      );
      final onboardingRepository = _FakeOnboardingRepository();
      const place = BirthPlaceEntity(
        placeId: 99,
        displayName: 'Ho Chi Minh, Vietnam',
        latitude: 10.8231,
        longitude: 106.6297,
        city: 'Ho Chi Minh City',
        country: 'Vietnam',
      );
      await tester.pumpWidget(
        _harness(
          repository: _FakeBirthPlaceRepository(place),
          onboardingRepository: onboardingRepository,
          // Capture runs can override the default with UI_EVIDENCE_LOCALE.
          // ignore: avoid_redundant_argument_values
          locale: locale,
        ),
      );
      await tester.pumpAndSettle();
      await _skipCarousel(tester);

      await _fillValidProfile(tester);
      await tester.tap(find.byKey(OnboardingKey.continueButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(OnboardingKey.continueButton));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(OnboardingKey.addressSearchField),
        'Var',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(OnboardingKey.addressResult(place.placeId)));
      await tester.pump();
      await tester.tap(find.byKey(OnboardingKey.continueButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(OnboardingKey.birthTimeNoOption));
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => precacheImage(
          Assets.images.ornamentalDialogBackground.provider(),
          tester.element(find.byKey(OnboardingKey.unknownTimeDialog)),
        ),
      );
      await tester.pump();
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          OnboardingKey.captureBoundary,
          screen: 'onboarding-unknown-birth-time',
          state: 'after-warning-no-generated-reading',
          locale: locale.languageCode,
          theme: 'western',
        ),
      );
      await tester.tap(find.byKey(OnboardingKey.unknownTimeAgree));
      await tester.pumpAndSettle();

      final bloc = tester
          .element(find.byKey(OnboardingKey.screen))
          .read<OnboardingBloc>();
      expect(
        onboardingRepository.submission?.checkpoint,
        OnboardingCheckpoint.birthTimeKnowledge,
      );
      expect(
        onboardingRepository.submission?.birthTimeKnowledge,
        BirthTimeKnowledge.unknown,
      );
      expect(
        bloc.state.currentPage,
        AppConstants.onboardingPageIndexForPhysicalPage(
          AppConstants.onboardingInterestsPhysicalPage,
        ),
      );
      expect(find.byKey(OnboardingKey.interestsCard), findsOneWidget);
      expect(bloc.state.birthTime, isNull);
      expect(
        tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
        isNotNull,
      );
      expect(bloc.state.birthTimeKnowledge, BirthTimeKnowledge.unknown);
      expect(tester.takeException(), isNull);
    },
  );
}

void _expectPaidReadingLengthsLocked() {
  for (final length in [ReadingDepthEnum.balanced, ReadingDepthEnum.deep]) {
    expect(
      find.byKey(OnboardingKey.readingLengthLock(length.name)),
      findsOneWidget,
    );
  }
}

void _expectPaidReadingLengthsUnlocked() {
  for (final length in [ReadingDepthEnum.balanced, ReadingDepthEnum.deep]) {
    expect(
      find.byKey(OnboardingKey.readingLengthLock(length.name)),
      findsNothing,
    );
  }
}

Future<void> _skipCarousel(WidgetTester tester) async {
  await tester.tap(find.byKey(OnboardingKey.carouselSkipButton));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(OnboardingKey.languageContinue));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(OnboardingKey.locationSkip));
  await tester.pumpAndSettle();
}

Future<void> _fillValidProfile(WidgetTester tester) async {
  await tester.enterText(find.byKey(OnboardingKey.nameField), 'Linh');
  await tester.tap(find.byKey(OnboardingKey.genderOption('female')));
  await tester.pump();
}

Future<void> _openInterests(
  WidgetTester tester, {
  OnboardingBloc? onboardingBloc,
  IOnboardingRepository? onboardingRepository,
  bool paywallResult = false,
}) async {
  const place = BirthPlaceEntity(
    placeId: 99,
    displayName: 'Ho Chi Minh, Vietnam',
    latitude: 10.8231,
    longitude: 106.6297,
    city: 'Ho Chi Minh City',
    country: 'Vietnam',
  );

  await tester.pumpWidget(
    _harness(
      repository: _FakeBirthPlaceRepository(place),
      onboardingBloc: onboardingBloc,
      onboardingRepository: onboardingRepository,
      paywallResult: paywallResult,
    ),
  );
  await tester.pumpAndSettle();
  await _skipCarousel(tester);

  await _fillValidProfile(tester);
  for (var step = 0; step < 2; step++) {
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();
  }
  await tester.enterText(find.byKey(OnboardingKey.addressSearchField), 'Var');
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(OnboardingKey.addressResult(place.placeId)));
  await tester.pump();
  for (var step = 0; step < 3; step++) {
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();
  }
}

Future<void> _openReadingLength(
  WidgetTester tester, {
  OnboardingBloc? onboardingBloc,
  IOnboardingRepository? onboardingRepository,
  bool paywallResult = false,
}) async {
  await _openInterests(
    tester,
    onboardingBloc: onboardingBloc,
    onboardingRepository: onboardingRepository,
    paywallResult: paywallResult,
  );
  await tester.tap(find.byKey(OnboardingKey.continueButton));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(OnboardingKey.continueButton));
  await tester.pumpAndSettle();
}

Widget _harness({
  IBirthPlaceRepository? repository,
  OnboardingBloc? onboardingBloc,
  AuthBloc? authBloc,
  IOnboardingRepository? onboardingRepository,
  bool paywallResult = false,
  ILocationManager? locationManager,
  Locale locale = const Locale('en'),
  TextScaler textScaler = TextScaler.noScaling,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp.router(
    theme: AppTheme.western,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => RepaintBoundary(
      key: OnboardingKey.captureBoundary,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: textScaler),
        child: child!,
      ),
    ),
    routerConfig: GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: Routes.onboarding,
      routes: [
        GoRoute(
          path: Routes.home,
          builder: (context, state) => const Scaffold(key: HomeKey.screen),
        ),
        GoRoute(
          path: Routes.onboarding,
          builder: (context, state) => MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => AppLanguageBloc(_NoopSecureStore())),
              if (authBloc case final bloc?)
                BlocProvider<AuthBloc>.value(value: bloc)
              else
                BlocProvider<AuthBloc>(create: (_) => _TestAuthBloc()),
              if (onboardingBloc case final bloc?)
                BlocProvider.value(value: bloc)
              else
                BlocProvider(
                  create: (_) => _newOnboardingBloc(
                    onboardingRepository ?? _FakeOnboardingRepository(),
                  ),
                ),
              BlocProvider<AddressSearchBloc>(
                create: (_) => AddressSearchBloc(
                  repository ?? _FakeBirthPlaceRepository(),
                ),
              ),
            ],
            child: OnboardingScreen(
              locationManager: locationManager ?? FakeLocationManager(),
            ),
          ),
        ),
        GoRoute(
          path: Routes.paywall,
          builder: (context, state) =>
              _TestPaywallScreen(result: paywallResult),
        ),
        GoRoute(
          path: Routes.ahaMoment,
          builder: (context, state) {
            final args = state.extra as AhaMomentRouteArgs?;
            return AhaMomentScreen(
              signatures: args?.signatures ?? const [],
              onContinue: () async {},
            );
          },
        ),
      ],
    ),
  ),
);

class _TestPaywallScreen extends StatelessWidget {
  const _TestPaywallScreen({required this.result});

  /// When true the fake paywall pops a verified Pro result, mirroring the real
  /// screen's `PaywallResult` contract rather than a bare boolean.
  final bool result;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: InkWell(
      key: PaywallKey.planTitle('test'),
      onTap: () => context.pop(
        result
            ? const PaywallResult.verified(
                PaywallTrigger.onboarding,
                PaymentStateSnapshotEntity(
                  entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
                ),
              )
            : const PaywallResult.cancelled(PaywallTrigger.onboarding),
      ),
      child: const Text('test paywall'),
    ),
  );
}

final class _FakeBirthPlaceRepository implements IBirthPlaceRepository {
  _FakeBirthPlaceRepository([this.place]);

  final BirthPlaceEntity? place;

  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) async =>
      place == null ? const [] : [place!];
}

final class _FakeOnboardingRepository implements IOnboardingRepository {
  _FakeOnboardingRepository({this.failCheckpoint});

  final OnboardingCheckpoint? failCheckpoint;
  OnboardingCheckpointSubmission? submission;
  final submissions = <OnboardingCheckpointSubmission>[];
  UserEntity _canonicalUser = _initialCanonicalUser;

  @override
  Future<OnboardingSubmitResult> submit(
    OnboardingCheckpointSubmission value,
  ) async {
    submission = value;
    submissions.add(value);
    if (value.checkpoint == failCheckpoint) {
      throw ApiException.customError();
    }

    final result = _resultFor(value, previousUser: _canonicalUser);
    result.when(
      intermediate: (user) => _canonicalUser = user,
      finalSession: (_, _) {},
    );
    return result;
  }
}

final class _DeferredOnboardingRepository implements IOnboardingRepository {
  final _response = Completer<OnboardingSubmitResult>();
  final submissions = <OnboardingCheckpointSubmission>[];

  bool get isCompleted => _response.isCompleted;

  @override
  Future<OnboardingSubmitResult> submit(
    OnboardingCheckpointSubmission submission,
  ) {
    submissions.add(submission);
    return _response.future;
  }

  void complete(OnboardingSubmitResult result) => _response.complete(result);
}

final class _FailingOnboardingRepository implements IOnboardingRepository {
  @override
  Future<OnboardingSubmitResult> submit(
    OnboardingCheckpointSubmission value,
  ) async {
    throw ApiException.customError();
  }
}

OnboardingBloc _newOnboardingBloc(IOnboardingRepository repository) =>
    OnboardingBloc(repository, const NoopAnalyticsService());

OnboardingSubmitResult _resultFor(
  OnboardingCheckpointSubmission submission, {
  required UserEntity previousUser,
}) {
  final checkpoint = submission.checkpoint;
  if (checkpoint == OnboardingCheckpoint.consent) {
    return _finalSessionResult;
  }

  final isProfile = checkpoint == OnboardingCheckpoint.profile;
  final isBirthDate = checkpoint == OnboardingCheckpoint.birthDate;
  final isBirthPlace = checkpoint == OnboardingCheckpoint.birthPlace;
  final isBirthTimeKnowledge =
      checkpoint == OnboardingCheckpoint.birthTimeKnowledge;
  final isBirthTime = checkpoint == OnboardingCheckpoint.birthTime;
  final isPreferences = checkpoint == OnboardingCheckpoint.preferences;
  final isReadingLength = checkpoint == OnboardingCheckpoint.readingLength;
  final birthTimeParts = submission.birthTime?.split(':') ?? const <String>[];
  final submittedBirthHour = birthTimeParts.length == 3
      ? int.tryParse(birthTimeParts[0])
      : null;
  final submittedBirthMinute = birthTimeParts.length == 3
      ? int.tryParse(birthTimeParts[1])
      : null;
  final clearsBirthTime =
      isBirthTimeKnowledge &&
      submission.birthTimeKnowledge == BirthTimeKnowledge.unknown;

  return OnboardingSubmitResult.intermediate(
    previousUser.copyWith(
      name: isProfile
          ? submission.name ?? previousUser.name
          : previousUser.name,
      gender: isProfile ? submission.gender : previousUser.gender,
      birthDate: isBirthDate ? submission.birthDate : previousUser.birthDate,
      birthCity: isBirthPlace ? submission.birthCity : previousUser.birthCity,
      birthTimezone: isBirthPlace
          ? submission.timezone
          : previousUser.birthTimezone,
      birthLatitude: isBirthPlace
          ? submission.birthLatitude
          : previousUser.birthLatitude,
      birthLongitude: isBirthPlace
          ? submission.birthLongitude
          : previousUser.birthLongitude,
      birthTimeKnowledge: isBirthTimeKnowledge
          ? submission.birthTimeKnowledge
          : previousUser.birthTimeKnowledge,
      birthHour: clearsBirthTime
          ? null
          : isBirthTime && submittedBirthHour != null
          ? submittedBirthHour
          : previousUser.birthHour,
      birthMinute: clearsBirthTime
          ? null
          : isBirthTime && submittedBirthMinute != null
          ? submittedBirthMinute
          : previousUser.birthMinute,
      interests: isPreferences && submission.selectedInterest != null
          ? [submission.selectedInterest!]
          : previousUser.interests,
      readingVoice: isPreferences
          ? submission.readingVoice ?? previousUser.readingVoice
          : previousUser.readingVoice,
      readingLength: isReadingLength
          ? submission.readingLength ?? previousUser.readingLength
          : previousUser.readingLength,
      nameSource: isProfile
          ? UserNameSource.onboarding
          : previousUser.nameSource,
      profileSubmittedAt: isProfile
          ? DateTime.utc(2026, 9, 11)
          : previousUser.profileSubmittedAt,
      lastSubmittedCheckpoint: checkpoint,
      nextRequiredCheckpoint: switch (checkpoint) {
        OnboardingCheckpoint.profile => OnboardingCheckpoint.birthDate,
        OnboardingCheckpoint.birthDate => OnboardingCheckpoint.birthPlace,
        OnboardingCheckpoint.birthPlace =>
          OnboardingCheckpoint.birthTimeKnowledge,
        OnboardingCheckpoint.birthTimeKnowledge =>
          submission.birthTimeKnowledge == BirthTimeKnowledge.unknown
              ? OnboardingCheckpoint.preferences
              : OnboardingCheckpoint.birthTime,
        OnboardingCheckpoint.birthTime => OnboardingCheckpoint.preferences,
        OnboardingCheckpoint.preferences => OnboardingCheckpoint.readingLength,
        OnboardingCheckpoint.readingLength => OnboardingCheckpoint.consent,
        OnboardingCheckpoint.consent => null,
      },
    ),
  );
}

const _initialCanonicalUser = UserEntity(
  id: 'user-1',
  isNewUser: false,
  hasCompletedOnboarding: false,
  language: 'vi',
  // The backend sends an empty list, not null, before `preferences` is
  // submitted. Mirror that wire shape so the fake cannot drift from it.
  interests: <InterpretationDomain>[],
);

const _finalUser = UserEntity(
  id: 'user-1',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'vi',
);

const _signatures = [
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
];

const _finalSessionResult = OnboardingSubmitResult.finalSession(
  _finalUser,
  signatures: _signatures,
);

final class _TestAuthBloc extends AuthBloc {
  _TestAuthBloc({AuthState? initialState})
    : super(
        _UnusedAuthRepository(),
        LocalAuthSessionStore(_NoopSecureStore()),
        _UnusedUserRepository(),
        _FreePaymentRepository(),
      ) {
    if (initialState case final state?) emit(state);
  }

  void setState(AuthState state) => emit(state);
}

final class _LogoutTrackingAuthBloc extends AuthBloc {
  _LogoutTrackingAuthBloc({
    required this.logoutRepository,
    required AuthState initialState,
  }) : super(
         logoutRepository,
         LocalAuthSessionStore(_NoopSecureStore()),
         _UnusedUserRepository(),
         _FreePaymentRepository(),
       ) {
    emit(initialState);
  }

  final _LogoutTrackingAuthRepository logoutRepository;

  int get logoutCalls => logoutRepository.logoutCalls;
}

final class _AuthEventObserver extends BlocObserver {
  int snapshotUpdateCount = 0;

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    if (bloc is AuthBloc && event is AuthOnboardingSnapshotUpdated) {
      snapshotUpdateCount += 1;
    }
  }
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

final class _LogoutTrackingAuthRepository implements IAuthRepository {
  int logoutCalls = 0;

  @override
  Future<void> logout() async {
    logoutCalls++;
  }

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

final class _FreePaymentRepository implements IPaymentRepository {
  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async =>
      const PaymentStateSnapshotEntity(
        entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
      );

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
