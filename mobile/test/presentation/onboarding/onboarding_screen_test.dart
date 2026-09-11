import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker_period.dart';
import 'package:lifelight/common/widgets/keys/app_loading_key.dart';
import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/domain/onboarding/i_birth_place_repository.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_submission.dart';
import 'package:lifelight/domain/onboarding/i_onboarding_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/aha_moment/aha_moment_screen.dart';
import 'package:lifelight/presentation/aha_moment/keys/aha_moment_key.dart';
import 'package:lifelight/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:lifelight/presentation/onboarding/birth_time/onboarding_birth_time.dart';
import 'package:lifelight/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_reading_length_options.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';
import 'package:lifelight/presentation/onboarding/onboarding_screen.dart';
import 'package:lifelight/presentation/onboarding/profile/onboarding_profile.dart';
import 'package:lifelight/presentation/paywall/keys/paywall_key.dart';
import 'package:lifelight/app/router/routes.dart';

void main() {
  late BlocObserver originalBlocObserver;

  setUp(() {
    originalBlocObserver = Bloc.observer;
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(390, 844);
    addTearDown(() {
      Bloc.observer = originalBlocObserver;
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  testWidgets('shows the carousel before the first onboarding step', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.byKey(OnboardingKey.carousel), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/images/image_welcome_background.webp',
      ),
      findsOneWidget,
    );
    expect(find.byKey(OnboardingKey.carouselArtwork(0)), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.carouselTitle(0))).data,
      'Meet The Priest',
    );
    expect(
      tester
          .widget<Text>(find.byKey(OnboardingKey.carouselDescription(0)))
          .data,
      'Your personal astrologer, available anytime through sacred handwritten letters. Ask about destiny, love, or purpose.',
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

  testWidgets('enters the onboarding steps after the final carousel slide', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    for (var index = 0; index < 3; index++) {
      await tester.tap(find.byKey(OnboardingKey.carouselContinueButton));
      await tester.pumpAndSettle();
    }

    expect(find.byKey(OnboardingKey.carousel), findsNothing);
    expect(find.byKey(OnboardingKey.carouselContinueButton), findsNothing);
    expect(find.byKey(OnboardingKey.nameField), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.title)).data,
      'Tell us about yourself',
    );
  });

  testWidgets('skipping the carousel enters the first onboarding step', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(OnboardingKey.carouselSkipButton));
    await tester.pumpAndSettle();

    expect(find.byKey(OnboardingKey.carousel), findsNothing);
    expect(find.byKey(OnboardingKey.nameField), findsOneWidget);
  });

  testWidgets('renders the profile step and updates selected options', (
    tester,
  ) async {
    final onboardingBloc = OnboardingBloc(_FakeOnboardingRepository());
    addTearDown(onboardingBloc.close);
    await tester.pumpWidget(_harness(onboardingBloc: onboardingBloc));
    await tester.pumpAndSettle();
    await _skipCarousel(tester);

    expect(find.byKey(OnboardingKey.screen), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.title)).data,
      'Tell us about yourself',
    );
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.stepLabel)).data,
      'Step 1 of ${AppConstants.onboardingTotalSteps}',
    );
    expect(find.byKey(OnboardingKey.profileCard), findsOneWidget);
    expect(find.byKey(OnboardingKey.nameField), findsOneWidget);
    expect(find.byKey(OnboardingKey.continueButton), findsOneWidget);
    expect(
      tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
      isNull,
    );

    final male = find.byKey(OnboardingKey.genderOption('male'));
    final female = find.byKey(OnboardingKey.genderOption('female'));
    final heterosexuality = find.byKey(
      OnboardingKey.orientationOption('heterosexuality'),
    );
    final homosexuality = find.byKey(
      OnboardingKey.orientationOption('homosexuality'),
    );
    final preferNotToSayGender = find.byKey(
      OnboardingKey.genderOption('prefer_not_to_say'),
    );
    final genderOptions = [male, female, preferNotToSayGender];
    for (final option in [
      ...genderOptions,
      heterosexuality,
      homosexuality,
      find.byKey(OnboardingKey.orientationOption('bisexuality')),
      find.byKey(OnboardingKey.orientationOption('asexuality')),
      find.byKey(OnboardingKey.orientationOption('prefer_not_to_say')),
    ]) {
      expect(option, findsOneWidget);
    }
    expect(tester.widget<InkWell>(male).onTap, isNotNull);
    expect(
      tester
          .getSemantics(find.byKey(OnboardingKey.genderOptionSemantics('male')))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    expect(
      tester
          .getSemantics(
            find.byKey(OnboardingKey.genderOptionSemantics('female')),
          )
          .flagsCollection
          .isSelected,
      Tristate.isFalse,
    );
    expect(tester.widget<InkWell>(heterosexuality).onTap, isNotNull);
    expect(
      tester
          .getSemantics(
            find.byKey(
              OnboardingKey.orientationOptionSemantics('heterosexuality'),
            ),
          )
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    expect(
      tester
          .getSemantics(
            find.byKey(
              OnboardingKey.orientationOptionSemantics('homosexuality'),
            ),
          )
          .flagsCollection
          .isSelected,
      Tristate.isFalse,
    );

    await tester.tap(female);
    await tester.pump();

    expect(onboardingBloc.state.gender, Gender.female);
    expect(
      tester
          .getSemantics(
            find.byKey(OnboardingKey.genderOptionSemantics('female')),
          )
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    expect(
      tester
          .getSemantics(find.byKey(OnboardingKey.genderOptionSemantics('male')))
          .flagsCollection
          .isSelected,
      Tristate.isFalse,
    );

    await tester.tap(homosexuality);
    await tester.pump();

    expect(
      onboardingBloc.state.sexualOrientation,
      SexualOrientation.homosexuality,
    );
    expect(
      tester
          .getSemantics(
            find.byKey(
              OnboardingKey.orientationOptionSemantics('homosexuality'),
            ),
          )
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );

    for (final option in [
      (
        finder: preferNotToSayGender,
        semantics: find.byKey(
          OnboardingKey.genderOptionSemantics('prefer_not_to_say'),
        ),
        gender: Gender.preferNotToSay,
      ),
      (
        finder: male,
        semantics: find.byKey(OnboardingKey.genderOptionSemantics('male')),
        gender: Gender.male,
      ),
    ]) {
      await tester.tap(option.finder);
      await tester.pump();

      expect(onboardingBloc.state.gender, option.gender);
      expect(
        tester.getSemantics(option.semantics).flagsCollection.isSelected,
        Tristate.isTrue,
      );
    }

    for (final option in [
      (
        finder: find.byKey(OnboardingKey.orientationOption('bisexuality')),
        semantics: find.byKey(
          OnboardingKey.orientationOptionSemantics('bisexuality'),
        ),
        orientation: SexualOrientation.bisexuality,
      ),
      (
        finder: find.byKey(OnboardingKey.orientationOption('asexuality')),
        semantics: find.byKey(
          OnboardingKey.orientationOptionSemantics('asexuality'),
        ),
        orientation: SexualOrientation.asexuality,
      ),
      (
        finder: find.byKey(
          OnboardingKey.orientationOption('prefer_not_to_say'),
        ),
        semantics: find.byKey(
          OnboardingKey.orientationOptionSemantics('prefer_not_to_say'),
        ),
        orientation: SexualOrientation.preferNotToSay,
      ),
      (
        finder: heterosexuality,
        semantics: find.byKey(
          OnboardingKey.orientationOptionSemantics('heterosexuality'),
        ),
        orientation: SexualOrientation.heterosexuality,
      ),
    ]) {
      await tester.tap(option.finder);
      await tester.pump();

      expect(onboardingBloc.state.sexualOrientation, option.orientation);
      expect(
        tester.getSemantics(option.semantics).flagsCollection.isSelected,
        Tristate.isTrue,
      );
    }

    await tester.enterText(find.byKey(OnboardingKey.nameField), 'Linh');
    expect(
      tester
          .widget<TextField>(find.byKey(OnboardingKey.nameField))
          .controller
          ?.text,
      'Linh',
    );
    expect(onboardingBloc.state.name, 'Linh');
    await tester.pump();
    expect(
      tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
      isNotNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('does not reset selected profile options when remounted', (
    tester,
  ) async {
    final observer = _OnboardingEventObserver();
    Bloc.observer = observer;
    final onboardingBloc = OnboardingBloc(_FakeOnboardingRepository());
    addTearDown(onboardingBloc.close);
    await tester.pumpWidget(_harness(onboardingBloc: onboardingBloc));
    await tester.pumpAndSettle();
    await _skipCarousel(tester);

    expect(
      observer.defaultInitializationEvents,
      orderedEquals([
        const OnboardingEvent.genderChanged(Gender.male),
        const OnboardingEvent.orientationChanged(
          SexualOrientation.heterosexuality,
        ),
        const OnboardingEvent.profileDefaultsInitialized(),
      ]),
    );

    await tester.enterText(find.byKey(OnboardingKey.nameField), 'Linh');
    await tester.tap(
      find.byKey(OnboardingKey.genderOption('prefer_not_to_say')),
    );
    await tester.tap(find.byKey(OnboardingKey.orientationOption('asexuality')));
    await tester.pump();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pumpWidget(_harness(onboardingBloc: onboardingBloc));
    await tester.pumpAndSettle();
    await _skipCarousel(tester);

    expect(
      observer.defaultInitializationEvents,
      orderedEquals([
        const OnboardingEvent.genderChanged(Gender.male),
        const OnboardingEvent.orientationChanged(
          SexualOrientation.heterosexuality,
        ),
        const OnboardingEvent.profileDefaultsInitialized(),
        const OnboardingEvent.genderChanged(Gender.preferNotToSay),
        const OnboardingEvent.orientationChanged(SexualOrientation.asexuality),
      ]),
    );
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
      onboardingBloc.state.sexualOrientation,
      SexualOrientation.asexuality,
    );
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
    expect(
      tester
          .getSemantics(
            find.byKey(OnboardingKey.orientationOptionSemantics('asexuality')),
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

    await tester.enterText(find.byKey(OnboardingKey.nameField), 'Linh');
    await tester.pump();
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
    expect(find.text('August'), findsOneWidget);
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

    await tester.enterText(find.byKey(OnboardingKey.nameField), 'Linh');
    await tester.pump();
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

    await tester.enterText(find.byKey(OnboardingKey.nameField), 'Linh');
    await tester.pump();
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

    await tester.enterText(find.byKey(OnboardingKey.nameField), 'Linh');
    await tester.pump();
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
    await tester.pump();

    expect(
      tester
          .element(find.byKey(OnboardingKey.screen))
          .read<OnboardingBloc>()
          .state
          .birthTimeKnowledge,
      BirthTimeKnowledge.unknown,
    );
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

    await tester.enterText(find.byKey(OnboardingKey.nameField), 'Linh');
    await tester.pump();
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
      '04',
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
    expect(onboardingState.birthTimePeriod, AppTimePickerPeriod.pm);
    expect(
      tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
      isNotNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'shows journal mode toast without leaving the birth time picker',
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

      await tester.enterText(find.byKey(OnboardingKey.nameField), 'Linh');
      await tester.pump();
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
      await tester.tap(find.byKey(OnboardingKey.continueButton));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(OnboardingKey.birthTimePickerUnknownChip));
      await tester.pump();
      await tester.tap(find.byKey(OnboardingKey.continueButton));
      await tester.pump();

      final bloc = tester
          .element(find.byKey(OnboardingKey.screen))
          .read<OnboardingBloc>();
      expect(bloc.state.currentPage, 4);
      expect(find.byKey(OnboardingKey.birthTimePickerCard), findsOneWidget);
      final toast = find.byKey(OnboardingKey.journalModeToast);
      expect(toast, findsOneWidget);
      expect(tester.widget<Text>(toast).data, 'TODO: Journal mode');
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(seconds: 3));
    },
  );

  testWidgets('renders step six and toggles multiple interests', (
    tester,
  ) async {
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

    for (final value in [
      'health',
      'career',
      'finance',
      'spirituality',
      'lovePartnership',
      'family',
      'fengShuiLifestyle',
    ]) {
      expect(find.byKey(OnboardingKey.interestOption(value)), findsOneWidget);
    }

    final spirituality = find.byKey(
      OnboardingKey.interestOption('spirituality'),
    );
    final health = find.byKey(OnboardingKey.interestOption('health'));
    expect(
      tester.getSemantics(spirituality).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    expect(
      tester
          .getSemantics(
            find.byKey(OnboardingKey.interestOption('fengShuiLifestyle')),
          )
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );

    await tester.tap(health);
    await tester.pump();
    expect(
      tester.getSemantics(health).flagsCollection.isSelected,
      Tristate.isTrue,
    );

    await tester.tap(spirituality);
    await tester.pump();
    expect(
      tester.getSemantics(spirituality).flagsCollection.isSelected,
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

  testWidgets('returns from reading voice to the step six interests view', (
    tester,
  ) async {
    await _openInterests(tester);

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
        find.byKey(OnboardingKey.readingVoiceOption('practicalCoach')),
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
    final onboardingBloc = OnboardingBloc(_FakeOnboardingRepository());
    addTearDown(onboardingBloc.close);
    await _openReadingLength(tester, onboardingBloc: onboardingBloc);

    await tester.tap(find.byKey(OnboardingKey.readingLengthOption('brief')));
    await tester.pump();

    expect(
      onboardingBloc.state.readingLength,
      OnboardingReadingLengthEnum.brief,
    );
  });

  for (final paidOption in [
    OnboardingReadingLengthEnum.balanced,
    OnboardingReadingLengthEnum.deep,
  ]) {
    testWidgets('selects ${paidOption.name} when the paywall returns true', (
      tester,
    ) async {
      final onboardingBloc = OnboardingBloc(_FakeOnboardingRepository());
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

      final paywallReturn = find.byKey(PaywallKey.planTitle('test'));
      expect(paywallReturn, findsOneWidget);
      await tester.tap(paywallReturn);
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

      final nextPaidOption = paidOption == OnboardingReadingLengthEnum.balanced
          ? OnboardingReadingLengthEnum.deep
          : OnboardingReadingLengthEnum.balanced;
      await tester.tap(
        find.byKey(OnboardingKey.readingLengthOption(nextPaidOption.name)),
      );
      await tester.pump();

      expect(find.byKey(PaywallKey.planTitle('test')), findsNothing);
      expect(onboardingBloc.state.readingLength, nextPaidOption);
    });

    testWidgets(
      'keeps brief when the paywall returns false for ${paidOption.name}',
      (tester) async {
        final onboardingBloc = OnboardingBloc(_FakeOnboardingRepository());
        addTearDown(onboardingBloc.close);
        await _openReadingLength(tester, onboardingBloc: onboardingBloc);

        await tester.tap(
          find.byKey(OnboardingKey.readingLengthOption(paidOption.name)),
        );
        await tester.pumpAndSettle();

        final paywallReturn = find.byKey(PaywallKey.planTitle('test'));
        expect(paywallReturn, findsOneWidget);
        await tester.tap(paywallReturn);
        await tester.pumpAndSettle();

        expect(
          onboardingBloc.state.readingLength,
          OnboardingReadingLengthEnum.brief,
        );
        expect(onboardingBloc.state.isPro, isFalse);
        expect(
          tester
              .getSemantics(
                find.byKey(OnboardingKey.readingLengthOption('brief')),
              )
              .flagsCollection
              .isSelected,
          Tristate.isTrue,
        );
        _expectPaidReadingLengthsLocked();
      },
    );
  }

  testWidgets('selects paid reading lengths without opening paywall for Pro', (
    tester,
  ) async {
    final onboardingBloc = OnboardingBloc(_FakeOnboardingRepository());
    addTearDown(onboardingBloc.close);
    onboardingBloc.add(const OnboardingEvent.proStatusChanged(true));
    await tester.pump();
    await _openReadingLength(tester, onboardingBloc: onboardingBloc);

    for (final paidOption in [
      OnboardingReadingLengthEnum.balanced,
      OnboardingReadingLengthEnum.deep,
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

  testWidgets('shows consent as step eight and opens the aha moment', (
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

    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();

    expect(onboardingRepository.submission, isNotNull);
    expect(find.text('Your First Glimpse'), findsOneWidget);
  });

  testWidgets('shows completion loading and dismisses it before aha moment', (
    tester,
  ) async {
    final onboardingRepository = _CompletingOnboardingRepository();
    await _openReadingLength(
      tester,
      onboardingRepository: onboardingRepository,
    );

    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(OnboardingKey.consentCheckbox));
    await tester.tap(find.byKey(OnboardingKey.consentCheckbox));
    await tester.pump();
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pump();

    expect(find.byKey(AppLoadingKey.hideButton), findsOneWidget);
    expect(find.byKey(AhaMomentKey.screen), findsNothing);

    onboardingRepository.completeRequest();
    await tester.pumpAndSettle();

    expect(find.byKey(AppLoadingKey.hideButton), findsNothing);
    expect(find.byKey(AhaMomentKey.screen), findsOneWidget);
  });

  testWidgets('shows a localized, user-safe message when completion fails', (
    tester,
  ) async {
    await _openReadingLength(
      tester,
      onboardingRepository: _FailingOnboardingRepository(),
    );

    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(OnboardingKey.consentCheckbox));
    await tester.tap(find.byKey(OnboardingKey.consentCheckbox));
    await tester.pump();
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();

    expect(find.byKey(OnboardingKey.completionError), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.completionError)).data,
      'Something went wrong.',
    );
    expect(find.byKey(AhaMomentKey.screen), findsNothing);

    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('requires either a known time or the unknown-time choice', (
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

    await tester.enterText(find.byKey(OnboardingKey.nameField), 'Linh');
    await tester.pump();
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
    await tester.tap(find.byKey(OnboardingKey.birthTimeNoOption));
    await tester.pump();
    await tester.tap(find.byKey(OnboardingKey.continueButton));
    await tester.pumpAndSettle();

    final bloc = tester
        .element(find.byKey(OnboardingKey.screen))
        .read<OnboardingBloc>();
    expect(find.byKey(OnboardingKey.birthTimePickerCard), findsOneWidget);
    expect(bloc.state.birthTime, isNull);
    expect(
      tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
      isNotNull,
    );
    expect(bloc.state.birthTimeKnowledge, BirthTimeKnowledge.unknown);
    expect(tester.takeException(), isNull);
  });
}

void _expectPaidReadingLengthsLocked() {
  for (final length in [
    OnboardingReadingLengthEnum.balanced,
    OnboardingReadingLengthEnum.deep,
  ]) {
    expect(
      find.byKey(OnboardingKey.readingLengthLock(length.name)),
      findsOneWidget,
    );
  }
}

void _expectPaidReadingLengthsUnlocked() {
  for (final length in [
    OnboardingReadingLengthEnum.balanced,
    OnboardingReadingLengthEnum.deep,
  ]) {
    expect(
      find.byKey(OnboardingKey.readingLengthLock(length.name)),
      findsNothing,
    );
  }
}

Future<void> _skipCarousel(WidgetTester tester) async {
  await tester.tap(find.byKey(OnboardingKey.carouselSkipButton));
  await tester.pumpAndSettle();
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

  await tester.enterText(find.byKey(OnboardingKey.nameField), 'Linh');
  await tester.pump();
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
  IOnboardingRepository? onboardingRepository,
  bool paywallResult = false,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp.router(
    theme: AppTheme.light,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: Routes.onboarding,
      routes: [
        GoRoute(
          path: Routes.onboarding,
          builder: (context, state) => MultiBlocProvider(
            providers: [
              if (onboardingBloc case final bloc?)
                BlocProvider.value(value: bloc)
              else
                BlocProvider(
                  create: (_) => OnboardingBloc(
                    onboardingRepository ?? _FakeOnboardingRepository(),
                  ),
                ),
              BlocProvider<AddressSearchBloc>(
                create: (_) => AddressSearchBloc(
                  repository ?? _FakeBirthPlaceRepository(),
                ),
              ),
            ],
            child: const OnboardingScreen(),
          ),
        ),
        GoRoute(
          path: Routes.paywall,
          builder: (context, state) =>
              _TestPaywallScreen(result: paywallResult),
        ),
        GoRoute(
          path: Routes.ahaMoment,
          builder: (context, state) => const AhaMomentScreen(),
        ),
      ],
    ),
  ),
);

class _TestPaywallScreen extends StatelessWidget {
  const _TestPaywallScreen({required this.result});

  final bool result;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: InkWell(
      key: PaywallKey.planTitle('test'),
      onTap: () => context.pop(result),
      child: const Text('test paywall'),
    ),
  );
}

final class _OnboardingEventObserver extends BlocObserver {
  final defaultInitializationEvents = <OnboardingEvent>[];

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    if (bloc is OnboardingBloc &&
        (event is OnboardingGenderChanged ||
            event is OnboardingOrientationChanged ||
            event is OnboardingProfileDefaultsInitialized)) {
      defaultInitializationEvents.add(event as OnboardingEvent);
    }
  }
}

final class _FakeBirthPlaceRepository implements IBirthPlaceRepository {
  _FakeBirthPlaceRepository([this.place]);

  final BirthPlaceEntity? place;

  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) async =>
      place == null ? const [] : [place!];
}

final class _FakeOnboardingRepository implements IOnboardingRepository {
  OnboardingSubmission? submission;

  @override
  Future<void> complete(OnboardingSubmission value) async {
    submission = value;
  }
}

final class _CompletingOnboardingRepository implements IOnboardingRepository {
  final _completion = Completer<void>();

  @override
  Future<void> complete(OnboardingSubmission value) => _completion.future;

  void completeRequest() => _completion.complete();
}

final class _FailingOnboardingRepository implements IOnboardingRepository {
  @override
  Future<void> complete(OnboardingSubmission value) async {
    throw ApiException.customError();
  }
}
